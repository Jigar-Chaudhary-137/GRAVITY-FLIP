extends Node

## Central registry for all 5 Worlds and 50 playable levels in GRAVITY FLIP (Next BuildX).
## World 01 (Levels 01–10) preserves every original handcrafted scene & theme verbatim.
## Worlds 02–05 (Levels 11–50) use unique data-driven choreography via WorldExpansionLayouts.

const WORLD_NAMES := {
	1: "NEON CITY",
	2: "COSMIC FRONTIER",
	3: "AQUA DIMENSION",
	4: "INFERNO ZONE",
	5: "FINAL DIMENSION",
}

const EXPANSION_NAMES := {
	# World 02: COSMIC FRONTIER (11–20)
	11: ["ORBITAL DRIFT", "Enter the starfield"],
	12: ["ASTEROID BELT", "Weave past spinning rock"],
	13: ["PLASMA GATE", "Read the cosmic pulses"],
	14: ["NEBULA PASS", "Thread the violet haze"],
	15: ["STAR STATION", "Halfway through orbit"],
	16: ["DEBRIS FIELD", "Split lanes in zero-G"],
	17: ["COMET TRAIL", "Fast arc reversals"],
	18: ["PULSAR BRIDGE", "Timed beam cadence"],
	19: ["VOID GAUNTLET", "Twin rotors ahead"],
	20: ["FRONTIER EXIT", "Break into the deep"],
	# World 03: AQUA DIMENSION (21–30)
	21: ["TIDAL ENTRY", "Dive beneath the surface"],
	22: ["CORAL SPINNER", "Watch the rotating reefs"],
	23: ["BUBBLE TUNNEL", "Hold steady in the duct"],
	24: ["PRESSURE LOCK", "Time the blast doors"],
	25: ["HALFWAY TRENCH", "Milestone in the abyss"],
	26: ["SUNKEN RUINS", "Ancient twin routes"],
	27: ["HYDRO PULSE", "Alternating current gates"],
	28: ["ABYSSAL ARC", "Low-light precision run"],
	29: ["MAELSTROM", "Turbulent combo sector"],
	30: ["TRENCH GATE", "Ascend toward the fire"],
	# World 04: INFERNO ZONE (31–40)
	31: ["MAGMA VENT", "Feel the rising heat"],
	32: ["EMBER RIDGE", "Skim the fiery spikes"],
	33: ["FURNACE GEAR", "Spinning smelter blades"],
	34: ["BLAST CHAMBER", "Heavy sliding blast walls"],
	35: ["LAVA CONDUIT", "Keep cool in the core"],
	36: ["CINDER ARCH", "Split volcanic tunnels"],
	37: ["HEAT WAVE", "Rhythmic piston barriers"],
	38: ["VOLCANIC RIFT", "Precision pulse crossings"],
	39: ["CORE OVERDRIVE", "Relentless molten pace"],
	40: ["INFERNO CROWN", "Gateway to the Rift"],
	# World 05: FINAL DIMENSION (41–50)
	41: ["RIFT BREACH", "Reality bends here"],
	42: ["GLITCH SECTOR", "Trust the glowing rails"],
	43: ["DATA STORM", "Sequential beam matrix"],
	44: ["PHASE SHIFT", "Out-of-phase moving walls"],
	45: ["ECHO CHAMBER", "Twin counter-rotors"],
	46: ["STATIC ABYSS", "High-speed precision"],
	47: ["PRISM CORRIDOR", "Multi-part gate weave"],
	48: ["QUANTUM PULSE", "Expert timing symphony"],
	49: ["EVENT HORIZON", "One step from mastery"],
	50: ["FINAL SINGULARITY", "Ultimate Gravity Flip"],
}

var LEVELS: Array[Dictionary] = []

func _ready() -> void:
	_build_registry()

