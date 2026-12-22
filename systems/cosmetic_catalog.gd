extends Node

## Data-driven Coin Shop Cosmetic Catalog for GRAVITY FLIP (NextBuildX).
## Covers all 7 cosmetic categories with balanced pricing tiers:
##   Basic:     100–300 coins
##   Uncommon:  350–700 coins
##   Rare:      750–1,500 coins
##   Epic:      1,600–3,000 coins
##   Legendary: 3,500–6,000 coins
## Zero real-money purchases, zero ads, purely earned in-game coins.

const CATEGORIES := [
	{"id": "accessory", "label": "ACCESSORIES", "short": "GEAR", "accent": Color("#FF5FA2")},
	{"id": "trail", "label": "TRAILS", "short": "TRAIL", "accent": Color("#00D4FF")},
	{"id": "flip", "label": "FLIP EFFECTS", "short": "FLIP", "accent": Color("#9E6BFF")},
	{"id": "portal", "label": "PORTALS", "short": "PORTAL", "accent": Color("#20D4CE")},
	{"id": "victory", "label": "VICTORY", "short": "WIN", "accent": Color("#FFCC33")},
	{"id": "profile", "label": "PROFILE", "short": "PROFILE", "accent": Color("#2EB8FF")},
	{"id": "menu_theme", "label": "MENU THEMES", "short": "THEME", "accent": Color("#23D96B")},
]

const ACCESSORY_SLOTS := ["hat", "glasses", "antenna", "face", "shoulder", "ornament"]
const PROFILE_SLOTS := ["profile_frame", "profile_nameplate", "profile_badge", "profile_bg"]

const ALL_EQUIP_SLOTS := [
	"hat", "glasses", "antenna", "face", "shoulder", "ornament",
	"trail", "flip", "portal", "victory",
	"profile_frame", "profile_nameplate", "profile_badge", "profile_bg",
	"menu_theme",
]

const TIER_COLORS := {
	"DEFAULT": Color("#94A3B8"),
	"BASIC": Color("#64748B"),
	"UNCOMMON": Color("#22C55E"),
	"RARE": Color("#38BDF8"),
	"EPIC": Color("#A855F7"),
	"LEGENDARY": Color("#F59E0B"),
}

const DEFAULT_EQUIPPED := {
	"hat": "none",
	"glasses": "none",
	"antenna": "none",
	"face": "none",
	"shoulder": "none",
	"ornament": "none",
	"trail": "trail_default",
	"flip": "flip_default",
	"portal": "portal_default",
	"victory": "victory_default",
	"profile_frame": "pframe_default",
	"profile_nameplate": "pname_default",
	"profile_badge": "pbadge_default",
	"profile_bg": "pbg_default",
	"menu_theme": "mtheme_default",
}

const DEFAULT_OWNED := [
	"trail_default",
	"flip_default",
	"portal_default",
	"victory_default",
	"pframe_default",
	"pname_default",
	"pbadge_default",
	"pbg_default",
	"mtheme_default",
]

var ITEMS: Array[Dictionary] = []
var _by_id: Dictionary = {}

func _ready() -> void:
	_build_catalog()

func _add(id: String, name: String, category: String, slot: String, tier: String, price: int, desc: String, primary: Color, secondary: Color = Color.WHITE, extra: Dictionary = {}) -> void:
	var item := {
		"id": id,
		"name": name,
		"category": category,
		"slot": slot,
		"tier": tier,
		"price": price,
		"desc": desc,
		"primary": primary,
		"secondary": secondary,
		"is_default": (price == 0 and DEFAULT_OWNED.has(id)),
	}
	for k in extra.keys():
		item[k] = extra[k]
	ITEMS.append(item)
	_by_id[id] = item

