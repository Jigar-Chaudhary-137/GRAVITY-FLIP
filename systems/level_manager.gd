extends Node

## Central registry for all worlds and handcrafted levels in GRAVITY FLIP.
## Supports adding future worlds cleanly.

const WORLD_NAMES := {
	1: "NEON CITY",
}

const LEVELS := [
	{
		"num": 1,
		"world": 1,
		"name": "NEON CITY",
		"subtitle": "Hold to rise, release to fall",
		"scene": "res://levels/world_1/level_01.tscn",
		"difficulty": "EASY",
		"speed": 215.0,
		"length": 4900.0,
		"par_time": 23.8,
		"bonus_coins": 15,
	},
	{
		"num": 2,
		"world": 2,
		"name": "CYBER CIRCUIT",
		"subtitle": "Ride the digital pulse",
		"scene": "res://levels/world_1/level_02.tscn",
		"difficulty": "EASY",
		"speed": 220.0,
		"length": 5300.0,
		"par_time": 25.0,
		"bonus_coins": 20,
	},
	{
		"num": 3,
		"world": 3,
		"name": "COSMIC VOID",
		"subtitle": "Drift across the nebula",
		"scene": "res://levels/world_1/level_03.tscn",
		"difficulty": "EASY",
		"speed": 225.0,
		"length": 5600.0,
		"par_time": 25.8,
		"bonus_coins": 25,
	},
	{
		"num": 4,
		"world": 4,
		"name": "INFERNO CORE",
		"subtitle": "Mind the magma spikes",
		"scene": "res://levels/world_1/level_04.tscn",
		"difficulty": "MEDIUM",
		"speed": 230.0,
		"length": 6000.0,
		"par_time": 27.0,
		"bonus_coins": 30,
	},
	{
		"num": 5,
		"world": 5,
		"name": "FROZEN REALM",
		"subtitle": "Thread the crystal ducts",
		"scene": "res://levels/world_1/level_05.tscn",
		"difficulty": "MEDIUM",
		"speed": 232.0,
		"length": 6200.0,
		"par_time": 27.8,
		"bonus_coins": 35,
	},
	{
		"num": 6,
		"world": 6,
		"name": "GOLDEN TEMPLE",
		"subtitle": "Time the solar beams",
		"scene": "res://levels/world_1/level_06.tscn",
		"difficulty": "MEDIUM",
		"speed": 236.0,
		"length": 6500.0,
		"par_time": 28.5,
		"bonus_coins": 40,
	},
	{
		"num": 7,
		"world": 7,
		"name": "TOXIC LAB",
		"subtitle": "Read the blast doors",
		"scene": "res://levels/world_1/level_07.tscn",
		"difficulty": "HARD",
		"speed": 240.0,
		"length": 6800.0,
		"par_time": 29.2,
		"bonus_coins": 45,
	},
	{
		"num": 8,
		"world": 8,
		"name": "AQUA DIMENSION",
		"subtitle": "Dodge the trench turbines",
		"scene": "res://levels/world_1/level_08.tscn",
		"difficulty": "HARD",
		"speed": 244.0,
		"length": 7100.0,
		"par_time": 30.0,
		"bonus_coins": 50,
	},
	{
		"num": 9,
		"world": 9,
		"name": "GLITCH WORLD",
		"subtitle": "Precision in cyberspace",
		"scene": "res://levels/world_1/level_09.tscn",
		"difficulty": "EXPERT",
		"speed": 250.0,
		"length": 7500.0,
		"par_time": 31.0,
		"bonus_coins": 60,
	},
	{
		"num": 10,
		"world": 10,
		"name": "FINAL SINGULARITY",
		"subtitle": "Master the flip",
		"scene": "res://levels/world_1/level_10.tscn",
		"difficulty": "FINAL",
		"speed": 256.0,
		"length": 8200.0,
		"par_time": 33.2,
		"bonus_coins": 100,
	},
]

func get_level_count() -> int:
	return LEVELS.size()

func get_level_info(level_num: int) -> Dictionary:
	var idx := clampi(level_num - 1, 0, LEVELS.size() - 1)
	return LEVELS[idx]

func get_world_name(world_id: int) -> String:
	return str(WorldThemes.get_theme(world_id).get("title", "NEON CITY"))

func has_next_level(level_num: int) -> bool:
	return level_num < LEVELS.size()
