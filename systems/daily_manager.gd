extends Node

## Offline deterministic Daily Challenge system for GRAVITY FLIP 2.0 (Next BuildX).
## Generates one consistent challenge per local calendar date (YYYY-MM-DD).
## Note: Local/offline only — no server sync or server-side anti-cheat.

signal challenge_updated

const POOL := [
	{"type": "coins", "title": "COIN RUSH", "desc": "Collect 20 coins today", "target": 20, "reward": 55, "accent": Color("#ffd166")},
	{"type": "stars_run", "title": "STAR SEEKER", "desc": "Finish any level with 2+ stars", "target": 1, "reward": 60, "accent": Color("#ffe58a")},
	{"type": "no_death", "title": "FLAWLESS FLIGHT", "desc": "Clear any level without dying", "target": 1, "reward": 75, "accent": Color("#2dd4bf")},
	{"type": "powerups", "title": "POWER SURGE", "desc": "Use 2 power-ups today", "target": 2, "reward": 50, "accent": Color("#00e5ff")},
	{"type": "no_shield", "title": "PURE SKILL", "desc": "Clear a level without using a Shield", "target": 1, "reward": 65, "accent": Color("#c084fc")},
	{"type": "survive", "title": "ENDURANCE RUN", "desc": "Fly for 20 seconds in one run", "target": 20, "reward": 50, "accent": Color("#38bdf8")},
]

func get_today_key() -> String:
	var dt := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]

func get_challenge_for_date(date_key: String = "") -> Dictionary:
	var key := date_key if not date_key.is_empty() else get_today_key()
	var seed_val := key.hash()
	var rng := RandomNumberGenerator.new()
	rng.seed = abs(seed_val) + 202602
	var idx := rng.randi_range(0, POOL.size() - 1)
	var ch: Dictionary = POOL[idx].duplicate(true)
	ch["date"] = key
	return ch

func _ensure_today_state() -> Dictionary:
	var today := get_today_key()
	if not SaveManager.data.has("daily") or typeof(SaveManager.data["daily"]) != TYPE_DICTIONARY:
		SaveManager.data["daily"] = {"date": today, "progress": 0, "claimed": false}
		SaveManager.save_data()
	var d: Dictionary = SaveManager.data["daily"]
	if str(d.get("date", "")) != today:
		d["date"] = today
		d["progress"] = 0
		d["claimed"] = false
		SaveManager.save_data()
	return d

func get_status() -> Dictionary:
	var ch := get_challenge_for_date()
	var d := _ensure_today_state()
	var prog := mini(int(d["progress"]), int(ch["target"]))
	var completed := prog >= int(ch["target"])
	return {
		"challenge": ch,
		"progress": prog,
		"target": int(ch["target"]),
		"completed": completed,
		"claimed": bool(d["claimed"]),
		"can_claim": completed and not bool(d["claimed"]),
	}

func _add_progress(amount: int, is_max_mode: bool = false) -> void:
	if amount <= 0:
		return
	var ch := get_challenge_for_date()
	var d := _ensure_today_state()
	if bool(d["claimed"]):
		return
	var target := int(ch["target"])
	var prev := int(d["progress"])
	if is_max_mode:
		d["progress"] = mini(target, maxi(prev, amount))
	else:
		d["progress"] = mini(target, prev + amount)
	if int(d["progress"]) != prev:
		SaveManager.save_data()
		challenge_updated.emit()
		if prev < target and int(d["progress"]) >= target:
			AudioManager.play_sfx("daily_done", 0.0, 0.72)
			if GameManager.has_method("show_toast"):
				GameManager.show_toast("DAILY COMPLETE!", "Claim +%d coins in Daily" % int(ch["reward"]), ch["accent"])

func on_coins_collected(amount: int) -> void:
	if str(get_challenge_for_date()["type"]) == "coins":
		_add_progress(amount)

func on_powerup_used() -> void:
	if str(get_challenge_for_date()["type"]) == "powerups":
		_add_progress(1)

func on_run_survived(seconds: float) -> void:
	if str(get_challenge_for_date()["type"]) == "survive":
		_add_progress(int(floor(seconds)), true)

func on_level_completed(stars_earned: int, died_in_session: bool, used_shield: bool) -> void:
	var t := str(get_challenge_for_date()["type"])
	if t == "stars_run" and stars_earned >= 2:
		_add_progress(1)
	elif t == "no_death" and not died_in_session:
		_add_progress(1)
	elif t == "no_shield" and not used_shield:
		_add_progress(1)

func claim_reward() -> int:
	var st := get_status()
	if not bool(st["can_claim"]):
		return 0
	var reward := int(st["challenge"]["reward"])
	var d := _ensure_today_state()
	d["claimed"] = true
	var stats := SaveManager.get_stats()
	stats["daily_completed"] = int(stats["daily_completed"]) + 1
	SaveManager.add_coins(reward, false)
	AudioManager.play_sfx("complete", 0.0, 0.75)
	challenge_updated.emit()
	return reward
