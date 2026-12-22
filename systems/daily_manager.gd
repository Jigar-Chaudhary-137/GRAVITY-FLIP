extends Node

## Offline Daily Missions (3 deterministic slots) + 7-Day Login Reward Calendar
## for GRAVITY FLIP 4.0 (Next BuildX).
## Note: Local/offline only — no server sync or server-side anti-cheat.
## Tracks claimed date:slot keys and max_seen_date to resist simple device-clock rollbacks.

signal challenge_updated

const POOL := [
	{"type": "coins", "title": "COIN RUSH", "desc": "Collect 50 coins today", "target": 50, "reward": 65, "xp": 90, "accent": Color("#E5B84B")},
	{"type": "levels", "title": "TRIPLE FLIGHT", "desc": "Complete 3 levels today", "target": 3, "reward": 75, "xp": 110, "accent": Color("#00BCEB")},
	{"type": "stars_earn", "title": "STAR HUNTER", "desc": "Collect 2 Energy Stars", "target": 2, "reward": 60, "xp": 85, "accent": Color("#E5B84B")},
	{"type": "stars_run", "title": "STAR SEEKER", "desc": "Finish a level with 2+ stars", "target": 1, "reward": 60, "xp": 80, "accent": Color("#E5B84B")},
	{"type": "no_death", "title": "FLAWLESS RUN", "desc": "Finish a level without dying", "target": 1, "reward": 80, "xp": 120, "accent": Color("#22C55E")},
	{"type": "powerups", "title": "SHIELD SURGE", "desc": "Use 3 power-ups today", "target": 3, "reward": 55, "xp": 85, "accent": Color("#00BCEB")},
	{"type": "no_shield", "title": "PURE SKILL", "desc": "Clear a level without a Shield", "target": 1, "reward": 70, "xp": 100, "accent": Color("#A855F7")},
	{"type": "survive", "title": "ENDURANCE RUN", "desc": "Fly 20 seconds in one run", "target": 20, "reward": 50, "xp": 75, "accent": Color("#38BDF8")},
]

const LOGIN_REWARDS := [
	{"day": 1, "label": "30 Coins", "coins": 30, "xp": 0, "tag": "COIN"},
	{"day": 2, "label": "120 XP", "coins": 0, "xp": 120, "tag": "XP"},
	{"day": 3, "label": "50 Coins", "coins": 50, "xp": 0, "tag": "COIN"},
	{"day": 4, "label": "40c + 150XP", "coins": 40, "xp": 150, "tag": "BONUS"},
	{"day": 5, "label": "75 Coins", "coins": 75, "xp": 0, "tag": "COIN"},
	{"day": 6, "label": "60c + 250XP", "coins": 60, "xp": 250, "tag": "RARE"},
	{"day": 7, "label": "120c + 400XP", "coins": 120, "xp": 400, "tag": "SPECIAL"},
]

func get_today_key() -> String:
	var dt := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]

func get_challenge_for_date(date_key: String = "") -> Dictionary:
	return get_challenges_for_date(date_key)[0]

func get_challenges_for_date(date_key: String = "") -> Array[Dictionary]:
	var key := date_key if not date_key.is_empty() else get_today_key()
	var rng := RandomNumberGenerator.new()
	rng.seed = abs(key.hash()) + 202604
	var indices: Array[int] = []
	while indices.size() < 3:
		var pick := rng.randi_range(0, POOL.size() - 1)
		if not indices.has(pick):
			indices.append(pick)
	var out: Array[Dictionary] = []
	for s_i in range(3):
		var ch: Dictionary = POOL[indices[s_i]].duplicate(true)
		ch["date"] = key
		ch["slot"] = s_i
		out.append(ch)
	return out

