extends Node

## Offline deterministic Weekly Challenges system for GRAVITY FLIP 4.0 (Next BuildX).
## Uses local calendar year-week key (YYYY-WXX). Zero online dependencies.
## Persists progress locally with single-claim protection.

signal weekly_updated

const WEEKLY_POOL := [
	{"type": "levels", "title": "WEEKLY MARATHON", "desc": "Complete 15 levels this week", "target": 15, "reward": 180, "xp": 280},
	{"type": "stars", "title": "CONSTELLATION RUN", "desc": "Collect 30 Energy Stars this week", "target": 30, "reward": 200, "xp": 320},
	{"type": "flawless", "title": "ACE PILOT", "desc": "Clear 5 levels without dying", "target": 5, "reward": 220, "xp": 350},
	{"type": "coins", "title": "GOLD VAULT", "desc": "Earn 250 coins this week", "target": 250, "reward": 160, "xp": 240},
	{"type": "world_clear", "title": "SECTOR SWEEP", "desc": "Complete 10 levels in a row or world", "target": 10, "reward": 240, "xp": 380},
]

func get_week_key(date_dict: Dictionary = {}) -> String:
	var dt := date_dict if not date_dict.is_empty() else Time.get_date_dict_from_system()
	var y := int(dt["year"])
	var m := int(dt["month"])
	var d := int(dt["day"])
	var days_in_month := [31, 29 if (y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)) else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var doy := d
	for i in range(m - 1):
		doy += int(days_in_month[i])
	var week := clampi(int((doy - 1) / 7) + 1, 1, 53)
	return "%04d-W%02d" % [y, week]

func get_challenges_for_week(week_key: String = "") -> Array[Dictionary]:
	var key := week_key if not week_key.is_empty() else get_week_key()
	var rng := RandomNumberGenerator.new()
	rng.seed = abs(key.hash()) + 404040
	var picks: Array[int] = []
	while picks.size() < 3:
		var idx := rng.randi_range(0, WEEKLY_POOL.size() - 1)
		if not picks.has(idx):
			picks.append(idx)
	var out: Array[Dictionary] = []
	for s in range(3):
		var ch: Dictionary = WEEKLY_POOL[picks[s]].duplicate(true)
		ch["week_key"] = key
		ch["slot"] = s
		out.append(ch)
	return out

func _ensure_week_state() -> Dictionary:
	var wk_key := get_week_key()
	if not SaveManager.data.has("weekly") or typeof(SaveManager.data["weekly"]) != TYPE_DICTIONARY:
		SaveManager.data["weekly"] = {"week_key": "", "max_seen_week": "", "missions": [], "claimed_keys": []}
	var wk: Dictionary = SaveManager.data["weekly"]
	var max_seen := str(wk.get("max_seen_week", ""))
	if str(wk.get("week_key", "")) != wk_key or (wk.get("missions", []) as Array).size() != 3:
		var is_rollback := (not max_seen.is_empty() and wk_key < max_seen)
		var chs := get_challenges_for_week(wk_key)
		var ckeys: Array = wk.get("claimed_keys", [])
		var slots: Array = []
		for i in range(3):
			var ck := "%s:%d" % [wk_key, i]
			slots.append({"type": str(chs[i]["type"]), "progress": 0, "claimed": ckeys.has(ck) or is_rollback})
		wk["week_key"] = wk_key
		if wk_key > max_seen:
			wk["max_seen_week"] = wk_key
		wk["missions"] = slots
		SaveManager.save_data()
	return wk

func get_missions() -> Array[Dictionary]:
	var wk := _ensure_week_state()
	var key := str(wk["week_key"])
	var chs := get_challenges_for_week(key)
	var slots: Array = wk["missions"]
	var ckeys: Array = wk.get("claimed_keys", [])
	var out: Array[Dictionary] = []
	for i in range(3):
		var ch := chs[i]
		var slot: Dictionary = slots[i]
		var target := maxi(1, int(ch["target"]))
		var prog := mini(int(slot.get("progress", 0)), target)
		var claimed := bool(slot.get("claimed", false)) or ckeys.has("%s:%d" % [key, i])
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
	var ms := get_missions()
	var claimable := 0
	for m in ms:
		if bool(m["can_claim"]):
			claimable += 1
	return {
		"week_key": get_week_key(),
		"missions": ms,
		"claimable_count": claimable,
	}

func _add_progress_for_type(w_type: String, amount: int) -> void:
	if amount <= 0:
		return
	var wk := _ensure_week_state()
	var chs := get_challenges_for_week(str(wk["week_key"]))
	var slots: Array = wk["missions"]
	var changed := false
	for i in range(3):
		if str(chs[i]["type"]) == w_type and not bool(slots[i].get("claimed", false)):
			var target := int(chs[i]["target"])
			var prev := int(slots[i].get("progress", 0))
			slots[i]["progress"] = mini(target, prev + amount)
			if int(slots[i]["progress"]) != prev:
				changed = true
				if prev < target and int(slots[i]["progress"]) >= target:
					AudioManager.play_sfx("daily_done", 0.0, 0.72)
					if GameManager.has_method("show_toast"):
						GameManager.show_toast("WEEKLY COMPLETE!", "Claim +%dc & +%dXP" % [int(chs[i]["reward"]), int(chs[i]["xp"])], Color("#E5B84B"))
	if changed:
		SaveManager.save_data()
		weekly_updated.emit()

func on_coins_collected(amount: int) -> void:
	_add_progress_for_type("coins", amount)

func on_stars_collected(count: int) -> void:
	_add_progress_for_type("stars", count)

func on_level_completed(died_in_session: bool, world_completed_now: bool) -> void:
	_add_progress_for_type("levels", 1)
	if not died_in_session:
		_add_progress_for_type("flawless", 1)
	if world_completed_now:
		_add_progress_for_type("world_clear", 10)
	else:
		_add_progress_for_type("world_clear", 1)

func claim_mission(slot_idx: int) -> Dictionary:
	var ms := get_missions()
	if slot_idx < 0 or slot_idx >= ms.size():
		return {"coins": 0, "xp": 0}
	var m := ms[slot_idx]
	if not bool(m["can_claim"]):
		return {"coins": 0, "xp": 0}
	var wk := _ensure_week_state()
	var key := str(wk["week_key"])
	var slots: Array = wk["missions"]
	slots[slot_idx]["claimed"] = true
	var ck := "%s:%d" % [key, slot_idx]
	var ckeys: Array = wk.get("claimed_keys", [])
	if not ckeys.has(ck):
		ckeys.append(ck)
	if ckeys.size() > 60:
		ckeys = ckeys.slice(ckeys.size() - 60)
	wk["claimed_keys"] = ckeys
	var coins := int(m["challenge"]["reward"])
	var xp := int(m["challenge"]["xp"])
	var stats := SaveManager.get_stats()
	stats["weekly_completed"] = int(stats.get("weekly_completed", 0)) + 1
	SaveManager.add_coins(coins, false)
	SaveManager.add_xp(xp, true)
	AudioManager.play_sfx("complete", 0.0, 0.78)
	weekly_updated.emit()
	return {"coins": coins, "xp": xp}