func _build_catalog() -> void:
	ITEMS.clear()
	_by_id.clear()

	# =========================================================================
	# 1. ROBOT ACCESSORIES (Hats, Glasses, Antennas, Faces, Shoulders, Ornaments)
	# =========================================================================
	# Hats
	_add("hat_cap", "Pilot Cap", "accessory", "hat", "BASIC", 150, "Sporty arcade visor cap", Color("#2EB8FF"), Color("#FFFFFF"), {"style": "cap"})
	_add("hat_beanie", "Star Beanie", "accessory", "hat", "BASIC", 220, "Cozy knit cap with star pom", Color("#FF5FA2"), Color("#FFE066"), {"style": "beanie"})
	_add("hat_wizard", "Cosmic Wizard", "accessory", "hat", "UNCOMMON", 550, "Mystic pointed nebula hat", Color("#7C3AED"), Color("#FFD166"), {"style": "wizard"})
	_add("hat_tophat", "Dapper Top Hat", "accessory", "hat", "RARE", 900, "Classic gold-banded top hat", Color("#1E293B"), Color("#F59E0B"), {"style": "tophat"})
	_add("hat_crown", "Royal Crown", "accessory", "hat", "LEGENDARY", 4200, "Jeweled sovereign gold crown", Color("#FFD166"), Color("#FF2E63"), {"style": "crown"})

	# Glasses
	_add("gls_round", "Retro Specs", "accessory", "glasses", "BASIC", 120, "Friendly round pilot glasses", Color("#00E5FF"), Color("#1E293B"), {"style": "round"})
	_add("gls_shades", "Cool Shades", "accessory", "glasses", "BASIC", 260, "Glossy dark arcade sunglasses", Color("#0F172A"), Color("#38BDF8"), {"style": "shades"})
	_add("gls_visor", "Neon Visor", "accessory", "glasses", "UNCOMMON", 480, "Wide cyber neon light visor", Color("#FF2BD6"), Color("#00F0FF"), {"style": "visor"})
	_add("gls_star", "Star Goggles", "accessory", "glasses", "RARE", 850, "Star-shaped party shades", Color("#FFD166"), Color("#FF5FA2"), {"style": "star"})
	_add("gls_holo", "Holo Lenses", "accessory", "glasses", "EPIC", 1800, "Prismatic targeting optics", Color("#00FF88"), Color("#A855F7"), {"style": "holo"})

	# Antennas
	_add("ant_spring", "Bouncy Coil", "accessory", "antenna", "BASIC", 160, "Playful coiled spring tip", Color("#23D96B"), Color("#FFE066"), {"style": "spring"})
	_add("ant_heart", "Heart Signal", "accessory", "antenna", "UNCOMMON", 380, "Glowing floating heart antenna", Color("#FF5FA2"), Color("#FFB3D1"), {"style": "heart"})
	_add("ant_dish", "Astro Dish", "accessory", "antenna", "UNCOMMON", 520, "Mini satellite receiver dish", Color("#94A3B8"), Color("#00E5FF"), {"style": "dish"})
	_add("ant_tesla", "Tesla Spire", "accessory", "antenna", "RARE", 1100, "Crackling plasma arc antenna", Color("#38F9FF"), Color("#FDE047"), {"style": "tesla"})

	# Robot Face Expressions
	_add("face_happy", "Sunny Smile", "accessory", "face", "BASIC", 140, "Bright happy curved smile", Color("#FFE066"), Color("#FF8FAB"), {"style": "happy"})
	_add("face_wink", "Cheeky Wink", "accessory", "face", "BASIC", 200, "Playful winking pilot mood", Color("#00F0FF"), Color("#FF5FA2"), {"style": "wink"})
	_add("face_cool", "Smirk Mode", "accessory", "face", "UNCOMMON", 420, "Confident arcade smirk", Color("#23D96B"), Color("#E2FCEB"), {"style": "smirk"})
	_add("face_blush", "Rosy Cheeks", "accessory", "face", "UNCOMMON", 460, "Adorable glowing cheek blushes", Color("#FF75B5"), Color("#FFD6E7"), {"style": "blush"})
	_add("face_pixel", "8-Bit Eyes", "accessory", "face", "RARE", 950, "Retro pixel expression pack", Color("#00FF88"), Color("#FDE047"), {"style": "pixel"})
	_add("face_starry", "Starstruck", "accessory", "face", "EPIC", 1650, "Shimmering cosmic star eyes", Color("#FFD166"), Color("#FFFFFF"), {"style": "starry"})

	# Shoulder Decorations
	_add("sh_pads", "Turbo Fins", "accessory", "shoulder", "BASIC", 280, "Sleek mini shoulder fins", Color("#2EB8FF"), Color("#00F0FF"), {"style": "fins"})
	_add("sh_spikes", "Mecha Pauldrons", "accessory", "shoulder", "UNCOMMON", 580, "Bolted armored shoulder guards", Color("#94A3B8"), Color("#FF8C42"), {"style": "pauldrons"})
	_add("sh_wings", "Angel Wings", "accessory", "shoulder", "RARE", 1350, "Feathered light shoulder wings", Color("#FFFFFF"), Color("#7CE8FF"), {"style": "wings"})
	_add("sh_jets", "Plasma Jets", "accessory", "shoulder", "EPIC", 2200, "Twin glowing micro jetpacks", Color("#FF7B00"), Color("#FFE066"), {"style": "jets"})

	# Special Robot Ornaments
	_add("orn_bow", "Bow Tie", "accessory", "ornament", "BASIC", 180, "Neat glowing chest bow tie", Color("#FF5FA2"), Color("#FFFFFF"), {"style": "bowtie"})
	_add("orn_medal", "Gold Medal", "accessory", "ornament", "UNCOMMON", 600, "Championship ribbon badge", Color("#FFD166"), Color("#FF4E6D"), {"style": "medal"})
	_add("orn_halo", "Solar Halo", "accessory", "ornament", "EPIC", 2400, "Floating golden orbit ring", Color("#FFE066"), Color("#FFF9DB"), {"style": "halo"})
	_add("orn_orbit", "Mini Saturn", "accessory", "ornament", "LEGENDARY", 4800, "Orbiting ringed planet charm", Color("#C084FC"), Color("#FFD166"), {"style": "orbit"})

	# =========================================================================
	# 2. MOVEMENT EFFECTS (Default + 8 Trails)
	# =========================================================================
	_add("trail_default", "Skin Trail", "trail", "trail", "DEFAULT", 0, "Matches your equipped robot", Color("#00E5FF"), Color("#FFFFFF"), {"style": "default"})
	_add("trail_pixel", "Pixel Trail", "trail", "trail", "BASIC", 260, "Crisp retro 8-bit square blocks", Color("#00FF88"), Color("#FDE047"), {"style": "pixel"})
	_add("trail_ice", "Ice Trail", "trail", "trail", "UNCOMMON", 450, "Frost crystals & icy mist", Color("#7CE8FF"), Color("#FFFFFF"), {"style": "ice"})
	_add("trail_fire", "Fire Trail", "trail", "trail", "UNCOMMON", 620, "Blazing ember flame stream", Color("#FF6B00"), Color("#FFE066"), {"style": "fire"})
	_add("trail_electric", "Electric Trail", "trail", "trail", "RARE", 850, "Crackling high-voltage arcs", Color("#38F9FF"), Color("#FDE047"), {"style": "electric"})
	_add("trail_shadow", "Shadow Trail", "trail", "trail", "RARE", 1100, "Dark smoky violet phantom", Color("#7C3AED"), Color("#1E1B4B"), {"style": "shadow"})
	_add("trail_rainbow", "Rainbow Trail", "trail", "trail", "EPIC", 1850, "Bright sweeping spectrum ribbon", Color("#FF5FA2"), Color("#00E5FF"), {"style": "rainbow"})
	_add("trail_galaxy", "Galaxy Trail", "trail", "trail", "EPIC", 2500, "Deep nebula dust & star specks", Color("#C084FC"), Color("#38BDF8"), {"style": "galaxy"})
	_add("trail_golden", "Golden Trail", "trail", "trail", "LEGENDARY", 3800, "Royal gilded shimmer stream", Color("#FFD166"), Color("#FFFBEB"), {"style": "golden"})

	# =========================================================================
	# 3. GRAVITY FLIP EFFECTS (Default + 6 Flip FX)
	# =========================================================================
	_add("flip_default", "Classic Pulse", "flip", "flip", "DEFAULT", 0, "Clean expanding flip ring", Color("#00E5FF"), Color("#FFFFFF"), {"style": "default"})
	_add("flip_bubble", "Bubble Burst", "flip", "flip", "BASIC", 240, "Playful popping aqua bubbles", Color("#00F5D4"), Color("#FFFFFF"), {"style": "bubble"})
	_add("flip_energy", "Energy Burst", "flip", "flip", "UNCOMMON", 500, "Radial shockwave burst rays", Color("#23D96B"), Color("#A6FFFF"), {"style": "energy"})
	_add("flip_electric", "Electric Flip", "flip", "flip", "RARE", 920, "Snappy charged arc discharge", Color("#38F9FF"), Color("#FDE047"), {"style": "electric"})
	_add("flip_star", "Star Explosion", "flip", "flip", "RARE", 1300, "Dazzling starburst ring pop", Color("#FFD166"), Color("#FF5FA2"), {"style": "star"})
	_add("flip_lightning", "Lightning Strike", "flip", "flip", "EPIC", 2100, "Twin jagged thunderbolts", Color("#FDE047"), Color("#60A5FA"), {"style": "lightning"})
	_add("flip_cosmic", "Cosmic Distortion", "flip", "flip", "LEGENDARY", 4000, "Warping nebula gravity ripple", Color("#C084FC"), Color("#FF2BD6"), {"style": "cosmic"})

	# =========================================================================
	# 4. PORTAL COLLECTION (Default + 6 Portals)
	# =========================================================================
	_add("portal_default", "World Portal", "portal", "portal", "DEFAULT", 0, "Matches the current world", Color("#00F0FF"), Color("#C084FC"), {"style": "default", "col_c": Color("#38BDF8")})
	_add("portal_aqua", "Aqua Portal", "portal", "portal", "UNCOMMON", 480, "Swirling ocean current vortex", Color("#00F5D4"), Color("#0EA5E9"), {"style": "aqua", "col_c": Color("#E0FFFF")})
	_add("portal_neon", "Neon Portal", "portal", "portal", "UNCOMMON", 640, "Electric synthwave ring gate", Color("#FF2BD6"), Color("#00E5FF"), {"style": "neon", "col_c": Color("#FDE047")})
	_add("portal_crystal", "Crystal Portal", "portal", "portal", "RARE", 1150, "Faceted prism ice gateway", Color("#7CE8FF"), Color("#E879F9"), {"style": "crystal", "col_c": Color("#FFFFFF")})
	_add("portal_fire", "Fire Portal", "portal", "portal", "RARE", 1400, "Roaring solar ember vortex", Color("#FF6B00"), Color("#FFD166"), {"style": "fire", "col_c": Color("#FF2E4D")})
	_add("portal_galaxy", "Galaxy Portal", "portal", "portal", "EPIC", 2300, "Deep-space spiral wormhole", Color("#A855F7"), Color("#38BDF8"), {"style": "galaxy", "col_c": Color("#F472B6")})
	_add("portal_golden", "Golden Portal", "portal", "portal", "LEGENDARY", 4500, "Radiant gilded champion gate", Color("#FFD166"), Color("#FFF7D6"), {"style": "golden", "col_c": Color("#F59E0B")})

	# =========================================================================
	# 5. VICTORY CELEBRATIONS (Default + 5 Celebrations)
	# =========================================================================
	_add("victory_default", "Classic Pop", "victory", "victory", "DEFAULT", 0, "Cheerful standard win burst", Color("#23D96B"), Color("#FFD166"), {"style": "default"})
	_add("victory_confetti", "Mega Confetti", "victory", "victory", "BASIC", 280, "Extra-lush rainbow confetti", Color("#FF5FA2"), Color("#2EB8FF"), {"style": "confetti"})
	_add("victory_dance", "Robot Dance", "victory", "victory", "UNCOMMON", 580, "Happy spinning robot bounce", Color("#20D4CE"), Color("#FFE066"), {"style": "dance"})
	_add("victory_fireworks", "Sky Fireworks", "victory", "victory", "RARE", 1250, "Bursting neon firework blooms", Color("#FF8C42"), Color("#FF2BD6"), {"style": "fireworks"})
	_add("victory_golden", "Golden Gala", "victory", "victory", "EPIC", 2400, "Gilded stars & shimmering rain", Color("#FFD166"), Color("#FFFBEB"), {"style": "golden"})
	_add("victory_special", "Grand Finale", "victory", "victory", "LEGENDARY", 5000, "Fireworks, dance & gold shower", Color("#C084FC"), Color("#FFD166"), {"style": "special"})

	# =========================================================================
	# 6. PLAYER PROFILE CUSTOMIZATION (Frames, Nameplates, Badges, Backgrounds)
	# =========================================================================
	# Frames
	_add("pframe_default", "Sky Frame", "profile", "profile_frame", "DEFAULT", 0, "Classic rounded cyan frame", Color("#20D4CE"), Color("#1B2A6B"), {"style": "default"})
	_add("pframe_neon", "Neon Rim", "profile", "profile_frame", "BASIC", 200, "Bright electric cyan-pink rim", Color("#00E5FF"), Color("#FF2BD6"), {"style": "neon"})
	_add("pframe_gold", "Champion Frame", "profile", "profile_frame", "RARE", 980, "Polished double gold border", Color("#FFD166"), Color("#B45309"), {"style": "gold"})
	_add("pframe_cosmic", "Cosmic Ring", "profile", "profile_frame", "EPIC", 1900, "Glowing stardust halo frame", Color("#A855F7"), Color("#38BDF8"), {"style": "cosmic"})

	# Nameplates
	_add("pname_default", "Clean Plate", "profile", "profile_nameplate", "DEFAULT", 0, "Standard light name banner", Color("#F0F6FF"), Color("#2EB8FF"), {"style": "default"})
	_add("pname_mint", "Mint Ribbon", "profile", "profile_nameplate", "BASIC", 180, "Fresh emerald pilot banner", Color("#D1FAE5"), Color("#10B981"), {"style": "mint"})
	_add("pname_sunset", "Sunset Bar", "profile", "profile_nameplate", "UNCOMMON", 440, "Warm coral-gold gradient plate", Color("#FFE4D6"), Color("#FF6B6B"), {"style": "sunset"})
	_add("pname_royal", "Royal Plaque", "profile", "profile_nameplate", "EPIC", 1700, "Deep velvet & gold nameplate", Color("#2E1065"), Color("#FFD166"), {"style": "royal"})

	# Badges
	_add("pbadge_default", "Rookie Wing", "profile", "profile_badge", "DEFAULT", 0, "Starter flyer emblem", Color("#38BDF8"), Color("#FFFFFF"), {"style": "none", "label": "PILOT"})
	_add("pbadge_bolt", "Bolt Ace", "profile", "profile_badge", "BASIC", 220, "Lightning speed badge icon", Color("#FDE047"), Color("#0E1738"), {"style": "bolt", "label": "VOLT ACE"})
	_add("pbadge_star", "Star Hero", "profile", "profile_badge", "UNCOMMON", 540, "Radiant gold star badge", Color("#FFD166"), Color("#FF8C42"), {"style": "star", "label": "STAR HERO"})
	_add("pbadge_crown", "Legend Crown", "profile", "profile_badge", "LEGENDARY", 3600, "Prestigious crown emblem", Color("#FFD166"), Color("#FF2BD6"), {"style": "crown", "label": "LEGEND"})

	# Profile Backgrounds
	_add("pbg_default", "Sky Glow", "profile", "profile_bg", "DEFAULT", 0, "Cheerful bright blue sky", Color("#24B8FF"), Color("#6C5CE7"), {"style": "default", "mid": Color("#4687FF")})
	_add("pbg_aurora", "Polar Aurora", "profile", "profile_bg", "UNCOMMON", 490, "Glacial teal-indigo shimmer", Color("#00F5D4"), Color("#1E3A8A"), {"style": "aurora", "mid": Color("#0EA5E9")})
	_add("pbg_ember", "Solar Sunset", "profile", "profile_bg", "RARE", 880, "Warm fiery horizon backdrop", Color("#FF7B00"), Color("#991B1B"), {"style": "ember", "mid": Color("#F43F5E")})
	_add("pbg_galaxy", "Starfield Card", "profile", "profile_bg", "EPIC", 2000, "Deep cosmic indigo backdrop", Color("#0F172A"), Color("#7E22CE"), {"style": "galaxy", "mid": Color("#312E81")})

	# =========================================================================
	# 7. MENU THEMES (Default + 6 Menu Themes)
	# =========================================================================
	_add("mtheme_default", "Sunny Sky", "menu_theme", "menu_theme", "DEFAULT", 0, "Classic bright arcade sky", Color("#24B8FF"), Color("#6C5CE7"), {"top": Color("#24B8FF"), "mid": Color("#4687FF"), "bot": Color("#6C5CE7"), "accent": Color("#FFCC33"), "style": "default"})
	_add("mtheme_ocean", "Ocean Theme", "menu_theme", "menu_theme", "BASIC", 300, "Refreshing turquoise sea", Color("#00B4D8"), Color("#023E8A"), {"top": Color("#00D4FF"), "mid": Color("#0096C7"), "bot": Color("#023E8A"), "accent": Color("#90E0EF"), "style": "ocean"})
	_add("mtheme_candy", "Candy Theme", "menu_theme", "menu_theme", "UNCOMMON", 550, "Sweet pastel bubblegum sky", Color("#FF75B5"), Color("#A855F7"), {"top": Color("#FF85C0"), "mid": Color("#FFA8D5"), "bot": Color("#9E6BFF"), "accent": Color("#FFE066"), "style": "candy"})
	_add("mtheme_jungle", "Jungle Theme", "menu_theme", "menu_theme", "UNCOMMON", 680, "Lush emerald canopy breeze", Color("#22C55E"), Color("#064E3B"), {"top": Color("#34D399"), "mid": Color("#10B981"), "bot": Color("#065F46"), "accent": Color("#FDE047"), "style": "jungle"})
	_add("mtheme_cyber", "Cyber Theme", "menu_theme", "menu_theme", "RARE", 1200, "Electric midnight grid glow", Color("#0F172A"), Color("#00E5FF"), {"top": Color("#0A1128"), "mid": Color("#132A5C"), "bot": Color("#1E0E45"), "accent": Color("#00F0FF"), "style": "cyber"})
	_add("mtheme_space", "Space Theme", "menu_theme", "menu_theme", "EPIC", 2200, "Deep orbital starlight night", Color("#0B0F2E"), Color("#4C1D95"), {"top": Color("#06081A"), "mid": Color("#161B4D"), "bot": Color("#2E1065"), "accent": Color("#38BDF8"), "style": "space"})
	_add("mtheme_galaxy", "Galaxy Theme", "menu_theme", "menu_theme", "LEGENDARY", 4400, "Vivid swirling nebula dream", Color("#2E1065"), Color("#EC4899"), {"top": Color("#0D0526"), "mid": Color("#3B0764"), "bot": Color("#831843"), "accent": Color("#FFD166"), "style": "galaxy"})

