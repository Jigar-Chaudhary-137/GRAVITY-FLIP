extends Node

## Offline Achievement System for GRAVITY FLIP 3.0 (18 Badges across 20 Worlds / 200 Levels).
## Persists unlock states locally, prevents duplicate rewards, grants special reward skins,
## and triggers polished toast notifications.

signal achievement_unlocked(info: Dictionary)

const DEFINITIONS := [
	{"id": "first_flight", "title": "FIRST FLIGHT", "desc": "Complete Level 001", "target": 1, "reward": 25, "accent": Color("#00e5ff")},
	{"id": "first_ten", "title": "FIRST 10 LEVELS", "desc": "Complete World 01 (10 levels)", "target": 10, "reward": 50, "accent": Color("#00ff88")},
	{"id": "coin_collector", "title": "COIN COLLECTOR", "desc": "Collect 100 lifetime coins", "target": 100, "reward": 35, "accent": Color("#ffd166")},
	{"id": "coin_master", "title": "COIN MASTER", "desc": "Collect 500 lifetime coins", "target": 500, "reward": 100, "accent": Color("#ff9f1c")},
	{"id": "perfect_run", "title": "PERFECT RUN", "desc": "Earn 3 stars on any level", "target": 3, "reward": 40, "accent": Color("#ffe58a")},
	{"id": "survivor", "title": "SURVIVOR", "desc": "Finish a level without dying", "target": 1, "reward": 35, "accent": Color("#2dd4bf")},
	{"id": "power_player", "title": "POWER PLAYER", "desc": "Use all 3 power-up types", "target": 3, "reward": 40, "accent": Color("#f472b6")},
	{"id": "speed_runner", "title": "SPEED RUNNER", "desc": "Beat any level's target time", "target": 1, "reward": 40, "accent": Color("#38bdf8")},
	{"id": "halfway_hero", "title": "HALFWAY HERO", "desc": "Complete Level 025", "target": 1, "reward": 80, "accent": Color("#00f5d4")},
	{"id": "grand_adventurer", "title": "GRAND ADVENTURER", "desc": "Complete Level 040", "target": 1, "reward": 120, "accent": Color("#ff7b00")},
	{"id": "centurion", "title": "100 LEVELS CLEARED", "desc": "Complete 100 levels (+NEON-LEGEND skin)", "target": 100, "reward": 200, "reward_skin": "neon_legend", "accent": Color("#00ff88")},
	{"id": "titan_150", "title": "150 LEVELS CLEARED", "desc": "Complete 150 levels", "target": 150, "reward": 250, "accent": Color("#a855f7")},
	{"id": "world_explorer", "title": "WORLD EXPLORER", "desc": "Unlock all 20 worlds (+STELLAR-X skin)", "target": 20, "reward": 200, "reward_skin": "stellar_x", "accent": Color("#c084fc")},
	{"id": "twenty_world_master", "title": "20 WORLDS MASTER", "desc": "Earn 1+ star in all 20 worlds", "target": 20, "reward": 250, "accent": Color("#fbbf24")},
	{"id": "star_collector_600", "title": "600-STAR COLLECTOR", "desc": "Collect all 600 Energy Stars", "target": 600, "reward": 500, "accent": Color("#fde047")},
	{"id": "skin_collector_50", "title": "50-SKIN COLLECTOR", "desc": "Own all 50 robot skins", "target": 50, "reward": 500, "accent": Color("#f472b6")},
	{"id": "ultimate_pilot", "title": "ULTIMATE PILOT", "desc": "Complete all 200 levels", "target": 200, "reward": 400, "accent": Color("#fff3c4")},
	{"id": "omega_champion", "title": "OMEGA CHAMPION", "desc": "Conquer Level 200 (+OMEGA-CORE skin)", "target": 1, "reward": 500, "reward_skin": "omega_core", "accent": Color("#ff2bd6")},
]

func get_all_definitions() -> Array:
	return DEFINITIONS

func is_unlocked(ach_id: String) -> bool:
	var ach: Dictionary = SaveManager.data.get("achievements", {})
	return bool(ach.get(ach_id, false))

