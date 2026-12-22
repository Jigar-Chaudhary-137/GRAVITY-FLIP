extends Node

## Persistent offline SaveManager v5 for GRAVITY FLIP 4.0 (20 Worlds, 200 Levels, 600 Stars, 50 Skins).
## Uses atomic temp-file writes and safely migrates v1, v2, v3, and v4 saves without losing any
## existing progress, coins, stars, skins, XP, achievements, daily/weekly/login state, or settings.

signal data_changed

const SAVE_PATH := "user://gravity_flip_save.json"
const SAVE_TMP_PATH := "user://gravity_flip_save.json.tmp"
const SAVE_BAK_PATH := "user://gravity_flip_save.json.bak"
const SAVE_VERSION := 6
const TOTAL_LEVELS := 200
const TOTAL_WORLDS := 20

var data: Dictionary = {}

func _ready() -> void:
	load_data()

func _default_stats() -> Dictionary:
	return {
		"total_coins_collected": 0,
		"total_deaths": 0,
		"total_attempts": 0,
		"total_completed_runs": 0,
		"total_playtime": 0.0,
		"total_distance": 0.0,
		"powerups_shield": 0,
		"powerups_magnet": 0,
		"powerups_time_warp": 0,
		"daily_completed": 0,
		"weekly_completed": 0,
		"perfect_runs": 0,
		"fastest_level_time": 0.0,
	}

func _default_daily() -> Dictionary:
	return {
		"date": "",
		"progress": 0,
		"claimed": false,
	}

func _default_daily_missions() -> Dictionary:
	return {
		"date": "",
		"max_seen_date": "",
		"missions": [],
		"claimed_keys": [],
	}

func _default_login_rewards() -> Dictionary:
	return {
		"last_claim_date": "",
		"streak_day": 0,
		"total_claims": 0,
	}

func _default_weekly() -> Dictionary:
	return {
		"week_key": "",
		"max_seen_week": "",
		"missions": [],
		"claimed_keys": [],
	}

func _default_daily_adventures() -> Dictionary:
	return {
		"history": {},
		"current_streak": 0,
		"longest_streak": 0,
		"last_completed_date": "",
		"max_seen_date": "",
		"total_completed": 0,
		"claimed_rewards": {},
		"perfect_count": 0,
		"milestones": {},
	}

func _default_equipped_cosmetics() -> Dictionary:
	return CosmeticCatalog.get_default_equipped() if CosmeticCatalog != null else {
		"hat": "none", "glasses": "none", "antenna": "none", "face": "none",
		"shoulder": "none", "ornament": "none",
		"trail": "trail_default", "flip": "flip_default", "portal": "portal_default",
		"victory": "victory_default",
		"profile_frame": "pframe_default", "profile_nameplate": "pname_default",
		"profile_badge": "pbadge_default", "profile_bg": "pbg_default",
		"menu_theme": "mtheme_default",
	}

