extends Node

## Offline-first 365-Day Daily Adventure Manager for GRAVITY FLIP (NextBuildX).
## Independent of the 200-level campaign.
##
## Date & Rotation Policy:
## - Deterministic calendar mapping (same date -> same DAY 001..365 for every player).
## - Uses local calendar date offline; exposes set_time_provider_override() and
##   sync hook points so trusted server time / cloud validation can plug in later.
## - Single-reward protection per date key (completion + 3-star + bonus + perfect).
## - Tracks `max_seen_date` to resist simple backwards-clock rollback abuse.
## - Never resets campaign progress, never punishes missed days harshly.

signal adventure_updated

const REWARD_COMPLETION := 100
const REWARD_THREE_STARS := 75
const REWARD_BONUS := 50
const REWARD_PERFECT := 25

const STREAK_MILESTONES := [
	{"days": 3, "title": "3-Day Spark", "coins": 50},
	{"days": 7, "title": "7-Day Flyer", "coins": 150},
	{"days": 14, "title": "2-Week Ace", "coins": 250},
	{"days": 30, "title": "30-Day Legend", "coins": 500},
	{"days": 60, "title": "60-Day Hero", "coins": 750},
	{"days": 100, "title": "100-Day Titan", "coins": 1200},
	{"days": 180, "title": "Half-Year Star", "coins": 2000},
	{"days": 365, "title": "365-Day Master", "coins": 5000},
]

# Future cloud sync / trusted server time seam:
var _override_date_dict: Dictionary = {}

func set_date_override_for_testing(date_dict: Dictionary = {}) -> void:
	_override_date_dict = date_dict.duplicate(true)

func get_current_date_dict() -> Dictionary:
	if not _override_date_dict.is_empty():
		return _override_date_dict.duplicate(true)
	return Time.get_date_dict_from_system()

func get_date_key(date_dict: Dictionary = {}) -> String:
	var dt := date_dict if not date_dict.is_empty() else get_current_date_dict()
	return "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]