func get_unlocked_count() -> int:
	var c := 0
	for def in DEFINITIONS:
		if is_unlocked(str(def["id"])):
			c += 1
	return c

func get_progress(ach_id: String) -> int:
	var st := SaveManager.get_stats()
	match ach_id:
		"first_flight":
			return 1 if SaveManager.is_level_completed(1) else 0
		"first_ten", "centurion", "titan_150", "ultimate_pilot":
			return SaveManager.get_completed_level_count()
		"coin_collector", "coin_master":
			return int(st["total_coins_collected"])
		"perfect_run":
			var best := 0
			for i in range(1, SaveManager.TOTAL_LEVELS + 1):
				best = maxi(best, SaveManager.get_level_stars(i))
			return best
		"halfway_hero":
			return 1 if SaveManager.is_level_completed(25) else 0
		"grand_adventurer":
			return 1 if SaveManager.is_level_completed(40) else 0
		"omega_champion":
			return 1 if SaveManager.is_level_completed(200) else 0
		"world_explorer":
			var uw := 0
			for w in range(1, 21):
				if SaveManager.is_world_unlocked(w):
					uw += 1
			return uw
		"twenty_world_master":
			var sw := 0
			for w in range(1, 21):
				if SaveManager.get_world_stars(w) >= 1:
					sw += 1
			return sw
		"star_collector_600":
			return SaveManager.get_total_stars()
		"skin_collector_50":
			return SaveManager.get_owned_skin_count()
		"survivor":
			return 1 if is_unlocked("survivor") else 0
		"power_player":
			var types := 0
			if int(st["powerups_shield"]) > 0: types += 1
			if int(st["powerups_magnet"]) > 0: types += 1
			if int(st["powerups_time_warp"]) > 0: types += 1
			return types
		"speed_runner":
			for i in range(1, SaveManager.TOTAL_LEVELS + 1):
				var bt := SaveManager.get_level_best_time(i)
				if bt > 0.0 and bt <= float(LevelManager.get_level_info(i)["par_time"]):
					return 1
			return 0
		_:
			return 0

func unlock(ach_id: String, show_popup: bool = true) -> bool:
	if is_unlocked(ach_id):
		return false
	var info := _find_def(ach_id)
	if info.is_empty():
		return false
	if not SaveManager.data.has("achievements") or typeof(SaveManager.data["achievements"]) != TYPE_DICTIONARY:
		SaveManager.data["achievements"] = {}
	SaveManager.data["achievements"][ach_id] = true
	var reward := int(info["reward"])
	if info.has("reward_skin"):
		SaveManager.grant_reward_skin(str(info["reward_skin"]))
	SaveManager.add_coins(reward, false)
	AudioManager.play_sfx("achievement", 0.0, 0.78)
	achievement_unlocked.emit(info)
	if show_popup and GameManager.has_method("show_toast"):
		GameManager.show_toast("ACHIEVEMENT: %s" % str(info["title"]), "+%d coins" % reward, info["accent"])
	return true

func evaluate_all(show_popup: bool = true) -> Array[String]:
	var newly_unlocked: Array[String] = []
	for def in DEFINITIONS:
		var aid := str(def["id"])
		if is_unlocked(aid):
			continue
		if get_progress(aid) >= int(def["target"]):
			if unlock(aid, show_popup):
				newly_unlocked.append(aid)
	return newly_unlocked

func on_level_completed(level_num: int, stars_earned: int, beat_par: bool, died_in_session: bool) -> void:
	if level_num == 1:
		unlock("first_flight")
	if level_num == 25:
		unlock("halfway_hero")
	if level_num == 40:
		unlock("grand_adventurer")
	if level_num == 200:
		unlock("omega_champion")
	if stars_earned >= 3:
		unlock("perfect_run")
	if beat_par:
		unlock("speed_runner")
	if not died_in_session:
		unlock("survivor")
	evaluate_all()

func on_coins_or_powerup_changed() -> void:
	evaluate_all()

func _find_def(ach_id: String) -> Dictionary:
	for def in DEFINITIONS:
		if str(def["id"]) == ach_id:
			return def
	return {}