func _ensure_today_state() -> Dictionary:
	var today := get_today_key()
	if not SaveManager.data.has("daily_missions") or typeof(SaveManager.data["daily_missions"]) != TYPE_DICTIONARY:
		SaveManager.data["daily_missions"] = {"date": "", "max_seen_date": "", "missions": [], "claimed_keys": []}
	var dm: Dictionary = SaveManager.data["daily_missions"]
	var max_seen := str(dm.get("max_seen_date", ""))
	if str(dm.get("date", "")) != today or (dm.get("missions", []) as Array).size() != 3:
		# Prevent simple backwards-clock rollback from resetting today's claimed slots
		var is_rollback := (not max_seen.is_empty() and today < max_seen)
		var chs := get_challenges_for_date(today)
		var slots: Array = []
		var claimed_keys: Array = dm.get("claimed_keys", [])
		for i in range(3):
			var ckey := "%s:%d" % [today, i]
			var already_claimed := claimed_keys.has(ckey) or is_rollback
			slots.append({"type": str(chs[i]["type"]), "progress": 0, "claimed": already_claimed})
		dm["date"] = today
		if today > max_seen:
			dm["max_seen_date"] = today
		dm["missions"] = slots
		# Keep legacy single-slot mirror synchronized
		SaveManager.data["daily"] = {"date": today, "progress": 0, "claimed": bool(slots[0]["claimed"])}
		SaveManager.save_data()
	return dm

func get_missions() -> Array[Dictionary]:
	var dm := _ensure_today_state()
	var today := str(dm["date"])
	var chs := get_challenges_for_date(today)
	var slots: Array = dm["missions"]
	var claimed_keys: Array = dm.get("claimed_keys", [])
	var out: Array[Dictionary] = []
	for i in range(3):
		var ch := chs[i]
		var slot: Dictionary = slots[i]
		var target := maxi(1, int(ch["target"]))
		var prog := mini(int(slot.get("progress", 0)), target)
		var ckey := "%s:%d" % [today, i]
		var claimed := bool(slot.get("claimed", false)) or claimed_keys.has(ckey)
		var completed := prog >= target
		out.append({
			"slot": i,
			"challenge": ch,
			"progress": prog,
			"target": target,
			"completed": completed,
			"claimed": claimed,
			"can_claim": completed and not claimed,
		})
	return out

func get_status() -> Dictionary:
	# Backwards-compatible status dict (exposes slot 0 + full missions array)
	var missions := get_missions()
	var m0 := missions[0]
	var claimable_count := 0
	var done_count := 0
	for m in missions:
		if bool(m["can_claim"]):
			claimable_count += 1
		if bool(m["completed"]) or bool(m["claimed"]):
			done_count += 1
	return {
		"challenge": m0["challenge"],
		"progress": m0["progress"],
		"target": m0["target"],
		"completed": m0["completed"],
		"claimed": m0["claimed"],
		"can_claim": m0["can_claim"],
		"missions": missions,
		"claimable_count": claimable_count,
		"done_count": done_count,
	}

func _add_progress(amount: int, is_max_mode: bool = false) -> void:
	# Legacy test hook: advances slot 0 directly.
	_add_progress_slot(0, amount, is_max_mode)

func _add_progress_for_type(m_type: String, amount: int, is_max_mode: bool = false) -> void:
	var dm := _ensure_today_state()
	var chs := get_challenges_for_date(str(dm["date"]))
	for i in range(3):
		if str(chs[i]["type"]) == m_type:
			_add_progress_slot(i, amount, is_max_mode)

func _add_progress_slot(slot_idx: int, amount: int, is_max_mode: bool = false) -> void:
	if amount <= 0 or slot_idx < 0 or slot_idx >= 3:
		return
	var dm := _ensure_today_state()
	var slots: Array = dm["missions"]
	var slot: Dictionary = slots[slot_idx]
	if bool(slot.get("claimed", false)):
		return
	var chs := get_challenges_for_date(str(dm["date"]))
	var ch := chs[slot_idx]
	var target := int(ch["target"])
	var prev := int(slot.get("progress", 0))
	slot["progress"] = mini(target, maxi(prev, amount)) if is_max_mode else mini(target, prev + amount)
	if int(slot["progress"]) != prev:
		if slot_idx == 0:
			SaveManager.data["daily"]["progress"] = int(slot["progress"])
		SaveManager.save_data()
		challenge_updated.emit()
		if prev < target and int(slot["progress"]) >= target:
			AudioManager.play_sfx("daily_done", 0.0, 0.72)
			if GameManager.has_method("show_toast"):
				GameManager.show_toast("MISSION COMPLETE!", "Claim +%dc & +%dXP" % [int(ch["reward"]), int(ch["xp"])], Color("#00BCEB"))

func on_coins_collected(amount: int) -> void:
	_add_progress_for_type("coins", amount)

