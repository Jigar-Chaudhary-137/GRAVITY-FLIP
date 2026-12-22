extends Node

## Separate Cosmetic Environment Collection for GRAVITY FLIP (NextBuildX).
## 10 visual environments + "campaign_default" (preserves each campaign world's identity).
## Strictly cosmetic: changes background, parallax, palette, ambient particles, and portal glow.
## Never alters collision boxes, obstacle timings, speeds, or level difficulty.

const CAMPAIGN_DEFAULT_ID := "campaign_default"

const ENVIRONMENTS := [
	{
		"id": "env_neon_city",
		"name": "Neon City",
		"tagline": "Electric Skyline Glow",
		"price": 0,
		"tier": "DEFAULT",
		"bg_style": 1,
		"sky_top": Color("#050817"),
		"sky_mid": Color("#0d1538"),
		"sky_bot": Color("#1e0e3d"),
		"horizon_glow": Color("#4c1d95"),
		"primary": Color("#00e5ff"),
		"secondary": Color("#8b5cf6"),
		"rail_bg": Color("#070c22"),
		"rail_trim": Color("#111b40"),
		"portal_a": Color("#00f0ff"),
		"portal_b": Color("#c084fc"),
		"portal_c": Color("#38bdf8"),
		"particle_col": Color("#00e5ff"),
		"particle_alt": Color("#b366ff"),
		"card_bg": Color("#0a1432"),
		"transition": Color("#071028"),
	},
	{
		"id": "env_cosmic_galaxy",
		"name": "Cosmic Galaxy",
		"tagline": "Ringed Worlds & Nebula",
		"price": 450,
		"tier": "UNCOMMON",
		"bg_style": 3,
		"sky_top": Color("#060214"),
		"sky_mid": Color("#16083a"),
		"sky_bot": Color("#2d0b47"),
		"horizon_glow": Color("#7e22ce"),
		"primary": Color("#c084fc"),
		"secondary": Color("#f472b6"),
		"rail_bg": Color("#0b041c"),
		"rail_trim": Color("#201040"),
		"portal_a": Color("#f472b6"),
		"portal_b": Color("#c084fc"),
		"portal_c": Color("#60a5fa"),
		"particle_col": Color("#e879f9"),
		"particle_alt": Color("#93c5fd"),
		"card_bg": Color("#1a0a38"),
		"transition": Color("#16062e"),
	},
	{
		"id": "env_aqua_ocean",
		"name": "Aqua Ocean",
		"tagline": "Sunlit Coral & Bubbles",
		"price": 400,
		"tier": "UNCOMMON",
		"bg_style": 8,
		"sky_top": Color("#021622"),
		"sky_mid": Color("#06334a"),
		"sky_bot": Color("#065266"),
		"horizon_glow": Color("#0e7490"),
		"primary": Color("#00f5d4"),
		"secondary": Color("#38bdf8"),
		"rail_bg": Color("#031924"),
		"rail_trim": Color("#0a3b4c"),
		"portal_a": Color("#00f5d4"),
		"portal_b": Color("#38bdf8"),
		"portal_c": Color("#e0ffff"),
		"particle_col": Color("#99f6e4"),
		"particle_alt": Color("#38bdf8"),
		"card_bg": Color("#062f42"),
		"transition": Color("#042636"),
	},
	{
		"id": "env_inferno",
		"name": "Inferno",
		"tagline": "Volcanic Peaks & Magma",
		"price": 650,
		"tier": "UNCOMMON",
		"bg_style": 4,
		"sky_top": Color("#160405"),
		"sky_mid": Color("#360d08"),
		"sky_bot": Color("#591c07"),
		"horizon_glow": Color("#c2410c"),
		"primary": Color("#ff7b00"),
		"secondary": Color("#ffb703"),
		"rail_bg": Color("#1a0605"),
		"rail_trim": Color("#3b120b"),
		"portal_a": Color("#ff7b00"),
		"portal_b": Color("#ffd166"),
		"portal_c": Color("#ff2e63"),
		"particle_col": Color("#ff9100"),
		"particle_alt": Color("#ffe066"),
		"card_bg": Color("#2e0e09"),
		"transition": Color("#290905"),
	},
	{
		"id": "env_candy_kingdom",
		"name": "Candy Kingdom",
		"tagline": "Sugar Hills & Lollipops",
		"price": 850,
		"tier": "RARE",
		"bg_style": 11,
		"sky_top": Color("#2c1240"),
		"sky_mid": Color("#541f5c"),
		"sky_bot": Color("#3d1c59"),
		"horizon_glow": Color("#ec4899"),
		"primary": Color("#ff75b5"),
		"secondary": Color("#7ce8ff"),
		"rail_bg": Color("#260f36"),
		"rail_trim": Color("#4a1d5e"),
		"portal_a": Color("#ff75b5"),
		"portal_b": Color("#ffe066"),
		"portal_c": Color("#7ce8ff"),
		"particle_col": Color("#ffb3d9"),
		"particle_alt": Color("#ffe066"),
		"card_bg": Color("#3d1852"),
		"transition": Color("#2a0e3d"),
	},
	{
		"id": "env_jungle_adventure",
		"name": "Jungle Adventure",
		"tagline": "Emerald Vines & Fireflies",
		"price": 900,
		"tier": "RARE",
		"bg_style": 12,
		"sky_top": Color("#041c14"),
		"sky_mid": Color("#0a3625"),
		"sky_bot": Color("#134d2c"),
		"horizon_glow": Color("#16a34a"),
		"primary": Color("#4ade80"),
		"secondary": Color("#fde047"),
		"rail_bg": Color("#051a12"),
		"rail_trim": Color("#0f3825"),
		"portal_a": Color("#4ade80"),
		"portal_b": Color("#fde047"),
		"portal_c": Color("#2dd4bf"),
		"particle_col": Color("#fef08a"),
		"particle_alt": Color("#4ade80"),
		"card_bg": Color("#0c3323"),
		"transition": Color("#072418"),
	},
	{
		"id": "env_ice_kingdom",
		"name": "Ice Kingdom",
		"tagline": "Crystal Glaciers & Aurora",
		"price": 1150,
		"tier": "RARE",
		"bg_style": 5,
		"sky_top": Color("#041120"),
		"sky_mid": Color("#0c2b4a"),
		"sky_bot": Color("#17496e"),
		"horizon_glow": Color("#0284c7"),
		"primary": Color("#7ce8ff"),
		"secondary": Color("#e0f7ff"),
		"rail_bg": Color("#051729"),
		"rail_trim": Color("#133759"),
		"portal_a": Color("#7ce8ff"),
		"portal_b": Color("#e0f7ff"),
		"portal_c": Color("#38bdf8"),
		"particle_col": Color("#e8faff"),
		"particle_alt": Color("#7ce8ff"),
		"card_bg": Color("#0c2c4a"),
		"transition": Color("#08243d"),
	},
	{
		"id": "env_golden_temple",
		"name": "Golden Temple",
		"tagline": "Sacred Sun & Ziggurats",
		"price": 1800,
		"tier": "EPIC",
		"bg_style": 6,
		"sky_top": Color("#140d04"),
		"sky_mid": Color("#2d1e0a"),
		"sky_bot": Color("#472c0b"),
		"horizon_glow": Color("#b45309"),
		"primary": Color("#ffd166"),
		"secondary": Color("#f59e0b"),
		"rail_bg": Color("#170f05"),
		"rail_trim": Color("#38240c"),
		"portal_a": Color("#ffd166"),
		"portal_b": Color("#fbbf24"),
		"portal_c": Color("#fff7d1"),
		"particle_col": Color("#ffe58a"),
		"particle_alt": Color("#f59e0b"),
		"card_bg": Color("#291c09"),
		"transition": Color("#241707"),
	},
	{
		"id": "env_cyber_world",
		"name": "Cyber World",
		"tagline": "Matrix Circuits & Lasers",
		"price": 2200,
		"tier": "EPIC",
		"bg_style": 2,
		"sky_top": Color("#020d08"),
		"sky_mid": Color("#062016"),
		"sky_bot": Color("#041610"),
		"horizon_glow": Color("#0f5132"),
		"primary": Color("#00ff88"),
		"secondary": Color("#14b8a6"),
		"rail_bg": Color("#04120c"),
		"rail_trim": Color("#0c2b1e"),
		"portal_a": Color("#00ff88"),
		"portal_b": Color("#2dd4bf"),
		"portal_c": Color("#d9f99d"),
		"particle_col": Color("#00ff88"),
		"particle_alt": Color("#14b8a6"),
		"card_bg": Color("#062116"),
		"transition": Color("#041910"),
	},
	{
		"id": "env_dream_dimension",
		"name": "Dream Dimension",
		"tagline": "Floating Islands & Stardust",
		"price": 3900,
		"tier": "LEGENDARY",
		"bg_style": 13,
		"sky_top": Color("#0e0728"),
		"sky_mid": Color("#221254"),
		"sky_bot": Color("#113357"),
		"horizon_glow": Color("#a855f7"),
		"primary": Color("#e879f9"),
		"secondary": Color("#67e8f9"),
		"rail_bg": Color("#0c0724"),
		"rail_trim": Color("#271654"),
		"portal_a": Color("#e879f9"),
		"portal_b": Color("#67e8f9"),
		"portal_c": Color("#fff3c4"),
		"particle_col": Color("#f5d0fe"),
		"particle_alt": Color("#a5f3fc"),
		"card_bg": Color("#1d114a"),
		"transition": Color("#130b36"),
	},
]

