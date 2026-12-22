extends Node

## Central registry for all 20 Worlds and 200 playable levels in GRAVITY FLIP 3.0 (Next BuildX).
## World 01 (001–010) preserves every original handcrafted scene & theme verbatim.
## Worlds 02–20 (011–200) use rich, non-repetitive choreography via WorldExpansionLayouts.

const WORLD_COUNT := 20
const LEVEL_COUNT := 200

const STAGE_PREFIX := {
	2: ["ORBITAL", "ASTEROID", "PLASMA", "NEBULA", "STAR", "DEBRIS", "COMET", "PULSAR", "VOID", "FRONTIER"],
	3: ["TIDAL", "CORAL", "BUBBLE", "PRESSURE", "TRENCH", "SUNKEN", "HYDRO", "ABYSSAL", "MAELSTROM", "OCEAN"],
	4: ["MAGMA", "EMBER", "FURNACE", "BLAST", "LAVA", "CINDER", "HEAT", "VOLCANIC", "CORE", "INFERNO"],
	5: ["RIFT", "GLITCH", "DATA", "PHASE", "ECHO", "STATIC", "PRISM", "QUANTUM", "EVENT", "FINAL"],
	6: ["SKYLINE", "HIGHWAY", "TOWER", "SERVER", "FIBER", "METRO", "SYNTH", "DRONE", "CIRCUIT", "CENTRAL"],
	7: ["GLACIER", "FROST", "ICICLE", "TUNDRA", "BLIZZARD", "CRYSTAL", "AURORA", "POLAR", "SHATTER", "FROZEN"],
	8: ["ACID", "SLUDGE", "REACTOR", "HAZMAT", "VAPOR", "BARREL", "QUARANTINE", "MUTANT", "BREACH", "TOXIC"],
	9: ["DUSK", "UMBRA", "ECLIPSE", "MIRAGE", "SHADE", "NOCTURNE", "PHANTOM", "TWILIGHT", "OBSIDIAN", "SHADOW"],
	10: ["SUNLIT", "RELIC", "SANCTUM", "PILLAR", "OBELISK", "ALTAR", "VAULT", "CHAMBER", "CROWN", "TEMPLE"],
	11: ["SPARK", "ARC", "VOLT", "THUNDER", "STATIC", "COIL", "CHARGE", "SURGE", "BOLT", "STORM"],
	12: ["GEAR", "PISTON", "FOUNDRY", "COG", "TURBINE", "PRESS", "ENGINE", "CONVEYOR", "CRUSHER", "TITAN"],
	13: ["QUARTZ", "OPAL", "SHARD", "GEODE", "FACET", "REFRACT", "BEAM", "AMETHYST", "SPIRE", "PRISM"],
	14: ["FLARE", "CORONA", "HEAT", "EMBER", "SOLAR", "IGNITION", "INFERNAL", "RADIANT", "BLAZE", "APEX"],
	15: ["INVERT", "TILT", "DRIFT", "SHIFT", "FLUX", "PARADOX", "WARP", "ORBIT", "CHAOS", "ANOMALY"],
	16: ["GRID", "VECTOR", "MATRIX", "NODE", "BINARY", "CIPHER", "VERTEX", "PORTAL", "KERNEL", "NEXUS"],
	17: ["EVENT", "HORIZON", "QUASAR", "DARK", "SINGULAR", "NEBULA", "STARLESS", "GRAVITON", "VOID", "GALAXY"],
	18: ["SCALE", "FANG", "WYRM", "FLAME", "DRAKE", "TALON", "EMBER", "INFERNO", "WYVERN", "DRAGON"],
	19: ["TICK", "CHRONO", "REWIND", "SPLIT", "EPOCH", "HOURGLASS", "PARADOX", "FRACTURE", "EON", "TIMELESS"],
	20: ["ALPHA", "BETA", "GAMMA", "DELTA", "EPSILON", "ZETA", "SIGMA", "NOVA", "ASCENT", "OMEGA"],
}

const STAGE_SUFFIX := [
	"ENTRY", "RUN", "PASS", "GATE", "TUNNEL", "SPIRE", "BRIDGE", "CHAMBER", "GAUNTLET", "CORE"
]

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
	for n in range(11, LEVEL_COUNT + 1):
		var w := WorldThemes.get_world_id(n)
		var sub := (n - 1) % 10
		var wm := WorldThemes.get_world_meta(w)
		var pref_arr: Array = STAGE_PREFIX.get(w, ["SECTOR"])
		var title := "%s %s" % [str(pref_arr[sub]), str(STAGE_SUFFIX[(sub + w) % STAGE_SUFFIX.size()])]
		var subtitle := str(wm["tagline"])
		if n == 200:
			title = "OMEGA SINGULARITY"
			subtitle = "The Last Flip"
		elif sub == 9:
			title = "%s FINALE" % str(pref_arr[9])
			subtitle = "Clear to unlock World %02d" % mini(20, w + 1)

		# Balanced, fun difficulty curve (choreography drives difficulty, not brutal speed!)
		var spd := 228.0 + float(w - 2) * 2.2 + float(sub) * 0.8
		if n == 200:
			spd = 276.0
		var length := 5600.0 + float((w - 2) % 4) * 450.0 + float(sub) * 180.0 + float(w) * 75.0
		if n == 200:
			length = 10400.0
		var est := (length - 150.0) / spd
		var par_t := snappedf(est + 2.6, 0.1)

		var diff := "EASY"
		if n <= 20: diff = "EASY"
		elif n <= 50: diff = "MEDIUM"
		elif n <= 90: diff = "MEDIUM"
		elif n <= 130: diff = "HARD"
		elif n <= 160: diff = "HARD"
		elif n <= 190: diff = "EXPERT"
		elif n < 200: diff = "MASTER"
		else: diff = "OMEGA"

		var bonus := 22 + w * 4 + sub * 2
		if sub == 9 and n < 200:
			bonus += 50
		elif n == 200:
			bonus = 500

		LEVELS.append({
			"num": n,
			"world": w,
			"name": title,
			"subtitle": subtitle,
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
	return WORLD_COUNT

func get_level_info(level_num: int) -> Dictionary:
	if LEVELS.is_empty():
		_build_registry()
	var idx := clampi(level_num - 1, 0, LEVELS.size() - 1)
	return LEVELS[idx]

func get_world_name(world_id: int) -> String:
	return str(WorldThemes.get_world_meta(world_id)["name"])

func has_next_level(level_num: int) -> bool:
	return level_num < get_level_count()
