class_name WorldThemes
extends RefCounted

## Data-driven visual theme definitions for all 10 worlds of GRAVITY FLIP (Next BuildX).
## Keeps every level visually unmistakable while maintaining strong hazard/player contrast
## and lightweight GL Compatibility rendering.

const THEMES := {
	1: {
		"id": 1,
		"code": "neon_city",
		"title": "NEON CITY",
		"tagline": "Electric Skyline",
		"sky_top": Color("#050817"),
		"sky_mid": Color("#0d1538"),
		"sky_bot": Color("#1e0e3d"),
		"horizon_glow": Color("#4c1d95"),
		"primary": Color("#00e5ff"),
		"secondary": Color("#8b5cf6"),
		"rail_bg": Color("#070c22"),
		"rail_trim": Color("#111b40"),
		"block_dark": Color("#0d1536"),
		"block_mid": Color("#131e4a"),
		"block_inner": Color("#0b122e"),
		"hazard": Color("#ff2e63"),
		"hazard_core": Color("#ff99b8"),
		"hazard_base": Color("#260c20"),
		"portal_a": Color("#00f0ff"),
		"portal_b": Color("#c084fc"),
		"portal_c": Color("#38bdf8"),
		"particle_col": Color("#00e5ff"),
		"particle_alt": Color("#b366ff"),
		"card_bg": Color("#0a1432"),
		"transition": Color("#071028"),
	},
	2: {
		"id": 2,
		"code": "cyber_circuit",
		"title": "CYBER CIRCUIT",
		"tagline": "Digital Core Matrix",
		"sky_top": Color("#020d08"),
		"sky_mid": Color("#062016"),
		"sky_bot": Color("#041610"),
		"horizon_glow": Color("#0f5132"),
		"primary": Color("#00ff88"),
		"secondary": Color("#14b8a6"),
		"rail_bg": Color("#04120c"),
		"rail_trim": Color("#0c2b1e"),
		"block_dark": Color("#062015"),
		"block_mid": Color("#0a2e1f"),
		"block_inner": Color("#04150e"),
		"hazard": Color("#ff4d4d"),
		"hazard_core": Color("#ffb3b3"),
		"hazard_base": Color("#2b0d0d"),
		"portal_a": Color("#00ff88"),
		"portal_b": Color("#2dd4bf"),
		"portal_c": Color("#d9f99d"),
		"particle_col": Color("#00ff88"),
		"particle_alt": Color("#14b8a6"),
		"card_bg": Color("#062116"),
		"transition": Color("#041910"),
	},
	3: {
		"id": 3,
		"code": "cosmic_void",
		"title": "COSMIC VOID",
		"tagline": "Beyond The Nebula",
		"sky_top": Color("#060214"),
		"sky_mid": Color("#160836"),
		"sky_bot": Color("#2d0b47"),
		"horizon_glow": Color("#7e22ce"),
		"primary": Color("#c084fc"),
		"secondary": Color("#f472b6"),
		"rail_bg": Color("#0b041c"),
		"rail_trim": Color("#201040"),
		"block_dark": Color("#180a33"),
		"block_mid": Color("#24104d"),
		"block_inner": Color("#110724"),
		"hazard": Color("#ff3b7a"),
		"hazard_core": Color("#ffc2d9"),
		"hazard_base": Color("#300a22"),
		"portal_a": Color("#f472b6"),
		"portal_b": Color("#c084fc"),
		"portal_c": Color("#60a5fa"),
		"particle_col": Color("#e879f9"),
		"particle_alt": Color("#93c5fd"),
		"card_bg": Color("#1a0a38"),
		"transition": Color("#16062e"),
	},
	4: {
		"id": 4,
		"code": "inferno_core",
		"title": "INFERNO CORE",
		"tagline": "Magma Overdrive",
		"sky_top": Color("#160405"),
		"sky_mid": Color("#360d08"),
		"sky_bot": Color("#591c07"),
		"horizon_glow": Color("#c2410c"),
		"primary": Color("#ff7b00"),
		"secondary": Color("#ffb703"),
		"rail_bg": Color("#1a0605"),
		"rail_trim": Color("#3b120b"),
		"block_dark": Color("#240b09"),
		"block_mid": Color("#38120c"),
		"block_inner": Color("#1a0706"),
		"hazard": Color("#ff2233"),
		"hazard_core": Color("#ffe066"),
		"hazard_base": Color("#380608"),
		"portal_a": Color("#ff7b00"),
		"portal_b": Color("#ffd166"),
		"portal_c": Color("#ff2e63"),
		"particle_col": Color("#ff9100"),
		"particle_alt": Color("#ffe066"),
		"card_bg": Color("#2e0e09"),
		"transition": Color("#290905"),
	},
	5: {
		"id": 5,
		"code": "frozen_realm",
		"title": "FROZEN REALM",
		"tagline": "Glacial Aurora",
		"sky_top": Color("#041120"),
		"sky_mid": Color("#0c2b4a"),
		"sky_bot": Color("#17496e"),
		"horizon_glow": Color("#0284c7"),
		"primary": Color("#7ce8ff"),
		"secondary": Color("#e0f7ff"),
		"rail_bg": Color("#051729"),
		"rail_trim": Color("#133759"),
		"block_dark": Color("#0b2742"),
		"block_mid": Color("#143f66"),
		"block_inner": Color("#081d33"),
		"hazard": Color("#ff3d6e"),
		"hazard_core": Color("#ffd6e0"),
		"hazard_base": Color("#291029"),
		"portal_a": Color("#7ce8ff"),
		"portal_b": Color("#e0f7ff"),
		"portal_c": Color("#38bdf8"),
		"particle_col": Color("#e8faff"),
		"particle_alt": Color("#7ce8ff"),
		"card_bg": Color("#0c2c4a"),
		"transition": Color("#08243d"),
	},
	6: {
		"id": 6,
		"code": "golden_temple",
		"title": "GOLDEN TEMPLE",
		"tagline": "Sanctum Of Light",
		"sky_top": Color("#140d04"),
		"sky_mid": Color("#2d1e0a"),
		"sky_bot": Color("#472c0b"),
		"horizon_glow": Color("#b45309"),
		"primary": Color("#ffd166"),
		"secondary": Color("#f59e0b"),
		"rail_bg": Color("#170f05"),
		"rail_trim": Color("#38240c"),
		"block_dark": Color("#241809"),
		"block_mid": Color("#36250f"),
		"block_inner": Color("#1a1106"),
		"hazard": Color("#ff3b4e"),
		"hazard_core": Color("#ffcfcc"),
		"hazard_base": Color("#330c10"),
		"portal_a": Color("#ffd166"),
		"portal_b": Color("#fbbf24"),
		"portal_c": Color("#fff7d1"),
		"particle_col": Color("#ffe58a"),
		"particle_alt": Color("#f59e0b"),
		"card_bg": Color("#291c09"),
		"transition": Color("#241707"),
	},
	7: {
		"id": 7,
		"code": "toxic_lab",
		"title": "TOXIC LAB",
		"tagline": "Containment Breach",
		"sky_top": Color("#071007"),
		"sky_mid": Color("#122610"),
		"sky_bot": Color("#1e3810"),
		"horizon_glow": Color("#4d7c0f"),
		"primary": Color("#a3ff12"),
		"secondary": Color("#22c55e"),
		"rail_bg": Color("#091408"),
		"rail_trim": Color("#1b3314"),
		"block_dark": Color("#122110"),
		"block_mid": Color("#1c3318"),
		"block_inner": Color("#0c170a"),
		"hazard": Color("#ff4d00"),
		"hazard_core": Color("#ffd2a6"),
		"hazard_base": Color("#331205"),
		"portal_a": Color("#a3ff12"),
		"portal_b": Color("#22c55e"),
		"portal_c": Color("#fef08a"),
		"particle_col": Color("#a3ff12"),
		"particle_alt": Color("#4ade80"),
		"card_bg": Color("#142610"),
		"transition": Color("#10210c"),
	},
	8: {
		"id": 8,
		"code": "aqua_dimension",
		"title": "AQUA DIMENSION",
		"tagline": "Deep Trench Current",
		"sky_top": Color("#021622"),
		"sky_mid": Color("#063347"),
		"sky_bot": Color("#064f5e"),
		"horizon_glow": Color("#0e7490"),
		"primary": Color("#00f5d4"),
		"secondary": Color("#38bdf8"),
		"rail_bg": Color("#031924"),
		"rail_trim": Color("#0a3b4c"),
		"block_dark": Color("#062a3a"),
		"block_mid": Color("#0c3d52"),
		"block_inner": Color("#041e2b"),
		"hazard": Color("#ff477e"),
		"hazard_core": Color("#ffc2d4"),
		"hazard_base": Color("#2e0c1e"),
		"portal_a": Color("#00f5d4"),
		"portal_b": Color("#38bdf8"),
		"portal_c": Color("#e0ffff"),
		"particle_col": Color("#99f6e4"),
		"particle_alt": Color("#38bdf8"),
		"card_bg": Color("#062f42"),
		"transition": Color("#042636"),
	},
	9: {
		"id": 9,
		"code": "glitch_world",
		"title": "GLITCH WORLD",
		"tagline": "Signal Overdrive",
		"sky_top": Color("#0c031c"),
		"sky_mid": Color("#1f073b"),
		"sky_bot": Color("#071f3b"),
		"horizon_glow": Color("#a21caf"),
		"primary": Color("#ff2bd6"),
		"secondary": Color("#00d9ff"),
		"rail_bg": Color("#0d041d"),
		"rail_trim": Color("#290e4a"),
		"block_dark": Color("#180830"),
		"block_mid": Color("#270e4d"),
		"block_inner": Color("#100522"),
		"hazard": Color("#ffea00"),
		"hazard_core": Color("#ffffff"),
		"hazard_base": Color("#332b00"),
		"portal_a": Color("#ff2bd6"),
		"portal_b": Color("#00d9ff"),
		"portal_c": Color("#ffea00"),
		"particle_col": Color("#ff2bd6"),
		"particle_alt": Color("#00d9ff"),
		"card_bg": Color("#1e0838"),
		"transition": Color("#190530"),
	},
	10: {
		"id": 10,
		"code": "final_singularity",
		"title": "FINAL SINGULARITY",
		"tagline": "Beyond Gravity",
		"sky_top": Color("#080318"),
		"sky_mid": Color("#210d40"),
		"sky_bot": Color("#3d2218"),
		"horizon_glow": Color("#d97706"),
		"primary": Color("#fff3c4"),
		"secondary": Color("#ffd166"),
		"rail_bg": Color("#0d061f"),
		"rail_trim": Color("#2b1845"),
		"block_dark": Color("#1a0e33"),
		"block_mid": Color("#2a194d"),
		"block_inner": Color("#120924"),
		"hazard": Color("#ff2e88"),
		"hazard_core": Color("#ffe5f0"),
		"hazard_base": Color("#33081f"),
		"portal_a": Color("#fff7d6"),
		"portal_b": Color("#ffd166"),
		"portal_c": Color("#c084fc"),
		"particle_col": Color("#fff3c4"),
		"particle_alt": Color("#ffd166"),
		"card_bg": Color("#24113d"),
		"transition": Color("#1a0b2e"),
	},
}

