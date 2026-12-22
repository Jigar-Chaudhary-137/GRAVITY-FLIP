extends Node

## Handles persistent offline save data (v2) stored as JSON in user://gravity_flip_save.json.
## Safely migrates existing v1 saves without losing progress, coins, stars, unlocks, skins, or settings.

signal data_changed

const SAVE_PATH := "user://gravity_flip_save.json"
const SAVE_VERSION := 3
const TOTAL_LEVELS := 50
const TOTAL_WORLDS := 5

var data: Dictionary = {}

func _ready() -> void:
	load_data()

func _default_stats() -> Dictionary:
	return {
		"total_coins_collected": 0,
		"total_deaths": 0,
		"total_completed_runs": 0,
		"total_playtime": 0.0,
		"powerups_shield": 0,
		"powerups_magnet": 0,
		"powerups_time_warp": 0,
		"daily_completed": 0,
	}

func _default_daily() -> Dictionary:
	return {
		"date": "",
		"progress": 0,
		"claimed": false,
	}

func _default_data() -> Dictionary:
	var completed := {}
	var stars := {}
	var best_times := {}
	var collected_stars := {}
	var criteria := {}
	for i in range(1, TOTAL_LEVELS + 1):
		var key := str(i)
		completed[key] = false
		stars[key] = 0
		best_times[key] = 0.0
		collected_stars[key] = [false, false, false]
		criteria[key] = [false, false, false] # [cleared, all_3_stars, beat_par]
	return {
		"version": SAVE_VERSION,
		"unlocked_level": 1,
		"completed_levels": completed,
		"level_stars": stars,
		"level_best_times": best_times,
		"level_collected_stars": collected_stars,
		"level_criteria": criteria,
		"total_coins": 0,
		"purchased_skins": ["default"],
		"selected_skin": "default",
		"music_enabled": true,
		"sfx_enabled": true,
		"music_volume": 0.6,
		"sfx_volume": 0.85,
		"vibration_enabled": true,
		"reduced_motion": false,
		"high_contrast": false,
		"stats": _default_stats(),
		"achievements": {},
		"daily": _default_daily(),
		"seen_world_intros": {"1": true},
	}

func load_data() -> void:
	var defaults := _default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		data = defaults
		save_data()
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("SaveManager: Could not open save file, using defaults.")
		data = defaults
		return

	var text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(text)
	if err != OK or typeof(json.data) != TYPE_DICTIONARY:
		push_warning("SaveManager: Corrupted save file detected, resetting safely.")
		data = defaults
		save_data()
		return

	var prev_ver := int(json.data.get("version", 1))
	data = _sanitize_data(json.data, defaults)
	if prev_ver < SAVE_VERSION:
		data["version"] = SAVE_VERSION
		save_data()