var _by_id: Dictionary = {}

func _ready() -> void:
	for env in ENVIRONMENTS:
		_by_id[str(env["id"])] = env

func get_all_environments() -> Array:
	return ENVIRONMENTS

func get_environment_count() -> int:
	return ENVIRONMENTS.size()

func get_environment(env_id: String) -> Dictionary:
	if _by_id.is_empty():
		for env in ENVIRONMENTS:
			_by_id[str(env["id"])] = env
	if _by_id.has(env_id):
		return _by_id[env_id]
	return {}

func build_theme_override(env_id: String, base_theme: Dictionary) -> Dictionary:
	var env := get_environment(env_id)
	if env.is_empty():
		return base_theme
	var out := base_theme.duplicate(true)
	for key in [
		"sky_top", "sky_mid", "sky_bot", "horizon_glow",
		"primary", "secondary", "rail_bg", "rail_trim",
		"portal_a", "portal_b", "portal_c",
		"particle_col", "particle_alt", "card_bg", "transition",
	]:
		out[key] = env[key]
	out["env_id"] = str(env["id"])
	out["bg_style"] = int(env["bg_style"])
	out["block_dark"] = (env["rail_bg"] as Color).lightened(0.06)
	out["block_mid"] = (env["rail_trim"] as Color).lightened(0.05)
	out["block_inner"] = (env["rail_bg"] as Color).darkened(0.08)
	return out