func on_stars_collected(count: int) -> void:
	_add_progress_for_type("stars_earn", count)

func on_powerup_used() -> void:
	_add_progress_for_type("powerups", 1)

func on_run_survived(seconds: float) -> void:
	_add_progress_for_type("survive", int(floor(seconds)), true)

func on_level_completed(stars_earned: int, died_in_session: bool, used_shield: bool) -> void:
	_add_progress_for_type("levels", 1)
	if stars_earned >= 2:
		_add_progress_for_type("stars_run", 1)
	if not died_in_session:
		_add_progress_for_type("no_death", 1)
	if not used_shield:
		_add_progress_for_type("no_shield", 1)

func claim_mission(slot_idx: int) -> Dictionary:
	var missions := get_missions()
	if slot_idx < 0 or slot_idx >= missions.size():
		return {"coins": 0, "xp": 0}
	var m := missions[slot_idx]
	if not bool(m["can_claim"]):
		return {"coins": 0, "xp": 0}
	var dm := _ensure_today_state()
	var today := str(dm["date"])
	var slots: Array = dm["missions"]
	slots[slot_idx]["claimed"] = true
	var ckey := "%s:%d" % [today, slot_idx]
	var ckeys: Array = dm.get("claimed_keys", [])
	if not ckeys.has(ckey):
		ckeys.append(ckey)
	if ckeys.size() > 90:
		ckeys = ckeys.slice(ckeys.size() - 90)
	dm["claimed_keys"] = ckeys
	if slot_idx == 0:
		SaveManager.data["daily"]["claimed"] = true
	var coins := int(m["challenge"]["reward"])
	var xp := int(m["challenge"]["xp"])
	var stats := SaveManager.get_stats()
	stats["daily_completed"] = int(stats["daily_completed"]) + 1
	SaveManager.add_coins(coins, false)
	SaveManager.add_xp(xp, true)
	AudioManager.play_sfx("complete", 0.0, 0.72)
	challenge_updated.emit()
	return {"coins": coins, "xp": xp}

func claim_reward() -> int:
	# Claims first claimable mission (backwards-compatible helper).
	var missions := get_missions()
	for i in range(missions.size()):
		if bool(missions[i]["can_claim"]):
			var r := claim_mission(i)
			return int(r["coins"])
	return 0

# ==============================================================================
# 7-DAY OFFLINE LOGIN REWARD CALENDAR
# ==============================================================================
func get_login_status() -> Dictionary:
	if not SaveManager.data.has("login_rewards") or typeof(SaveManager.data["login_rewards"]) != TYPE_DICTIONARY:
		SaveManager.data["login_rewards"] = {"last_claim_date": "", "streak_day": 0, "total_claims": 0}
	var lr: Dictionary = SaveManager.data["login_rewards"]
	var today := get_today_key()
	var last := str(lr.get("last_claim_date", ""))
	var streak := clampi(int(lr.get("streak_day", 0)), 0, 7)
	var claimed_today := (not last.is_empty() and today <= last)
	var next_day := (streak % 7) + 1
	return {
		"streak_day": streak,
		"next_day": next_day,
		"claimed_today": claimed_today,
		"can_claim": not claimed_today,
		"total_claims": int(lr.get("total_claims", 0)),
		"rewards": LOGIN_REWARDS,
	}

func claim_login_reward() -> Dictionary:
	var st := get_login_status()
	if not bool(st["can_claim"]):
		return {"day": 0, "coins": 0, "xp": 0}
	var next_day := int(st["next_day"])
	var rew: Dictionary = LOGIN_REWARDS[next_day - 1]
	var lr: Dictionary = SaveManager.data["login_rewards"]
	lr["last_claim_date"] = get_today_key()
	lr["streak_day"] = next_day
	lr["total_claims"] = int(lr.get("total_claims", 0)) + 1
	var coins := int(rew["coins"])
	var xp := int(rew["xp"])
	if coins > 0:
		SaveManager.add_coins(coins, false)
	if xp > 0:
		SaveManager.add_xp(xp, true)
	else:
		SaveManager.save_data()
	AudioManager.play_sfx("unlock", 0.0, 0.78)
	challenge_updated.emit()
	return {"day": next_day, "coins": coins, "xp": xp}
