extends Node

## Offline Achievement System for GRAVITY FLIP 4.0 (18 Badges in 6 Categories).
## Persists unlock states & ISO unlock dates locally, prevents duplicate rewards,
## awards coins + XP + special reward skins, and triggers toast notifications.

signal achievement_unlocked(info: Dictionary)

const CATEGORIES := ["ALL", "Progression", "Collection", "Survival", "Performance", "Exploration", "Special"]

const DEFINITIONS := [
	{"id": "first_flight", "category": "Progression", "title": "FIRST FLIGHT", "desc": "Complete Level 001", "target": 1, "reward": 25, "xp": 60, "accent": Color("#00BCEB")},
	{"id": "first_ten", "category": "Progression", "title": "FIRST 10 LEVELS", "desc": "Complete World 01 (10 levels)", "target": 10, "reward": 50, "xp": 120, "accent": Color("#22C55E")},
	{"id": "coin_collector", "category": "Collection", "title": "COIN COLLECTOR", "desc": "Collect 100 lifetime coins", "target": 100, "reward": 35, "xp": 80, "accent": Color("#E5B84B")},
	{"id": "coin_master", "category": "Collection", "title": "COIN MASTER", "desc": "Collect 500 lifetime coins", "target": 500, "reward": 100, "xp": 160, "accent": Color("#E5B84B")},
	{"id": "perfect_run", "category": "Performance", "title": "PERFECT RUN", "desc": "Earn 3 stars on any level", "target": 3, "reward": 40, "xp": 90, "accent": Color("#E5B84B")},
	{"id": "survivor", "category": "Survival", "title": "SURVIVOR", "desc": "Finish a level without dying", "target": 1, "reward": 35, "xp": 80, "accent": Color("#22C55E")},
	{"id": "power_player", "category": "Survival", "title": "POWER PLAYER", "desc": "Use all 3 power-up types", "target": 3, "reward": 40, "xp": 90, "accent": Color("#00BCEB")},
	{"id": "speed_runner", "category": "Performance", "title": "SPEED RUNNER", "desc": "Beat any level's target time", "target": 1, "reward": 40, "xp": 90, "accent": Color("#38BDF8")},
	{"id": "halfway_hero", "category": "Progression", "title": "HALFWAY HERO", "desc": "Complete Level 025", "target": 1, "reward": 80, "xp": 150, "accent": Color("#00BCEB")},
	{"id": "grand_adventurer", "category": "Progression", "title": "GRAND ADVENTURER", "desc": "Complete Level 040", "target": 1, "reward": 120, "xp": 200, "accent": Color("#F59E0B")},
	{"id": "centurion", "category": "Special", "title": "100 LEVELS CLEARED", "desc": "Complete 100 levels (+NEON-LEGEND)", "target": 100, "reward": 200, "xp": 320, "reward_skin": "neon_legend", "accent": Color("#22C55E")},
	{"id": "titan_150", "category": "Progression", "title": "150 LEVELS CLEARED", "desc": "Complete 150 levels", "target": 150, "reward": 250, "xp": 380, "accent": Color("#A855F7")},
	{"id": "world_explorer", "category": "Exploration", "title": "WORLD EXPLORER", "desc": "Unlock all 20 worlds (+STELLAR-X)", "target": 20, "reward": 200, "xp": 350, "reward_skin": "stellar_x", "accent": Color("#C084FC")},
	{"id": "twenty_world_master", "category": "Exploration", "title": "20 WORLDS MASTER", "desc": "Earn 1+ star in all 20 worlds", "target": 20, "reward": 250, "xp": 400, "accent": Color("#E5B84B")},
	{"id": "star_collector_600", "category": "Collection", "title": "600-STAR COLLECTOR", "desc": "Collect all 600 Energy Stars", "target": 600, "reward": 500, "xp": 600, "accent": Color("#E5B84B")},
	{"id": "skin_collector_50", "category": "Collection", "title": "50-SKIN COLLECTOR", "desc": "Own all 50 robot skins", "target": 50, "reward": 500, "xp": 600, "accent": Color("#C084FC")},
	{"id": "ultimate_pilot", "category": "Special", "title": "ULTIMATE PILOT", "desc": "Complete all 200 levels", "target": 200, "reward": 400, "xp": 500, "accent": Color("#E5B84B")},
	{"id": "omega_champion", "category": "Special", "title": "OMEGA CHAMPION", "desc": "Conquer Level 200 (+OMEGA-CORE)", "target": 1, "reward": 500, "xp": 750, "reward_skin": "omega_core", "accent": Color("#E5B84B")},
]

func get_all_definitions() -> Array:
	return DEFINITIONS

func get_categories() -> Array:
	return CATEGORIES

func is_unlocked(ach_id: String) -> bool:
	var ach: Dictionary = SaveManager.data.get("achievements", {})
	return bool(ach.get(ach_id, false))

func get_unlock_date(ach_id: String) -> String:
	var ad: Dictionary = SaveManager.data.get("achievement_dates", {})
	return str(ad.get(ach_id, ""))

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
	if not SaveManager.data.has("achievement_dates") or typeof(SaveManager.data["achievement_dates"]) != TYPE_DICTIONARY:
		SaveManager.data["achievement_dates"] = {}
	var dt := Time.get_date_dict_from_system()
	SaveManager.data["achievements"][ach_id] = true
	SaveManager.data["achievement_dates"][ach_id] = "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]
	var reward := int(info["reward"])
	var xp := int(info.get("xp", 50))
	if info.has("reward_skin"):
		SaveManager.grant_reward_skin(str(info["reward_skin"]))
	SaveManager.add_coins(reward, false)
	SaveManager.add_xp(xp, false)
	AudioManager.play_sfx("achievement", 0.0, 0.78)
	achievement_unlocked.emit(info)
	if show_popup and GameManager.has_method("show_toast"):
		GameManager.show_toast("ACHIEVEMENT: %s" % str(info["title"]), "+%d coins  •  +%d XP" % [reward, xp], info["accent"])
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