func get_categories() -> Array:
	return CATEGORIES

func get_all_items() -> Array[Dictionary]:
	if ITEMS.is_empty():
		_build_catalog()
	return ITEMS

func get_purchasable_items() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item in get_all_items():
		if not bool(item.get("is_default", false)) and int(item["price"]) > 0:
			out.append(item)
	return out

func get_item(item_id: String) -> Dictionary:
	if _by_id.is_empty():
		_build_catalog()
	if _by_id.has(item_id):
		return _by_id[item_id]
	return {}

func get_items_by_category(category: String, slot_filter: String = "ALL") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item in get_all_items():
		if str(item["category"]) == category:
			if slot_filter == "ALL" or str(item["slot"]) == slot_filter:
				out.append(item)
	return out

func get_tier_color(tier: String) -> Color:
	return TIER_COLORS.get(tier, Color("#94A3B8"))

func get_default_owned() -> Array[String]:
	var out: Array[String] = []
	for id in DEFAULT_OWNED:
		out.append(str(id))
	return out

func get_default_equipped() -> Dictionary:
	return DEFAULT_EQUIPPED.duplicate(true)

func is_valid_slot(slot: String) -> bool:
	return ALL_EQUIP_SLOTS.has(slot)

func get_menu_theme_palette(item_id: String = "") -> Dictionary:
	var target := item_id
	if target.is_empty() and SaveManager != null:
		target = SaveManager.get_equipped_cosmetic("menu_theme")
	var item := get_item(target)
	if item.is_empty() or not item.has("top"):
		item = get_item("mtheme_default")
	return {
		"id": str(item["id"]),
		"top": item.get("top", Color("#24B8FF")),
		"mid": item.get("mid", Color("#4687FF")),
		"bot": item.get("bot", Color("#6C5CE7")),
		"accent": item.get("accent", Color("#FFCC33")),
		"style": str(item.get("style", "default")),
	}