func _default_owned_cosmetics() -> Array[String]:
	if CosmeticCatalog != null:
		return CosmeticCatalog.get_default_owned()
	return [
		"trail_default", "flip_default", "portal_default", "victory_default",
		"pframe_default", "pname_default", "pbadge_default", "pbg_default", "mtheme_default",
	]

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
		criteria[key] = [false, false, false]
	return {
		"version": SAVE_VERSION,
		"player_name": "PILOT",
		"player_xp": 0,
		"unlocked_level": 1,
		"completed_levels": completed,
		"level_stars": stars,
		"level_best_times": best_times,
		"level_collected_stars": collected_stars,
		"level_criteria": criteria,
		"total_coins": 0,
		"purchased_skins": ["default"],
		"selected_skin": "default",
		"master_volume": 1.0,
		"music_enabled": true,
		"sfx_enabled": true,
		"music_volume": 0.6,
		"sfx_volume": 0.85,
		"vibration_enabled": true,
		"effects_quality": "high",
		"screen_shake": true,
		"trail_intensity": "high",
		"particle_density": "high",
		"control_sensitivity": 1.0,
		"ui_text_scale": 1.0,
		"language": "en",
		"reduced_motion": false,
		"high_contrast": false,
		"stats": _default_stats(),
		"achievements": {},
		"achievement_dates": {},
		"daily": _default_daily(),
		"daily_missions": _default_daily_missions(),
		"login_rewards": _default_login_rewards(),
		"weekly": _default_weekly(),
		"seen_world_intros": {"1": true},
		"purchased_cosmetics": _default_owned_cosmetics(),
		"equipped_cosmetics": _default_equipped_cosmetics(),
		"owned_environments": ["env_neon_city"],
		"selected_environment": "campaign_default",
		"daily_adventures": _default_daily_adventures(),
		"shop_purchase_count": 0,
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
	var pname := str(raw.get("player_name", "PILOT")).strip_edges()
	out["player_name"] = pname.substr(0, 14) if not pname.is_empty() else "PILOT"
	out["unlocked_level"] = clampi(int(raw.get("unlocked_level", 1)), 1, TOTAL_LEVELS)
	out["total_coins"] = maxi(0, int(raw.get("total_coins", 0)))

	var completed_count := 0
	var total_stars := 0
	var fastest_bt := 0.0
	for dict_key in ["completed_levels", "level_stars", "level_best_times", "level_collected_stars", "level_criteria"]:
		var src: Variant = raw.get(dict_key, {})
		if typeof(src) == TYPE_DICTIONARY:
			for k in (src as Dictionary).keys():
				var ln := int(k)
				if ln < 1 or ln > TOTAL_LEVELS:
					continue
				var key := str(ln)
				match dict_key:
					"completed_levels":
						var done := bool(src[k])
						out[dict_key][key] = done
						if done:
							completed_count += 1
					"level_stars":
						var sc := clampi(int(src[k]), 0, 3)
						out[dict_key][key] = sc
						total_stars += sc
					"level_best_times":
						var bt := maxf(0.0, float(src[k]))
						out[dict_key][key] = bt
						if bt > 0.0 and (fastest_bt <= 0.0 or bt < fastest_bt):
							fastest_bt = bt
					"level_collected_stars", "level_criteria":
						if typeof(src[k]) == TYPE_ARRAY and src[k].size() == 3:
							out[dict_key][key] = [bool(src[k][0]), bool(src[k][1]), bool(src[k][2])]

	# Preserve earned XP from previous versions (seed retroactively if missing in v1-v4!)
	var seeded_xp := completed_count * 100 + total_stars * 35
	var raw_xp := maxi(0, int(raw.get("player_xp", 0)))
	out["player_xp"] = maxi(raw_xp, seeded_xp)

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

	out["master_volume"] = clampf(float(raw.get("master_volume", 1.0)), 0.0, 1.0)
	out["music_enabled"] = bool(raw.get("music_enabled", true))
	out["sfx_enabled"] = bool(raw.get("sfx_enabled", true))
	out["music_volume"] = clampf(float(raw.get("music_volume", 0.6)), 0.0, 1.0)
	out["sfx_volume"] = clampf(float(raw.get("sfx_volume", 0.85)), 0.0, 1.0)
	out["vibration_enabled"] = bool(raw.get("vibration_enabled", true))

	var eff := str(raw.get("effects_quality", "high"))
	out["effects_quality"] = eff if eff in ["low", "medium", "high"] else "high"
	out["screen_shake"] = bool(raw.get("screen_shake", true))
	var tr := str(raw.get("trail_intensity", "high"))
	out["trail_intensity"] = tr if tr in ["low", "medium", "high"] else "high"
	var pd := str(raw.get("particle_density", "high"))
	out["particle_density"] = pd if pd in ["low", "medium", "high"] else "high"
	out["control_sensitivity"] = clampf(float(raw.get("control_sensitivity", 1.0)), 0.85, 1.20)
	var ts := float(raw.get("ui_text_scale", 1.0))
	out["ui_text_scale"] = 1.10 if ts > 1.04 else 1.0
	var lang := str(raw.get("language", "en"))
	out["language"] = lang if lang in ["en"] else "en"
	out["reduced_motion"] = bool(raw.get("reduced_motion", false))
	out["high_contrast"] = bool(raw.get("high_contrast", false))

	var raw_stats: Variant = raw.get("stats", {})
	var st := _default_stats()
	if typeof(raw_stats) == TYPE_DICTIONARY:
		st["total_coins_collected"] = maxi(0, int(raw_stats.get("total_coins_collected", 0)))
		st["total_deaths"] = maxi(0, int(raw_stats.get("total_deaths", 0)))
		st["total_attempts"] = maxi(0, int(raw_stats.get("total_attempts", 0)))
		st["total_completed_runs"] = maxi(0, int(raw_stats.get("total_completed_runs", 0)))
		st["total_playtime"] = maxf(0.0, float(raw_stats.get("total_playtime", 0.0)))
		st["total_distance"] = maxf(0.0, float(raw_stats.get("total_distance", 0.0)))
		st["powerups_shield"] = maxi(0, int(raw_stats.get("powerups_shield", 0)))
		st["powerups_magnet"] = maxi(0, int(raw_stats.get("powerups_magnet", 0)))
		st["powerups_time_warp"] = maxi(0, int(raw_stats.get("powerups_time_warp", 0)))
		st["daily_completed"] = maxi(0, int(raw_stats.get("daily_completed", 0)))
		st["weekly_completed"] = maxi(0, int(raw_stats.get("weekly_completed", 0)))
		st["perfect_runs"] = maxi(0, int(raw_stats.get("perfect_runs", 0)))
		st["fastest_level_time"] = maxf(0.0, float(raw_stats.get("fastest_level_time", 0.0)))
	if int(st["total_coins_collected"]) < int(out["total_coins"]):
		st["total_coins_collected"] = int(out["total_coins"])
	if float(st["fastest_level_time"]) <= 0.0 and fastest_bt > 0.0:
		st["fastest_level_time"] = fastest_bt
	out["stats"] = st

	var raw_ach: Variant = raw.get("achievements", {})
	var ach := {}
	if typeof(raw_ach) == TYPE_DICTIONARY:
		for k in raw_ach.keys():
			if bool(raw_ach[k]):
				ach[str(k)] = true
	out["achievements"] = ach

	var raw_adates: Variant = raw.get("achievement_dates", {})
	var adates := {}
	if typeof(raw_adates) == TYPE_DICTIONARY:
		for k in raw_adates.keys():
			var ds := str(raw_adates[k])
			if not ds.is_empty():
				adates[str(k)] = ds
	out["achievement_dates"] = adates

	var raw_daily: Variant = raw.get("daily", {})
	var d := _default_daily()
	if typeof(raw_daily) == TYPE_DICTIONARY:
		d["date"] = str(raw_daily.get("date", ""))
		d["progress"] = maxi(0, int(raw_daily.get("progress", 0)))
		d["claimed"] = bool(raw_daily.get("claimed", false))
	out["daily"] = d

	var raw_dm: Variant = raw.get("daily_missions", {})
	var dm := _default_daily_missions()
	if typeof(raw_dm) == TYPE_DICTIONARY:
		var dm_d: Dictionary = raw_dm
		dm["date"] = str(dm_d.get("date", ""))
		dm["max_seen_date"] = str(dm_d.get("max_seen_date", dm["date"]))
		var dm_ms: Variant = dm_d.get("missions", [])
		if typeof(dm_ms) == TYPE_ARRAY:
			dm["missions"] = (dm_ms as Array).duplicate(true)
		var dm_ck: Variant = dm_d.get("claimed_keys", [])
		if typeof(dm_ck) == TYPE_ARRAY:
			var ck: Array[String] = []
			for x in (dm_ck as Array):
				var xs := str(x)
				if not xs.is_empty() and not ck.has(xs):
					ck.append(xs)
			dm["claimed_keys"] = ck
	out["daily_missions"] = dm

	var raw_lr: Variant = raw.get("login_rewards", {})
	var lr := _default_login_rewards()
	if typeof(raw_lr) == TYPE_DICTIONARY:
		lr["last_claim_date"] = str(raw_lr.get("last_claim_date", ""))
		lr["streak_day"] = clampi(int(raw_lr.get("streak_day", 0)), 0, 7)
		lr["total_claims"] = maxi(0, int(raw_lr.get("total_claims", 0)))
	out["login_rewards"] = lr

	var raw_wk: Variant = raw.get("weekly", {})
	var wk := _default_weekly()
	if typeof(raw_wk) == TYPE_DICTIONARY:
		var wk_d: Dictionary = raw_wk
		wk["week_key"] = str(wk_d.get("week_key", ""))
		wk["max_seen_week"] = str(wk_d.get("max_seen_week", wk["week_key"]))
		var wk_ms: Variant = wk_d.get("missions", [])
		if typeof(wk_ms) == TYPE_ARRAY:
			wk["missions"] = (wk_ms as Array).duplicate(true)
		var wk_ck: Variant = wk_d.get("claimed_keys", [])
		if typeof(wk_ck) == TYPE_ARRAY:
			var wck: Array[String] = []
			for x in (wk_ck as Array):
				var xs := str(x)
				if not xs.is_empty() and not wck.has(xs):
					wck.append(xs)
			wk["claimed_keys"] = wck
	out["weekly"] = wk

	var raw_intros: Variant = raw.get("seen_world_intros", {"1": true})
	var intros := {"1": true}
	if typeof(raw_intros) == TYPE_DICTIONARY:
		for k in raw_intros.keys():
			if bool(raw_intros[k]):
				intros[str(k)] = true
	out["seen_world_intros"] = intros

	# v6: Cosmetics (all defaults always owned, zero duplicate entries)
	var def_cos := _default_owned_cosmetics()
	var clean_cos: Array[String] = []
	for d_id in def_cos:
		if not clean_cos.has(d_id):
			clean_cos.append(d_id)
	var raw_cos: Variant = raw.get("purchased_cosmetics", [])
	if typeof(raw_cos) == TYPE_ARRAY:
		for cid in (raw_cos as Array):
			var cs := str(cid)
			if not cs.is_empty() and not clean_cos.has(cs):
				clean_cos.append(cs)
	out["purchased_cosmetics"] = clean_cos

	var eq_cos := _default_equipped_cosmetics()
	var raw_eq: Variant = raw.get("equipped_cosmetics", {})
	if typeof(raw_eq) == TYPE_DICTIONARY:
		for slot in eq_cos.keys():
			var chosen := str((raw_eq as Dictionary).get(slot, eq_cos[slot]))
			if chosen == "none" or clean_cos.has(chosen):
				eq_cos[slot] = chosen
	out["equipped_cosmetics"] = eq_cos

	# v6: Environments (Neon City default unlocked, campaign_default keeps world identity)
	var clean_envs: Array[String] = ["env_neon_city"]
	var raw_envs: Variant = raw.get("owned_environments", [])
	if typeof(raw_envs) == TYPE_ARRAY:
		for eid in (raw_envs as Array):
			var es := str(eid)
			if not es.is_empty() and not clean_envs.has(es):
				clean_envs.append(es)
	out["owned_environments"] = clean_envs
	var sel_env := str(raw.get("selected_environment", "campaign_default"))
	if sel_env != "campaign_default" and not clean_envs.has(sel_env):
		sel_env = "campaign_default"
	out["selected_environment"] = sel_env

	# v6: Daily Adventure records (365-day independent mode)
	var da := _default_daily_adventures()
	var raw_da: Variant = raw.get("daily_adventures", {})
	if typeof(raw_da) == TYPE_DICTIONARY:
		var rda: Dictionary = raw_da
		da["current_streak"] = maxi(0, int(rda.get("current_streak", 0)))
		da["longest_streak"] = maxi(int(da["current_streak"]), int(rda.get("longest_streak", 0)))
		da["last_completed_date"] = str(rda.get("last_completed_date", ""))
		da["max_seen_date"] = str(rda.get("max_seen_date", da["last_completed_date"]))
		da["total_completed"] = maxi(0, int(rda.get("total_completed", 0)))
		da["perfect_count"] = maxi(0, int(rda.get("perfect_count", 0)))
		var rh: Variant = rda.get("history", {})
		if typeof(rh) == TYPE_DICTIONARY:
			da["history"] = (rh as Dictionary).duplicate(true)
		var rcr: Variant = rda.get("claimed_rewards", {})
		if typeof(rcr) == TYPE_DICTIONARY:
			da["claimed_rewards"] = (rcr as Dictionary).duplicate(true)
		var rms: Variant = rda.get("milestones", {})
		if typeof(rms) == TYPE_DICTIONARY:
			da["milestones"] = (rms as Dictionary).duplicate(true)
		if int(da["total_completed"]) < (da["history"] as Dictionary).size():
			da["total_completed"] = (da["history"] as Dictionary).size()
	out["daily_adventures"] = da

	var computed_bought := maxi(0, clean_cos.size() - def_cos.size()) + maxi(0, clean_envs.size() - 1)
	out["shop_purchase_count"] = maxi(int(raw.get("shop_purchase_count", 0)), computed_bought)
	return out

func save_data() -> void:
	# Atomic-safe write: write JSON to .tmp, verify, then swap over target file.
	var payload := JSON.stringify(data, "\t")
	var tmp := FileAccess.open(SAVE_TMP_PATH, FileAccess.WRITE)
	if tmp == null:
		push_warning("SaveManager: Could not write temp save file at %s" % SAVE_TMP_PATH)
		return
	tmp.store_string(payload)
	tmp.close()

	var abs_tmp := ProjectSettings.globalize_path(SAVE_TMP_PATH)
	var abs_dst := ProjectSettings.globalize_path(SAVE_PATH)
	var abs_bak := ProjectSettings.globalize_path(SAVE_BAK_PATH)
	if FileAccess.file_exists(SAVE_TMP_PATH):
		if FileAccess.file_exists(SAVE_PATH):
			DirAccess.copy_absolute(abs_dst, abs_bak)
			DirAccess.remove_absolute(abs_dst)
		var ren_err := DirAccess.rename_absolute(abs_tmp, abs_dst)
		if ren_err != OK:
			var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
			if f != null:
				f.store_string(payload)
				f.close()
	data_changed.emit()

func get_player_name() -> String:
	return str(data.get("player_name", "PILOT"))

func set_player_name(new_name: String) -> void:
	var cleaned := new_name.strip_edges().to_upper().substr(0, 14)
	data["player_name"] = cleaned if not cleaned.is_empty() else "PILOT"
	save_data()

func xp_needed_for_level(lvl: int) -> int:
	return 350 + maxi(0, lvl - 1) * 120

func get_player_level_info() -> Dictionary:
	var total := maxi(0, int(data.get("player_xp", 0)))
	var lvl := 1
	var rem := total
	while true:
		var need := xp_needed_for_level(lvl)
		if rem < need:
			return {
				"level": lvl,
				"total_xp": total,
				"xp_in_level": rem,
				"xp_needed": need,
				"ratio": clampf(float(rem) / float(need), 0.0, 1.0),
			}
		rem -= need
		lvl += 1
	return {"level": 1, "total_xp": 0, "xp_in_level": 0, "xp_needed": 350, "ratio": 0.0}

func add_xp(amount: int, notify_level_up: bool = true) -> Dictionary:
	if amount <= 0:
		return {"leveled_up": false, "levels_gained": 0, "new_level": int(get_player_level_info()["level"]), "bonus_coins": 0}
	var prev_lvl := int(get_player_level_info()["level"])
	data["player_xp"] = maxi(0, int(data.get("player_xp", 0)) + amount)
	var after_info := get_player_level_info()
	var new_lvl := int(after_info["level"])
	var gained := maxi(0, new_lvl - prev_lvl)
	var bonus_coins := gained * 50
	if bonus_coins > 0:
		data["total_coins"] = int(data["total_coins"]) + bonus_coins
		var st := get_stats()
		st["total_coins_collected"] = int(st.get("total_coins_collected", 0)) + bonus_coins
	save_data()
	if gained > 0 and notify_level_up and GameManager != null and GameManager.has_method("show_toast"):
		GameManager.show_toast("LEVEL UP! LVL %d" % new_lvl, "Pilot Rank Reward: +%d coins" % bonus_coins, Color("#00BCEB"))
		AudioManager.play_sfx("achievement", 0.0, 0.72)
	return {"leveled_up": gained > 0, "levels_gained": gained, "new_level": new_lvl, "bonus_coins": bonus_coins}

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

func get_completed_world_count() -> int:
	var c := 0
	for w in range(1, TOTAL_WORLDS + 1):
		if get_world_completed_count(w) >= 10:
			c += 1
	return c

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

func record_stat_attempt() -> void:
	var st := get_stats()
	st["total_attempts"] = int(st.get("total_attempts", 0)) + 1
	save_data()

func record_stat_distance(px: float) -> void:
	if px <= 0.0:
		return
	var st := get_stats()
	st["total_distance"] = float(st.get("total_distance", 0.0)) + px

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

func get_owned_skin_count() -> int:
	return (data["purchased_skins"] as Array).size()

func grant_reward_skin(skin_id: String) -> bool:
	if skin_id.is_empty() or has_skin(skin_id):
		return false
	data["purchased_skins"].append(skin_id)
	save_data()
	return true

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
	var first_clear := not bool(data["completed_levels"].get(key, false))
	var prev_star_count := get_level_stars(level_num)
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

	data["level_stars"][key] = maxi(prev_star_count, best_stars)
	var new_stars_gained := maxi(0, int(data["level_stars"][key]) - prev_star_count)

	var safe_time := maxf(0.01, completion_time)
	var prev_time := get_level_best_time(level_num)
	var is_new_best := false
	if prev_time <= 0.0 or safe_time < prev_time:
		data["level_best_times"][key] = safe_time
		is_new_best = true

	var st := get_stats()
	st["total_completed_runs"] = int(st["total_completed_runs"]) + 1
	if run_stars >= 3:
		st["perfect_runs"] = int(st.get("perfect_runs", 0)) + 1
	var cur_fast := float(st.get("fastest_level_time", 0.0))
	if cur_fast <= 0.0 or safe_time < cur_fast:
		st["fastest_level_time"] = safe_time
	if earned_coins > 0:
		data["total_coins"] = int(data["total_coins"]) + earned_coins
		st["total_coins_collected"] = int(st["total_coins_collected"]) + earned_coins

	# Award real XP (generous on first clear + new stars, modest on replays)
	var world_cleared_bonus := (250 if (first_clear and level_num % 10 == 0 and get_world_completed_count(int(level_num / 10)) >= 10) else 0)
	var xp_earned := (100 if first_clear else 20) + new_stars_gained * 35 + world_cleared_bonus
	var xp_res := add_xp(xp_earned, true)
	return {
		"run_stars": run_stars,
		"best_stars": data["level_stars"][key],
		"is_new_best": is_new_best,
		"best_time": data["level_best_times"][key],
		"xp_earned": xp_earned,
		"leveled_up": bool(xp_res["leveled_up"]),
		"new_level": int(xp_res["new_level"]),
		"world_cleared": (level_num % 10 == 0 and get_world_completed_count(int(level_num / 10)) >= 10),
	}

func set_audio_setting(key: String, value: Variant) -> void:
	if key in [
		"master_volume", "music_enabled", "sfx_enabled", "music_volume", "sfx_volume",
		"vibration_enabled", "effects_quality", "screen_shake", "trail_intensity",
		"particle_density", "control_sensitivity", "ui_text_scale", "language",
		"reduced_motion", "high_contrast", "player_name",
	]:
		if key == "control_sensitivity":
			data[key] = clampf(float(value), 0.85, 1.20)
		else:
			data[key] = value
		save_data()

func reset_settings_to_default() -> void:
	data["master_volume"] = 1.0
	data["music_enabled"] = true
	data["sfx_enabled"] = true
	data["music_volume"] = 0.6
	data["sfx_volume"] = 0.85
	data["vibration_enabled"] = true
	data["effects_quality"] = "high"
	data["screen_shake"] = true
	data["trail_intensity"] = "high"
	data["particle_density"] = "high"
	data["control_sensitivity"] = 1.0
	data["ui_text_scale"] = 1.0
	data["language"] = "en"
	data["reduced_motion"] = false
	data["high_contrast"] = false
	save_data()
	AudioManager.apply_settings()

func get_save_summary() -> Dictionary:
	var exists := FileAccess.file_exists(SAVE_PATH)
	var bytes := 0
	if exists:
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f != null:
			bytes = f.get_length()
			f.close()
	return {
		"version": SAVE_VERSION,
		"path": SAVE_PATH,
		"exists": exists,
		"bytes": bytes,
		"levels_cleared": get_completed_level_count(),
		"stars": get_total_stars(),
		"skins": get_owned_skin_count(),
		"cosmetics": get_purchased_cosmetic_count(),
		"environments": get_owned_environment_count(),
		"daily_adventures_completed": int(get_daily_adventures_data().get("total_completed", 0)),
	}

# ==============================================================================
# v6: COIN SHOP COSMETICS API (Duplicate-safe, immediate save, restore-safe)
# ==============================================================================
func _ensure_cosmetic_fields() -> void:
	if not data.has("purchased_cosmetics") or typeof(data["purchased_cosmetics"]) != TYPE_ARRAY:
		data["purchased_cosmetics"] = _default_owned_cosmetics()
	if not data.has("equipped_cosmetics") or typeof(data["equipped_cosmetics"]) != TYPE_DICTIONARY:
		data["equipped_cosmetics"] = _default_equipped_cosmetics()

func has_cosmetic(item_id: String) -> bool:
	_ensure_cosmetic_fields()
	if item_id == "none":
		return true
	return (data["purchased_cosmetics"] as Array).has(item_id)

func get_purchased_cosmetic_count() -> int:
	_ensure_cosmetic_fields()
	var defaults := _default_owned_cosmetics()
	var count := 0
	for cid in (data["purchased_cosmetics"] as Array):
		if not defaults.has(str(cid)):
			count += 1
	return count

func get_total_shop_purchases() -> int:
	return get_purchased_cosmetic_count() + maxi(0, get_owned_environment_count() - 1)

func has_owned_legendary_item() -> bool:
	_ensure_cosmetic_fields()
	if CosmeticCatalog != null:
		for cid in (data["purchased_cosmetics"] as Array):
			var info := CosmeticCatalog.get_item(str(cid))
			if str(info.get("tier", "")) == "LEGENDARY":
				return true
	if EnvironmentCatalog != null:
		for eid in get_owned_environments():
			var env := EnvironmentCatalog.get_environment(str(eid))
			if str(env.get("tier", "")) == "LEGENDARY":
				return true
	return false

func purchase_cosmetic(item_id: String, price: int, slot: String = "") -> bool:
	_ensure_cosmetic_fields()
	if item_id.is_empty() or price < 0:
		return false
	# Strict duplicate-purchase protection: never subtract coins twice!
	if has_cosmetic(item_id):
		return false
	if not spend_coins(price):
		return false
	(data["purchased_cosmetics"] as Array).append(item_id)
	if not slot.is_empty():
		data["equipped_cosmetics"][slot] = item_id
	data["shop_purchase_count"] = maxi(int(data.get("shop_purchase_count", 0)) + 1, get_total_shop_purchases())
	save_data()
	return true

func equip_cosmetic(slot: String, item_id: String) -> bool:
	_ensure_cosmetic_fields()
	if slot.is_empty():
		return false
	if item_id != "none" and not has_cosmetic(item_id):
		return false
	data["equipped_cosmetics"][slot] = item_id
	save_data()
	return true

func unequip_cosmetic(slot: String) -> void:
	_ensure_cosmetic_fields()
	var defaults := _default_equipped_cosmetics()
	data["equipped_cosmetics"][slot] = str(defaults.get(slot, "none"))
	save_data()

func get_equipped_cosmetic(slot: String) -> String:
	_ensure_cosmetic_fields()
	var defaults := _default_equipped_cosmetics()
	return str((data["equipped_cosmetics"] as Dictionary).get(slot, defaults.get(slot, "none")))

# ==============================================================================
# v6: ENVIRONMENT COLLECTION API (Strictly Cosmetic!)
# ==============================================================================
func _ensure_env_fields() -> void:
	if not data.has("owned_environments") or typeof(data["owned_environments"]) != TYPE_ARRAY:
		data["owned_environments"] = ["env_neon_city"]
	if not data.has("selected_environment"):
		data["selected_environment"] = "campaign_default"

func get_owned_environments() -> Array:
	_ensure_env_fields()
	return data["owned_environments"]

func has_environment(env_id: String) -> bool:
	_ensure_env_fields()
	return env_id == "campaign_default" or (data["owned_environments"] as Array).has(env_id)

func get_owned_environment_count() -> int:
	_ensure_env_fields()
	return (data["owned_environments"] as Array).size()

func get_selected_environment() -> String:
	_ensure_env_fields()
	var sel := str(data.get("selected_environment", "campaign_default"))
	if sel != "campaign_default" and not has_environment(sel):
		return "campaign_default"
	return sel

func purchase_environment(env_id: String, price: int) -> bool:
	_ensure_env_fields()
	if env_id.is_empty() or env_id == "campaign_default" or price < 0:
		return false
	if has_environment(env_id):
		return false
	if not spend_coins(price):
		return false
	(data["owned_environments"] as Array).append(env_id)
	data["selected_environment"] = env_id
	data["shop_purchase_count"] = maxi(int(data.get("shop_purchase_count", 0)) + 1, get_total_shop_purchases())
	save_data()
	return true

func select_environment(env_id: String) -> bool:
	_ensure_env_fields()
	if not has_environment(env_id):
		return false
	data["selected_environment"] = env_id
	save_data()
	return true

# ==============================================================================
# v6: DAILY ADVENTURES DATA ACCESSOR
# ==============================================================================
func get_daily_adventures_data() -> Dictionary:
	if not data.has("daily_adventures") or typeof(data["daily_adventures"]) != TYPE_DICTIONARY:
		data["daily_adventures"] = _default_daily_adventures()
	return data["daily_adventures"]