const WORLD_META := {
	1: {"id": 1, "name": "NEON CITY", "range": "001–010", "tagline": "Electric Skyline Origins", "primary": Color("#00ff88"), "secondary": Color("#a855f7"), "bg": Color("#07142b"), "sky_top": Color("#040917"), "sky_mid": Color("#0a1936"), "sky_bot": Color("#190e38"), "bg_style": 1, "unlock_level": 1},
	2: {"id": 2, "name": "COSMIC FRONTIER", "range": "011–020", "tagline": "Space, Planets & Asteroids", "primary": Color("#a855f7"), "secondary": Color("#38bdf8"), "bg": Color("#140836"), "sky_top": Color("#060214"), "sky_mid": Color("#16083a"), "sky_bot": Color("#2a0e4f"), "bg_style": 3, "unlock_level": 11},
	3: {"id": 3, "name": "AQUA DIMENSION", "range": "021–030", "tagline": "Underwater Ruins & Currents", "primary": Color("#00f5d4"), "secondary": Color("#0ea5e9"), "bg": Color("#042636"), "sky_top": Color("#021622"), "sky_mid": Color("#06334a"), "sky_bot": Color("#065266"), "bg_style": 8, "unlock_level": 21},
	4: {"id": 4, "name": "INFERNO ZONE", "range": "031–040", "tagline": "Magma & Fire Hazards", "primary": Color("#ff7b00"), "secondary": Color("#ff2e4d"), "bg": Color("#2c0b08"), "sky_top": Color("#170405"), "sky_mid": Color("#380d08"), "sky_bot": Color("#5c1c07"), "bg_style": 4, "unlock_level": 31},
	5: {"id": 5, "name": "FINAL DIMENSION", "range": "041–050", "tagline": "Glitch & Singularity", "primary": Color("#ff2bd6"), "secondary": Color("#ffd166"), "bg": Color("#1d0636"), "sky_top": Color("#0c031c"), "sky_mid": Color("#210740"), "sky_bot": Color("#0b1d3d"), "bg_style": 9, "unlock_level": 41},
	6: {"id": 6, "name": "CYBER METROPOLIS", "range": "051–060", "tagline": "Skyscrapers & Digital Highways", "primary": Color("#00e5ff"), "secondary": Color("#ff47c2"), "bg": Color("#07152e"), "sky_top": Color("#030a1a"), "sky_mid": Color("#0a2147"), "sky_bot": Color("#1e1042"), "bg_style": 1, "unlock_level": 51},
	7: {"id": 7, "name": "FROZEN ABYSS", "range": "061–070", "tagline": "Ice Caves & Aurora Snow", "primary": Color("#7ce8ff"), "secondary": Color("#e0f7ff"), "bg": Color("#0a2845"), "sky_top": Color("#03101f"), "sky_mid": Color("#0d2d4f"), "sky_bot": Color("#174d73"), "bg_style": 5, "unlock_level": 61},
	8: {"id": 8, "name": "TOXIC WASTELAND", "range": "071–080", "tagline": "Acid Fog & Industrial Vents", "primary": Color("#a3ff12"), "secondary": Color("#22c55e"), "bg": Color("#13260d"), "sky_top": Color("#060f05"), "sky_mid": Color("#12260e"), "sky_bot": Color("#1e3d0f"), "bg_style": 7, "unlock_level": 71},
	9: {"id": 9, "name": "SHADOW REALM", "range": "081–090", "tagline": "Dark Void & Violet Echoes", "primary": Color("#c084fc"), "secondary": Color("#f43f8e"), "bg": Color("#0d081c"), "sky_top": Color("#03020a"), "sky_mid": Color("#100926"), "sky_bot": Color("#1d0d36"), "bg_style": 3, "unlock_level": 81},
	10: {"id": 10, "name": "GOLDEN TEMPLE", "range": "091–100", "tagline": "Ancient Solar Sanctum", "primary": Color("#ffd166"), "secondary": Color("#f59e0b"), "bg": Color("#2b1c09"), "sky_top": Color("#140d04"), "sky_mid": Color("#2e1f0a"), "sky_bot": Color("#4a2f0b"), "bg_style": 6, "unlock_level": 91},
	11: {"id": 11, "name": "ELECTRIC STORM", "range": "101–110", "tagline": "Lightning & Arc Barriers", "primary": Color("#38f9ff"), "secondary": Color("#fde047"), "bg": Color("#0a1938"), "sky_top": Color("#040b1c"), "sky_mid": Color("#0e2554"), "sky_bot": Color("#1e205e"), "bg_style": 2, "unlock_level": 101},
	12: {"id": 12, "name": "MECHANICAL WORLD", "range": "111–120", "tagline": "Gears, Pistons & Steel", "primary": Color("#94a3b8"), "secondary": Color("#fb923c"), "bg": Color("#1a1f2e"), "sky_top": Color("#0c0f17"), "sky_mid": Color("#1b2233"), "sky_bot": Color("#2c2533"), "bg_style": 7, "unlock_level": 111},
	13: {"id": 13, "name": "CRYSTAL CAVERNS", "range": "121–130", "tagline": "Prism Shards & Glow", "primary": Color("#67e8f9"), "secondary": Color("#f0abfc"), "bg": Color("#121a3d"), "sky_top": Color("#070b21"), "sky_mid": Color("#15214d"), "sky_bot": Color("#2c184d"), "bg_style": 5, "unlock_level": 121},
	14: {"id": 14, "name": "SOLAR APOCALYPSE", "range": "131–140", "tagline": "Burning Flares & Corona", "primary": Color("#ffb703"), "secondary": Color("#ff3b30"), "bg": Color("#331206"), "sky_top": Color("#1c0703"), "sky_mid": Color("#401606"), "sky_bot": Color("#6e2907"), "bg_style": 4, "unlock_level": 131},
	15: {"id": 15, "name": "GRAVITY CHAOS", "range": "141–150", "tagline": "Warped Flux Corridors", "primary": Color("#e879f9"), "secondary": Color("#00ffaa"), "bg": Color("#1c0b33"), "sky_top": Color("#0b0417"), "sky_mid": Color("#220d3f"), "sky_bot": Color("#0a2c33"), "bg_style": 9, "unlock_level": 141},
	16: {"id": 16, "name": "QUANTUM MATRIX", "range": "151–160", "tagline": "Digital Grids & Shift Gates", "primary": Color("#00ff88"), "secondary": Color("#00d9ff"), "bg": Color("#05211c"), "sky_top": Color("#020d0a"), "sky_mid": Color("#062620"), "sky_bot": Color("#062838"), "bg_style": 2, "unlock_level": 151},
	17: {"id": 17, "name": "VOID GALAXY", "range": "161–170", "tagline": "Deep Space Black Holes", "primary": Color("#818cf8"), "secondary": Color("#ec4899"), "bg": Color("#0b0724"), "sky_top": Color("#02010c"), "sky_mid": Color("#0e092e"), "sky_bot": Color("#210a3b"), "bg_style": 3, "unlock_level": 161},
	18: {"id": 18, "name": "DRAGON CORE", "range": "171–180", "tagline": "Crimson Fire & Scales", "primary": Color("#ff3b4e"), "secondary": Color("#ffd166"), "bg": Color("#2d0810"), "sky_top": Color("#140307"), "sky_mid": Color("#380a16"), "sky_bot": Color("#59180c"), "bg_style": 4, "unlock_level": 171},
	19: {"id": 19, "name": "TIME FRACTURE", "range": "181–190", "tagline": "Chronos Rifts & Echoes", "primary": Color("#60a5fa"), "secondary": Color("#fde047"), "bg": Color("#11173b"), "sky_top": Color("#060a1f"), "sky_mid": Color("#141c4a"), "sky_bot": Color("#2e1c4a"), "bg_style": 6, "unlock_level": 181},
	20: {"id": 20, "name": "OMEGA SINGULARITY", "range": "191–200", "tagline": "The Last Flip Awaits", "primary": Color("#fff3c4"), "secondary": Color("#ff2bd6"), "bg": Color("#240d3d"), "sky_top": Color("#090318"), "sky_mid": Color("#240c45"), "sky_bot": Color("#472026"), "bg_style": 10, "unlock_level": 191},
}

