extends Node

## Handles persistent offline save data stored as JSON in user://gravity_flip_save.json.
## Safely handles missing, truncated, or corrupted files without crashing.

signal data_changed

const SAVE_PATH := "user://gravity_flip_save.json"
const SAVE_VERSION := 1
const TOTAL_LEVELS := 10

var data: Dictionary = {}

func _ready() -> void:
	load_data()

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

	data = _sanitize_data(json.data, defaults)

func _sanitize_data(raw: Dictionary, defaults: Dictionary) -> Dictionary:
	var out := defaults.duplicate(true)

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

func get_total_coins() -> int:
	return int(data["total_coins"])

func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	data["total_coins"] = int(data["total_coins"]) + amount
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

	if earned_coins > 0:
		data["total_coins"] = int(data["total_coins"]) + earned_coins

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