func _sanitize_data(raw: Dictionary, defaults: Dictionary) -> Dictionary:
	var out := defaults.duplicate(true)
	out["version"] = SAVE_VERSION
	out["unlocked_level"] = clampi(int(raw.get("unlocked_level", 1)), 1, TOTAL_LEVELS)
	out["total_coins"] = maxi(0, int(raw.get("total_coins", 0)))

	for dict_key in ["completed_levels", "level_stars", "level_best_times", "level_collected_stars", "level_criteria"]:
		var src: Variant = raw.get(dict_key, {})
		if typeof(src) == TYPE_DICTIONARY:
			for i in range(1, TOTAL_LEVELS + 1):
				var key := str(i)
				if src.has(key):
					match dict_key:
						"completed_levels":
							out[dict_key][key] = bool(src[key])
						"level_stars":
							out[dict_key][key] = clampi(int(src[key]), 0, 3)
						"level_best_times":
							out[dict_key][key] = maxf(0.0, float(src[key]))
						"level_collected_stars", "level_criteria":
							if typeof(src[key]) == TYPE_ARRAY and src[key].size() == 3:
								out[dict_key][key] = [bool(src[key][0]), bool(src[key][1]), bool(src[key][2])]

	var skins: Variant = raw.get("purchased_skins", ["default"])
	var clean_skins: Array[String] = ["default"]
	if typeof(skins) == TYPE_ARRAY:
		for s in skins:
			var sid := str(s)
			if not sid.is_empty() and not clean_skins.has(sid):
				clean_skins.append(sid)
	out["purchased_skins"] = clean_skins

	var sel := str(raw.get("selected_skin", "default"))
	if not clean_skins.has(sel):
		sel = "default"
	out["selected_skin"] = sel

	out["music_enabled"] = bool(raw.get("music_enabled", true))
	out["sfx_enabled"] = bool(raw.get("sfx_enabled", true))
	out["music_volume"] = clampf(float(raw.get("music_volume", 0.6)), 0.0, 1.0)
	out["sfx_volume"] = clampf(float(raw.get("sfx_volume", 0.85)), 0.0, 1.0)
	out["vibration_enabled"] = bool(raw.get("vibration_enabled", true))
	out["reduced_motion"] = bool(raw.get("reduced_motion", false))
	out["high_contrast"] = bool(raw.get("high_contrast", false))

	# v2 stats migration (preserve existing coins as minimum lifetime coins if missing)
	var raw_stats: Variant = raw.get("stats", {})
	var st := _default_stats()
	if typeof(raw_stats) == TYPE_DICTIONARY:
		st["total_coins_collected"] = maxi(0, int(raw_stats.get("total_coins_collected", 0)))
		st["total_deaths"] = maxi(0, int(raw_stats.get("total_deaths", 0)))
		st["total_completed_runs"] = maxi(0, int(raw_stats.get("total_completed_runs", 0)))
		st["total_playtime"] = maxf(0.0, float(raw_stats.get("total_playtime", 0.0)))
		st["powerups_shield"] = maxi(0, int(raw_stats.get("powerups_shield", 0)))
		st["powerups_magnet"] = maxi(0, int(raw_stats.get("powerups_magnet", 0)))
		st["powerups_time_warp"] = maxi(0, int(raw_stats.get("powerups_time_warp", 0)))
		st["daily_completed"] = maxi(0, int(raw_stats.get("daily_completed", 0)))
	if int(st["total_coins_collected"]) < int(out["total_coins"]):
		st["total_coins_collected"] = int(out["total_coins"])
	out["stats"] = st

	# v2 achievements migration
	var raw_ach: Variant = raw.get("achievements", {})
	var ach := {}
	if typeof(raw_ach) == TYPE_DICTIONARY:
		for k in raw_ach.keys():
			if bool(raw_ach[k]):
				ach[str(k)] = true
	out["achievements"] = ach

	# v2 daily migration
	var raw_daily: Variant = raw.get("daily", {})
	var d := _default_daily()
	if typeof(raw_daily) == TYPE_DICTIONARY:
		d["date"] = str(raw_daily.get("date", ""))
		d["progress"] = maxi(0, int(raw_daily.get("progress", 0)))
		d["claimed"] = bool(raw_daily.get("claimed", false))
	out["daily"] = d

	# v3 world intro flags migration
	var raw_intros: Variant = raw.get("seen_world_intros", {"1": true})
	var intros := {"1": true}
	if typeof(raw_intros) == TYPE_DICTIONARY:
		for k in raw_intros.keys():
			if bool(raw_intros[k]):
				intros[str(k)] = true
	out["seen_world_intros"] = intros
	return out

func save_data() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveManager: Could not write save file at %s" % SAVE_PATH)
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	data_changed.emit()

func is_level_unlocked(level_num: int) -> bool:
	return level_num >= 1 and level_num <= int(data["unlocked_level"])

func is_level_completed(level_num: int) -> bool:
	return bool(data["completed_levels"].get(str(level_num), false))

func get_completed_level_count() -> int:
	var c := 0
	for i in range(1, TOTAL_LEVELS + 1):
		if is_level_completed(i):
			c += 1
	return c

func get_level_stars(level_num: int) -> int:
	return int(data["level_stars"].get(str(level_num), 0))

func get_level_best_time(level_num: int) -> float:
	return float(data["level_best_times"].get(str(level_num), 0.0))

func get_level_collected_stars(level_num: int) -> Array:
	var arr: Variant = data["level_collected_stars"].get(str(level_num), [false, false, false])
	if typeof(arr) == TYPE_ARRAY and arr.size() == 3:
		return arr.duplicate()
	return [false, false, false]

func get_level_criteria(level_num: int) -> Array:
	var arr: Variant = data["level_criteria"].get(str(level_num), [false, false, false])
	if typeof(arr) == TYPE_ARRAY and arr.size() == 3:
		return arr.duplicate()
	return [false, false, false]

func get_total_stars() -> int:
	var total := 0
	for i in range(1, TOTAL_LEVELS + 1):
		total += get_level_stars(i)
	return total

func is_world_unlocked(world_id: int) -> bool:
	var first_lvl := (clampi(world_id, 1, TOTAL_WORLDS) - 1) * 10 + 1
	return is_level_unlocked(first_lvl)

func get_world_completed_count(world_id: int) -> int:
	var start_l := (clampi(world_id, 1, TOTAL_WORLDS) - 1) * 10 + 1
	var c := 0
	for i in range(start_l, start_l + 10):
		if is_level_completed(i):
			c += 1
	return c

func get_world_stars(world_id: int) -> int:
	var start_l := (clampi(world_id, 1, TOTAL_WORLDS) - 1) * 10 + 1
	var s := 0
	for i in range(start_l, start_l + 10):
		s += get_level_stars(i)
	return s