func _build_registry() -> void:
	LEVELS = [
		{"num": 1, "world": 1, "name": "NEON CITY", "subtitle": "Hold to rise, release to fall", "scene": "res://levels/world_1/level_01.tscn", "difficulty": "EASY", "speed": 215.0, "length": 4900.0, "par_time": 23.8, "bonus_coins": 15},
		{"num": 2, "world": 1, "name": "CYBER CIRCUIT", "subtitle": "Ride the digital pulse", "scene": "res://levels/world_1/level_02.tscn", "difficulty": "EASY", "speed": 220.0, "length": 5300.0, "par_time": 25.0, "bonus_coins": 20},
		{"num": 3, "world": 1, "name": "COSMIC VOID", "subtitle": "Drift across the nebula", "scene": "res://levels/world_1/level_03.tscn", "difficulty": "EASY", "speed": 225.0, "length": 5600.0, "par_time": 25.8, "bonus_coins": 25},
		{"num": 4, "world": 1, "name": "INFERNO CORE", "subtitle": "Mind the magma spikes", "scene": "res://levels/world_1/level_04.tscn", "difficulty": "MEDIUM", "speed": 230.0, "length": 6000.0, "par_time": 27.0, "bonus_coins": 30},
		{"num": 5, "world": 1, "name": "FROZEN REALM", "subtitle": "Thread the crystal ducts", "scene": "res://levels/world_1/level_05.tscn", "difficulty": "MEDIUM", "speed": 232.0, "length": 6200.0, "par_time": 27.8, "bonus_coins": 35},
		{"num": 6, "world": 1, "name": "GOLDEN TEMPLE", "subtitle": "Time the solar beams", "scene": "res://levels/world_1/level_06.tscn", "difficulty": "MEDIUM", "speed": 236.0, "length": 6500.0, "par_time": 28.5, "bonus_coins": 40},
		{"num": 7, "world": 1, "name": "TOXIC LAB", "subtitle": "Read the blast doors", "scene": "res://levels/world_1/level_07.tscn", "difficulty": "HARD", "speed": 240.0, "length": 6800.0, "par_time": 29.2, "bonus_coins": 45},
		{"num": 8, "world": 1, "name": "AQUA DIMENSION", "subtitle": "Dodge the trench turbines", "scene": "res://levels/world_1/level_08.tscn", "difficulty": "HARD", "speed": 244.0, "length": 7100.0, "par_time": 30.0, "bonus_coins": 50},
		{"num": 9, "world": 1, "name": "GLITCH WORLD", "subtitle": "Precision in cyberspace", "scene": "res://levels/world_1/level_09.tscn", "difficulty": "EXPERT", "speed": 250.0, "length": 7500.0, "par_time": 31.0, "bonus_coins": 60},
		{"num": 10, "world": 1, "name": "FINAL SINGULARITY", "subtitle": "Master the flip", "scene": "res://levels/world_1/level_10.tscn", "difficulty": "FINAL", "speed": 256.0, "length": 8200.0, "par_time": 33.2, "bonus_coins": 100},
	]
	for n in range(11, 51):
		var w := WorldThemes.get_world_id(n)
		var sub := (n - 1) % 10
		var pair: Array = EXPANSION_NAMES[n]
		var spd := 232.0 + float(w - 2) * 8.0 + float(sub) * 1.4
		if n == 50:
			spd = 268.0
		var length := 5600.0 + float(w - 2) * 650.0 + float(sub) * 160.0
		if n == 50:
			length = 9400.0
		var est := (length - 150.0) / spd
		var par_t := snappedf(est + 2.4, 0.1)
		var diff := "MEDIUM" if w == 2 else ("HARD" if w == 3 else ("EXPERT" if w == 4 else ("FINAL" if n == 50 else "MASTER")))
		var bonus := 30 + (w - 1) * 15 + sub * 2
		if n in [20, 30, 40]:
			bonus += 45
		elif n == 50:
			bonus = 250
		LEVELS.append({
			"num": n,
			"world": w,
			"name": str(pair[0]),
			"subtitle": str(pair[1]),
			"scene": "res://levels/world_generic.tscn",
			"difficulty": diff,
			"speed": spd,
			"length": length,
			"par_time": par_t,
			"bonus_coins": bonus,
		})

func get_level_count() -> int:
	if LEVELS.is_empty():
		_build_registry()
	return LEVELS.size()

func get_world_count() -> int:
	return 5

func get_level_info(level_num: int) -> Dictionary:
	if LEVELS.is_empty():
		_build_registry()
	var idx := clampi(level_num - 1, 0, LEVELS.size() - 1)
	return LEVELS[idx]

func get_world_name(world_id: int) -> String:
	return str(WORLD_NAMES.get(clampi(world_id, 1, 5), "NEON CITY"))

func has_next_level(level_num: int) -> bool:
	return level_num < get_level_count()