func get_day_of_year(date_dict: Dictionary = {}) -> int:
	var dt := date_dict if not date_dict.is_empty() else get_current_date_dict()
	var y := int(dt["year"])
	var m := int(dt["month"])
	var d := int(dt["day"])
	var leap := (y % 4 == 0 and (y % 100 != 0 or y % 400 == 0))
	var dim := [31, 29 if leap else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var doy := d
	for i in range(maxi(0, m - 1)):
		doy += int(dim[i])
	# Map leap-day Dec 31 cleanly into 1..365
	return clampi(((doy - 1) % 365) + 1, 1, 365)

func get_today_day_number() -> int:
	return get_day_of_year()

func get_today_meta() -> Dictionary:
	return DailyAdventureLayouts.get_level_meta(get_today_day_number())

func get_seconds_until_next_daily() -> int:
	if not _override_date_dict.is_empty():
		return 3600
	var now := Time.get_time_dict_from_system()
	var elapsed := int(now["hour"]) * 3600 + int(now["minute"]) * 60 + int(now["second"])
	return maxi(0, 86400 - elapsed)

func get_time_until_next_text() -> String:
	var rem := get_seconds_until_next_daily()
	var hh := int(rem / 3600)
	var mm := int((rem % 3600) / 60)
	return "%02dh %02dm" % [hh, mm]

func _days_between(date_a: String, date_b: String) -> int:
	if date_a.length() != 10 or date_b.length() != 10:
		return 999
	var ua := Time.get_unix_time_from_datetime_string(date_a + "T00:00:00")
	var ub := Time.get_unix_time_from_datetime_string(date_b + "T00:00:00")
	return int(round((ub - ua) / 86400.0))

func get_record_for_date(date_key: String) -> Dictionary:
	var da := SaveManager.get_daily_adventures_data()
	var hist: Dictionary = da.get("history", {})
	if hist.has(date_key):
		return hist[date_key]
	return {}

func get_today_status() -> Dictionary:
	var today_key := get_date_key()
	var day_num := get_today_day_number()
	var meta := DailyAdventureLayouts.get_level_meta(day_num)
	var da := SaveManager.get_daily_adventures_data()
	var max_seen := str(da.get("max_seen_date", ""))
	var is_rollback := (not max_seen.is_empty() and today_key < max_seen)
	var rec := get_record_for_date(today_key)
	var claimed_map: Dictionary = da.get("claimed_rewards", {})
	var claimed: Dictionary = claimed_map.get(today_key, {})
	var completed := not rec.is_empty() and bool(rec.get("completed", false))
	return {
		"date_key": today_key,
		"day": day_num,
		"meta": meta,
		"completed": completed,
		"stars": int(rec.get("stars", 0)),
		"best_time": float(rec.get("best_time", 0.0)),
		"best_score": int(rec.get("best_score", 0)),
		"best_coins": int(rec.get("best_coins", 0)),
		"bonus_done": bool(rec.get("bonus_done", false)),
		"perfect": bool(rec.get("perfect", false)),
		"reward_claimed_completion": bool(claimed.get("completion", false)) or is_rollback,
		"reward_claimed_stars": bool(claimed.get("three_stars", false)) or is_rollback,
		"reward_claimed_bonus": bool(claimed.get("bonus", false)) or is_rollback,
		"reward_claimed_perfect": bool(claimed.get("perfect", false)) or is_rollback,
		"is_clock_rollback": is_rollback,
		"current_streak": int(da.get("current_streak", 0)),
		"longest_streak": int(da.get("longest_streak", 0)),
		"total_completed": int(da.get("total_completed", 0)),
		"perfect_count": int(da.get("perfect_count", 0)),
		"next_in_text": get_time_until_next_text(),
	}

func get_recent_history(limit: int = 12) -> Array[Dictionary]:
	var da := SaveManager.get_daily_adventures_data()
	var hist: Dictionary = da.get("history", {})
	var keys := hist.keys()
	keys.sort()
	keys.reverse()
	var out: Array[Dictionary] = []
	for i in range(mini(limit, keys.size())):
		var k := str(keys[i])
		var rec: Dictionary = hist[k].duplicate(true)
		rec["date_key"] = k
		out.append(rec)
	return out

func record_daily_completion(
	day_num: int,
	completion_time: float,
	stars_collected: int,
	coins_collected: int,
	died_in_session: bool,
	date_key_override: String = ""
) -> Dictionary:
	var today_key := date_key_override if not date_key_override.is_empty() else get_date_key()
	var d := clampi(day_num, 1, 365)
	var meta := DailyAdventureLayouts.get_level_meta(d)
	var da := SaveManager.get_daily_adventures_data()

	var max_seen := str(da.get("max_seen_date", ""))
	var is_rollback := (not max_seen.is_empty() and today_key < max_seen)
	if today_key > max_seen:
		da["max_seen_date"] = today_key

	if not da.has("history") or typeof(da["history"]) != TYPE_DICTIONARY:
		da["history"] = {}
	if not da.has("claimed_rewards") or typeof(da["claimed_rewards"]) != TYPE_DICTIONARY:
		da["claimed_rewards"] = {}
	if not da.has("milestones") or typeof(da["milestones"]) != TYPE_DICTIONARY:
		da["milestones"] = {}

	var hist: Dictionary = da["history"]
	var claimed_map: Dictionary = da["claimed_rewards"]
	if not claimed_map.has(today_key):
		claimed_map[today_key] = {"completion": false, "three_stars": false, "bonus": false, "perfect": false}
	var claimed: Dictionary = claimed_map[today_key]

	var first_time_today := not hist.has(today_key)
	var bonus_target := int(meta["bonus_coin_target"])
	var bonus_done := coins_collected >= bonus_target
	var safe_stars := clampi(stars_collected, 0, 3)
	var is_perfect := (safe_stars >= 3 and bonus_done and not died_in_session)
	var safe_time := maxf(0.01, completion_time)
	var score := 1000 + safe_stars * 500 + coins_collected * 25 + (300 if not died_in_session else 0) + maxi(0, int((float(meta["par_time"]) - safe_time) * 40.0))

	# Single-grant rewards (blocked on clock rollback or already-claimed reward flags)
	var reward_coins := 0
	var breakdown := {"completion": 0, "three_stars": 0, "bonus": 0, "perfect": 0, "milestone": 0}
	if not is_rollback:
		if not bool(claimed.get("completion", false)):
			claimed["completion"] = true
			reward_coins += REWARD_COMPLETION
			breakdown["completion"] = REWARD_COMPLETION
		if safe_stars >= 3 and not bool(claimed.get("three_stars", false)):
			claimed["three_stars"] = true
			reward_coins += REWARD_THREE_STARS
			breakdown["three_stars"] = REWARD_THREE_STARS
		if bonus_done and not bool(claimed.get("bonus", false)):
			claimed["bonus"] = true
			reward_coins += REWARD_BONUS
			breakdown["bonus"] = REWARD_BONUS
		if is_perfect and not bool(claimed.get("perfect", false)):
			claimed["perfect"] = true
			reward_coins += REWARD_PERFECT
			breakdown["perfect"] = REWARD_PERFECT

	# Update persistent record keeping best stats
	var prev: Dictionary = hist.get(today_key, {})
	var best_time := safe_time if float(prev.get("best_time", 0.0)) <= 0.0 else minf(float(prev.get("best_time", safe_time)), safe_time)
	var best_score := maxi(int(prev.get("best_score", 0)), score)
	var best_stars := maxi(int(prev.get("stars", 0)), safe_stars)
	var best_coins := maxi(int(prev.get("best_coins", 0)), coins_collected)
	var was_perfect := bool(prev.get("perfect", false))

	hist[today_key] = {
		"day": d,
		"name": str(meta["name"]),
		"env_id": str(meta["env_id"]),
		"difficulty": str(meta["difficulty"]),
		"completed": true,
		"stars": best_stars,
		"best_time": best_time,
		"best_score": best_score,
		"best_coins": best_coins,
		"bonus_done": bool(prev.get("bonus_done", false)) or bonus_done,
		"perfect": was_perfect or is_perfect,
	}

	if first_time_today and not is_rollback:
		da["total_completed"] = int(da.get("total_completed", 0)) + 1
		var last_d := str(da.get("last_completed_date", ""))
		var diff_days := _days_between(last_d, today_key)
		if last_d.is_empty() or diff_days == 1:
			da["current_streak"] = int(da.get("current_streak", 0)) + 1
		elif diff_days > 1:
			# Gentle non-punishing reset: longest streak & all past records remain intact!
			da["current_streak"] = 1
		da["last_completed_date"] = today_key
		da["longest_streak"] = maxi(int(da.get("longest_streak", 0)), int(da.get("current_streak", 0)))

	if is_perfect and not was_perfect:
		da["perfect_count"] = int(da.get("perfect_count", 0)) + 1

	# Milestone streak badges (single grant)
	var unlocked_milestone := ""
	var ms_map: Dictionary = da["milestones"]
	var streak_now := int(da.get("current_streak", 0))
	if not is_rollback:
		for ms in STREAK_MILESTONES:
			var req_d := int(ms["days"])
			var mk := str(req_d)
			if streak_now >= req_d and not bool(ms_map.get(mk, false)):
				ms_map[mk] = true
				reward_coins += int(ms["coins"])
				breakdown["milestone"] += int(ms["coins"])
				unlocked_milestone = str(ms["title"])

	# Grant coins & XP once
	var total_banked := coins_collected + reward_coins
	if total_banked > 0:
		SaveManager.add_coins(total_banked, true)
	var xp_earned := 160 if first_time_today else 30
	SaveManager.add_xp(xp_earned, true)
	SaveManager.save_data()

	if AchievementManager != null:
		AchievementManager.evaluate_all()
	adventure_updated.emit()

	return {
		"day": d,
		"date_key": today_key,
		"first_clear": first_time_today,
		"score": score,
		"best_score": best_score,
		"best_time": best_time,
		"stars": safe_stars,
		"bonus_done": bonus_done,
		"perfect": is_perfect,
		"reward_coins": reward_coins,
		"run_coins": coins_collected,
		"total_coins": total_banked,
		"breakdown": breakdown,
		"xp_earned": xp_earned,
		"streak": streak_now,
		"longest_streak": int(da.get("longest_streak", 0)),
		"milestone": unlocked_milestone,
		"clock_rollback": is_rollback,
	}

func get_daily_index_all() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d in range(1, 366):
		out.append(DailyAdventureLayouts.get_level_meta(d))
	return out