func has_seen_world_intro(world_id: int) -> bool:
	var intros: Dictionary = data.get("seen_world_intros", {"1": true})
	return bool(intros.get(str(world_id), false))

func mark_world_intro_seen(world_id: int) -> void:
	if not data.has("seen_world_intros") or typeof(data["seen_world_intros"]) != TYPE_DICTIONARY:
		data["seen_world_intros"] = {"1": true}
	data["seen_world_intros"][str(world_id)] = true
	save_data()

func get_total_coins() -> int:
	return int(data["total_coins"])

func get_stats() -> Dictionary:
	if not data.has("stats") or typeof(data["stats"]) != TYPE_DICTIONARY:
		data["stats"] = _default_stats()
	return data["stats"]

func get_total_powerups_used() -> int:
	var st := get_stats()
	return int(st["powerups_shield"]) + int(st["powerups_magnet"]) + int(st["powerups_time_warp"])

func record_stat_death() -> void:
	var st := get_stats()
	st["total_deaths"] = int(st["total_deaths"]) + 1
	save_data()

func record_stat_playtime(seconds: float) -> void:
	if seconds <= 0.0:
		return
	var st := get_stats()
	st["total_playtime"] = float(st["total_playtime"]) + seconds
	save_data()

func record_stat_powerup(kind: String) -> void:
	var st := get_stats()
	match kind:
		"shield": st["powerups_shield"] = int(st["powerups_shield"]) + 1
		"magnet": st["powerups_magnet"] = int(st["powerups_magnet"]) + 1
		"time_warp": st["powerups_time_warp"] = int(st["powerups_time_warp"]) + 1
	save_data()

func add_coins(amount: int, count_as_collected: bool = true) -> void:
	if amount <= 0:
		return
	data["total_coins"] = int(data["total_coins"]) + amount
	if count_as_collected:
		var st := get_stats()
		st["total_coins_collected"] = int(st["total_coins_collected"]) + amount
	save_data()

func spend_coins(amount: int) -> bool:
	if amount < 0 or int(data["total_coins"]) < amount:
		return false
	data["total_coins"] = int(data["total_coins"]) - amount
	save_data()
	return true

func has_skin(skin_id: String) -> bool:
	return data["purchased_skins"].has(skin_id)

func purchase_skin(skin_id: String, price: int) -> bool:
	if skin_id.is_empty() or price < 0:
		return false
	if has_skin(skin_id):
		return true
	if not spend_coins(price):
		return false
	data["purchased_skins"].append(skin_id)
	data["selected_skin"] = skin_id
	save_data()
	return true

func select_skin(skin_id: String) -> void:
	if has_skin(skin_id):
		data["selected_skin"] = skin_id
		save_data()

func get_selected_skin() -> String:
	return str(data["selected_skin"])

func record_level_completion(
	level_num: int,
	completion_time: float,
	collected_flags: Array,
	criteria_flags: Array,
	earned_coins: int
) -> Dictionary:
	var key := str(level_num)
	data["completed_levels"][key] = true

	if level_num < TOTAL_LEVELS and int(data["unlocked_level"]) < level_num + 1:
		data["unlocked_level"] = level_num + 1

	var prev_collected: Array = get_level_collected_stars(level_num)
	for i in range(3):
		if i < collected_flags.size() and bool(collected_flags[i]):
			prev_collected[i] = true
	data["level_collected_stars"][key] = prev_collected

	var prev_criteria: Array = get_level_criteria(level_num)
	for i in range(3):
		if i < criteria_flags.size() and bool(criteria_flags[i]):
			prev_criteria[i] = true
	data["level_criteria"][key] = prev_criteria

	var run_stars := 0
	for flag in criteria_flags:
		if bool(flag):
			run_stars += 1
	var best_stars := 0
	for flag in prev_criteria:
		if bool(flag):
			best_stars += 1

	data["level_stars"][key] = maxi(get_level_stars(level_num), best_stars)

	var safe_time := maxf(0.01, completion_time)
	var prev_time := get_level_best_time(level_num)
	var is_new_best := false
	if prev_time <= 0.0 or safe_time < prev_time:
		data["level_best_times"][key] = safe_time
		is_new_best = true

	var st := get_stats()
	st["total_completed_runs"] = int(st["total_completed_runs"]) + 1
	if earned_coins > 0:
		data["total_coins"] = int(data["total_coins"]) + earned_coins
		st["total_coins_collected"] = int(st["total_coins_collected"]) + earned_coins

	save_data()
	return {
		"run_stars": run_stars,
		"best_stars": data["level_stars"][key],
		"is_new_best": is_new_best,
		"best_time": data["level_best_times"][key],
	}

func set_audio_setting(key: String, value: Variant) -> void:
	if key in ["music_enabled", "sfx_enabled", "music_volume", "sfx_volume", "vibration_enabled", "reduced_motion", "high_contrast"]:
		data[key] = value
		save_data()