static func get_world_id(level_num: int) -> int:
	return clampi(int((level_num - 1) / 10) + 1, 1, 20)

static func get_world_meta(world_id: int) -> Dictionary:
	return WORLD_META[clampi(world_id, 1, 20)]

static func get_theme(level_num: int) -> Dictionary:
	if level_num <= 10:
		return THEMES[clampi(level_num, 1, 10)]
	var w := get_world_id(level_num)
	var wm: Dictionary = WORLD_META[w]
	var sub := (level_num - 1) % 10
	var bg_style := int(wm["bg_style"])
	var base: Dictionary = THEMES[bg_style].duplicate(true)
	if level_num == 200:
		base["id"] = 200
		base["title"] = "OMEGA SINGULARITY"
		base["tagline"] = "The Last Flip"
		base["primary"] = Color("#fff3c4")
		base["secondary"] = Color("#ffd166")
		base["portal_a"] = Color("#fff7d6")
		base["portal_b"] = Color("#ffd166")
		base["portal_c"] = Color("#ff2bd6")
		return base
	var shift := (float(sub) - 4.5) * 0.016
	base["id"] = level_num
	base["title"] = str(wm["name"])
	base["tagline"] = str(wm["tagline"])
	base["primary"] = _hue_shift(wm["primary"], shift)
	base["secondary"] = _hue_shift(wm["secondary"], -shift * 1.1)
	base["sky_top"] = wm["sky_top"]
	base["sky_mid"] = _hue_shift(wm["sky_mid"], shift * 0.6)
	base["sky_bot"] = _hue_shift(wm["sky_bot"], shift * 0.6)
	base["card_bg"] = _hue_shift(wm["bg"], shift * 0.5)
	base["portal_a"] = base["primary"]
	base["portal_b"] = base["secondary"]
	base["particle_col"] = base["primary"]
	base["particle_alt"] = base["secondary"]
	return base

static func _hue_shift(c: Color, delta_h: float) -> Color:
	var h := fposmod(c.h + delta_h, 1.0)
	return Color.from_hsv(h, clampf(c.s, 0.0, 1.0), clampf(c.v, 0.0, 1.0), c.a)

static func get_theme_count() -> int:
	return WORLD_META.size()
