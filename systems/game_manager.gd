extends Node

## Central state manager, 50-skin catalog (5 rarities, 8 design families),
## controlled hazard time scaling, toast notifications, and smooth scene transitions.

const RARITY_COLORS := {
	"COMMON": Color("#94a3b8"),
	"RARE": Color("#38bdf8"),
	"EPIC": Color("#c084fc"),
	"LEGENDARY": Color("#fbbf24"),
	"MYTHIC": Color("#ff2bd6"),
}

const EYE_STYLES := ["oval", "slit", "bar", "chevron", "angry", "glitch", "star"]
const ANT_STYLES := ["orb", "twin", "blade", "fin", "crown", "horn", "bolt"]
const WING_STYLES := ["fin", "stealth", "turbo", "flare", "hydro", "angel", "heavy", "glitch"]
const CORE_STYLES := ["circle", "diamond", "shield", "square", "ring", "star"]

# Original 12 authored skins preserved verbatim + 38 additional distinct skins = 50 total!
const BASE_SKINS := [
	{"id": "default", "name": "NOVA-01", "tagline": "NextBuildX Classic", "price": 0, "rarity": "COMMON", "family": "CLASSIC", "body_light": Color("#eef7ff"), "body_mid": Color("#b4cde6"), "body_dark": Color("#5d769b"), "outline": Color("#14213d"), "trim": Color("#385682"), "visor_bg": Color("#09152e"), "eye": Color("#00f0ff"), "core": Color("#a855f7"), "flame_inner": Color("#e0ffff"), "flame_outer": Color("#00d4ff"), "accent": Color("#00e5ff"), "trail_color": Color("#00e5ff"), "eye_style": "oval", "antenna_style": "orb", "wing_style": "fin", "core_style": "circle"},
	{"id": "cyan", "name": "CRYO-PULSE", "tagline": "Electric Arctic Frame", "price": 120, "rarity": "COMMON", "family": "ELEMENTAL", "body_light": Color("#c8fbff"), "body_mid": Color("#34c8ea"), "body_dark": Color("#0b6d96"), "outline": Color("#072238"), "trim": Color("#0095c7"), "visor_bg": Color("#031526"), "eye": Color("#a6ffff"), "core": Color("#00f5d4"), "flame_inner": Color("#ffffff"), "flame_outer": Color("#00f5d4"), "accent": Color("#00f0ff"), "trail_color": Color("#00f5d4"), "eye_style": "oval", "antenna_style": "fin", "wing_style": "hydro", "core_style": "diamond"},
	{"id": "purple", "name": "VOID-X", "tagline": "Quantum Violet Edition", "price": 240, "rarity": "RARE", "family": "COSMIC", "body_light": Color("#f3e0ff"), "body_mid": Color("#9f5aff"), "body_dark": Color("#4c1d95"), "outline": Color("#1c0a38"), "trim": Color("#7c3aed"), "visor_bg": Color("#120526"), "eye": Color("#ff5df0"), "core": Color("#38bdf8"), "flame_inner": Color("#ffe6ff"), "flame_outer": Color("#d946ef"), "accent": Color("#c084fc"), "trail_color": Color("#d946ef"), "eye_style": "slit", "antenna_style": "blade", "wing_style": "stealth", "core_style": "ring"},
	{"id": "golden", "name": "SOLARIS", "tagline": "Championship Alloy", "price": 450, "rarity": "EPIC", "family": "LEGENDARY", "body_light": Color("#fff5c2"), "body_mid": Color("#f5b82e"), "body_dark": Color("#9a5f06"), "outline": Color("#2b1804"), "trim": Color("#d97706"), "visor_bg": Color("#1c1104"), "eye": Color("#5ff5ff"), "core": Color("#ff70a6"), "flame_inner": Color("#fffbe0"), "flame_outer": Color("#ff9100"), "accent": Color("#ffd54f"), "trail_color": Color("#ffd166"), "eye_style": "oval", "antenna_style": "crown", "wing_style": "angel", "core_style": "star"},
	{"id": "phantom", "name": "PHANTOM-X", "tagline": "Stealth Shadow Frame", "price": 300, "rarity": "RARE", "family": "SHADOW", "body_light": Color("#4c4f6b"), "body_mid": Color("#25243d"), "body_dark": Color("#111021"), "outline": Color("#07060f"), "trim": Color("#7c3aed"), "visor_bg": Color("#080514"), "eye": Color("#b78cff"), "core": Color("#a855f7"), "flame_inner": Color("#f0e1ff"), "flame_outer": Color("#7e22ce"), "accent": Color("#a855f7"), "trail_color": Color("#9333ea"), "eye_style": "slit", "antenna_style": "blade", "wing_style": "stealth", "core_style": "diamond"},
	{"id": "neon_rush", "name": "NEON-RUSH", "tagline": "Turbo Circuit Racer", "price": 350, "rarity": "RARE", "family": "ENERGY", "body_light": Color("#ffd1f2"), "body_mid": Color("#f43f8e"), "body_dark": Color("#831843"), "outline": Color("#1f061c"), "trim": Color("#00e5ff"), "visor_bg": Color("#0b1230"), "eye": Color("#38f9ff"), "core": Color("#00e5ff"), "flame_inner": Color("#fff0fb"), "flame_outer": Color("#00e5ff"), "accent": Color("#ff5ec4"), "trail_color": Color("#ff5ec4"), "eye_style": "chevron", "antenna_style": "twin", "wing_style": "turbo", "core_style": "diamond"},
	{"id": "cyber_guard", "name": "CYBER-GUARD", "tagline": "Emerald Aegis Armor", "price": 400, "rarity": "RARE", "family": "ARMOR", "body_light": Color("#e7f0f5"), "body_mid": Color("#94a3b8"), "body_dark": Color("#334155"), "outline": Color("#0f172a"), "trim": Color("#10b981"), "visor_bg": Color("#041c16"), "eye": Color("#34d399"), "core": Color("#10b981"), "flame_inner": Color("#ecfdf5"), "flame_outer": Color("#10b981"), "accent": Color("#34d399"), "trail_color": Color("#10b981"), "eye_style": "bar", "antenna_style": "blade", "wing_style": "heavy", "core_style": "shield"},
	{"id": "plasma_core", "name": "PLASMA-CORE", "tagline": "Thermal Overdrive Unit", "price": 450, "rarity": "EPIC", "family": "ELEMENTAL", "body_light": Color("#ffe2b8"), "body_mid": Color("#f97316"), "body_dark": Color("#991b1b"), "outline": Color("#2a0905"), "trim": Color("#ef4444"), "visor_bg": Color("#1d0704"), "eye": Color("#fde047"), "core": Color("#ff4d2e"), "flame_inner": Color("#fff7c2"), "flame_outer": Color("#ff5500"), "accent": Color("#fb923c"), "trail_color": Color("#ff6b00"), "eye_style": "angry", "antenna_style": "bolt", "wing_style": "flare", "core_style": "circle"},
	{"id": "aqua_blade", "name": "AQUA-BLADE", "tagline": "Abyssal Hydro Frame", "price": 500, "rarity": "EPIC", "family": "ELEMENTAL", "body_light": Color("#c8fff9"), "body_mid": Color("#14b8a6"), "body_dark": Color("#1e3a8a"), "outline": Color("#081d38"), "trim": Color("#2dd4bf"), "visor_bg": Color("#04182b"), "eye": Color("#67e8f9"), "core": Color("#38bdf8"), "flame_inner": Color("#e0fffd"), "flame_outer": Color("#2dd4bf"), "accent": Color("#2dd4bf"), "trail_color": Color("#2dd4bf"), "eye_style": "oval", "antenna_style": "fin", "wing_style": "hydro", "core_style": "ring"},
	{"id": "golden_nova", "name": "GOLDEN-NOVA", "tagline": "Legendary Starlight Mk.II", "price": 650, "rarity": "LEGENDARY", "family": "LEGENDARY", "body_light": Color("#ffffff"), "body_mid": Color("#f6f2e2"), "body_dark": Color("#ca8a04"), "outline": Color("#3d2a05"), "trim": Color("#fbbf24"), "visor_bg": Color("#1e1608"), "eye": Color("#ffe58a"), "core": Color("#f59e0b"), "flame_inner": Color("#ffffff"), "flame_outer": Color("#fbbf24"), "accent": Color("#fde68a"), "trail_color": Color("#fde68a"), "eye_style": "star", "antenna_style": "crown", "wing_style": "angel", "core_style": "star"},
	{"id": "glitch_01", "name": "GLITCH-01", "tagline": "Corrupted Signal Entity", "price": 750, "rarity": "EPIC", "family": "ENERGY", "body_light": Color("#f5d0fe"), "body_mid": Color("#7e22ce"), "body_dark": Color("#1e1b4b"), "outline": Color("#140424"), "trim": Color("#ec4899"), "visor_bg": Color("#090418"), "eye": Color("#00f5ff"), "core": Color("#ec4899"), "flame_inner": Color("#ffcff0"), "flame_outer": Color("#d946ef"), "accent": Color("#f472b6"), "trail_color": Color("#ec4899"), "eye_style": "glitch", "antenna_style": "twin", "wing_style": "glitch", "core_style": "square"},
	{"id": "shadow_core", "name": "SHADOW-CORE", "tagline": "Apex Crimson Automaton", "price": 900, "rarity": "LEGENDARY", "family": "SHADOW", "body_light": Color("#3b3f54"), "body_mid": Color("#171923"), "body_dark": Color("#090a10"), "outline": Color("#020205"), "trim": Color("#e11d48"), "visor_bg": Color("#0c0206"), "eye": Color("#ff2e63"), "core": Color("#ff1e56"), "flame_inner": Color("#ffd6e0"), "flame_outer": Color("#e11d48"), "accent": Color("#ff2e63"), "trail_color": Color("#ff2e63"), "eye_style": "angry", "antenna_style": "horn", "wing_style": "stealth", "core_style": "ring"},
]

# Remaining 38 unique named skins completing the exact 50-skin collection!
const EXTRA_SKIN_SPECS := [
	["electro_bolt", "ELECTRO-BOLT", "High-Voltage Interceptor", 260, "RARE", "ENERGY", "#38f9ff", "#1e3a8a", "#fde047"],
	["frost_bite", "FROST-BITE", "Glacial Shard Unit", 280, "RARE", "CRYSTAL", "#7ce8ff", "#0e7490", "#e0f2fe"],
	["toxic_edge", "TOXIC-EDGE", "Acid Bio-Frame", 320, "RARE", "ARMOR", "#a3ff12", "#14532d", "#4ade80"],
	["magma_x", "MAGMA-X", "Volcanic Shell Mk.I", 340, "RARE", "ELEMENTAL", "#ff5500", "#450a0a", "#fbbf24"],
	["quantum_7", "QUANTUM-7", "Phase-Linked Chassis", 380, "RARE", "ENERGY", "#2dd4bf", "#1e1b4b", "#c084fc"],
	["dark_matter", "DARK-MATTER", "Zero-Light Stealth", 520, "EPIC", "SHADOW", "#818cf8", "#0b0618", "#c084fc"],
	["crystal_one", "CRYSTAL-ONE", "Prismatic Facet Body", 420, "RARE", "CRYSTAL", "#67e8f9", "#312e81", "#f0abfc"],
	["storm_breaker", "STORM-BREAKER", "Tempest Vanguard", 460, "EPIC", "ARMOR", "#60a5fa", "#1e293b", "#fde047"],
	["inferno_ace", "INFERNO-ACE", "Solar Thruster Pilot", 480, "EPIC", "ELEMENTAL", "#fb923c", "#7c2d12", "#ff2e63"],
	["ocean_pulse", "OCEAN-PULSE", "Deep-Sea Scout", 300, "RARE", "ELEMENTAL", "#00f5d4", "#083344", "#38bdf8"],
	["titanium_x", "TITANIUM-X", "Heavy Foundry Armor", 390, "RARE", "MECHANICAL", "#cbd5e1", "#1e293b", "#38bdf8"],
	["laser_ghost", "LASER-GHOST", "Refracted Energy Body", 560, "EPIC", "ENERGY", "#ff47c2", "#1f0633", "#00f5ff"],
	["cosmic_rider", "COSMIC-RIDER", "Starfield Navigator", 540, "EPIC", "COSMIC", "#a78bfa", "#0f172a", "#38bdf8"],
	["omega_core", "OMEGA-CORE", "Reward: Complete L200", 0, "MYTHIC", "LEGENDARY", "#fff3c4", "#2e1065", "#ff2bd6"],
	["prism_bot", "PRISM-BOT", "Spectrum Alloy Frame", 580, "EPIC", "CRYSTAL", "#f472b6", "#164e63", "#fde047"],
	["nebula_9", "NEBULA-9", "Magenta Cloud Hull", 500, "EPIC", "COSMIC", "#e879f9", "#2e1065", "#60a5fa"],
	["thunder_strike", "THUNDER-STRIKE", "Arc-Coil Striker", 460, "EPIC", "MECHANICAL", "#fde047", "#1e3a8a", "#38f9ff"],
	["arctic_fox", "ARCTIC-FOX", "Polar Recon Drone", 360, "RARE", "CRYSTAL", "#f0f9ff", "#0369a1", "#67e8f9"],
	["venom_core", "VENOM-CORE", "Emerald Hazard Core", 520, "EPIC", "SHADOW", "#84cc16", "#052e16", "#facc15"],
	["solar_flare", "SOLAR-FLARE", "Corona-Forged Unit", 600, "EPIC", "ELEMENTAL", "#fbbf24", "#7c2d12", "#ffffff"],
	["photon_x", "PHOTON-X", "Light-Speed Frame", 620, "EPIC", "ENERGY", "#e0f2fe", "#0c4a6e", "#38bdf8"],
	["cyber_phantom", "CYBER-PHANTOM", "Neon Ghost Operative", 640, "EPIC", "SHADOW", "#00ff88", "#0f172a", "#ff2bd6"],
	["eclipse_01", "ECLIPSE-01", "Corona Shadow Ring", 680, "LEGENDARY", "COSMIC", "#f59e0b", "#090612", "#c084fc"],
	["dragon_flame", "DRAGON-FLAME", "Crimson Wyrm Frame", 720, "LEGENDARY", "ELEMENTAL", "#ff3b4e", "#450a0a", "#ffd166"],
	["time_breaker", "TIME-BREAKER", "Chronos Rift Chassis", 760, "LEGENDARY", "COSMIC", "#60a5fa", "#1e1b4b", "#fde047"],
	["mecha_nova", "MECHA-NOVA", "Colossus Servo Rig", 660, "LEGENDARY", "MECHANICAL", "#94a3b8", "#0f172a", "#fb923c"],
	["void_walker", "VOID-WALKER", "Event Horizon Strider", 780, "LEGENDARY", "SHADOW", "#a855f7", "#03000a", "#ec4899"],
	["radiant_x", "RADIANT-X", "Pure Photon Armor", 740, "LEGENDARY", "ENERGY", "#fef08a", "#3f3f46", "#38bdf8"],
	["aurora_7", "AURORA-7", "Northern Lights Hull", 700, "LEGENDARY", "CRYSTAL", "#2dd4bf", "#1e1b4b", "#f472b6"],
	["hyper_drive", "HYPER-DRIVE", "Warp-Spec Prototype", 800, "LEGENDARY", "MECHANICAL", "#00e5ff", "#172554", "#ff47c2"],
	["singularity", "SINGULARITY", "Black Hole Core", 880, "MYTHIC", "COSMIC", "#c084fc", "#020008", "#ffd166"],
	["neon_legend", "NEON-LEGEND", "Reward: Clear 100 Lvls", 0, "MYTHIC", "LEGENDARY", "#00ff88", "#0c1445", "#ff2bd6"],
	["infinity_bot", "INFINITY-BOT", "Eternal Loop Core", 920, "MYTHIC", "ENERGY", "#67e8f9", "#1e1b4b", "#fde047"],
	["primal_core", "PRIMAL-CORE", "Ancient Magma Titan", 850, "LEGENDARY", "ELEMENTAL", "#ff7b00", "#270a0a", "#a3ff12"],
	["stellar_x", "STELLAR-X", "Reward: 20 Worlds Open", 0, "MYTHIC", "COSMIC", "#e0e7ff", "#1e1b4b", "#ffd166"],
	["ultra_volt", "ULTRA-VOLT", "Overcharged Capacitor", 950, "MYTHIC", "MECHANICAL", "#fde047", "#0c4a6e", "#00ff88"],
	["omega_prime", "OMEGA-PRIME", "Apex Master Edition", 1100, "MYTHIC", "ARMOR", "#ff2e63", "#090a14", "#ffd166"],
	["next_buildx", "NEXT-BUILDX-EDITION", "Studio Signature Mythic", 1250, "MYTHIC", "LEGENDARY", "#00f0ff", "#0c0f24", "#ffd166"],
]

var SKINS: Array[Dictionary] = []

const PLAYFIELD_TOP := 116.0
const PLAYFIELD_BOTTOM := 876.0
const VIEWPORT_W := 540.0
const VIEWPORT_H := 960.0

var current_level: int = 1
var current_world: int = 1
var is_daily_adventure: bool = false
var current_daily_day: int = 1
var hazard_time_scale: float = 1.0
var _is_transitioning := false
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _toast_layer: CanvasLayer
var _toast_queue: Array[Dictionary] = []
var _toast_showing := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_skins_catalog()
	_setup_fade_overlay()
	_setup_toast_layer()

func _build_skins_catalog() -> void:
	SKINS.clear()
	for s in BASE_SKINS:
		SKINS.append(s)
	for i in range(EXTRA_SKIN_SPECS.size()):
		var spec: Array = EXTRA_SKIN_SPECS[i]
		var primary := Color(str(spec[6]))
		var dark_base := Color(str(spec[7]))
		var sec := Color(str(spec[8]))
		SKINS.append({
			"id": str(spec[0]),
			"name": str(spec[1]),
			"tagline": str(spec[2]),
			"price": int(spec[3]),
			"rarity": str(spec[4]),
			"family": str(spec[5]),
			"body_light": primary.lightened(0.45),
			"body_mid": primary.lerp(dark_base, 0.32),
			"body_dark": dark_base.lerp(primary, 0.16),
			"outline": dark_base.darkened(0.55),
			"trim": sec,
			"visor_bg": dark_base.darkened(0.65),
			"eye": sec.lightened(0.20),
			"core": primary,
			"flame_inner": Color.WHITE,
			"flame_outer": sec,
			"accent": primary,
			"trail_color": primary.lerp(sec, 0.4),
			"eye_style": EYE_STYLES[(i + 1) % EYE_STYLES.size()],
			"antenna_style": ANT_STYLES[(i + 2) % ANT_STYLES.size()],
			"wing_style": WING_STYLES[(i + 3) % WING_STYLES.size()],
			"core_style": CORE_STYLES[(i + 4) % CORE_STYLES.size()],
		})

func _setup_fade_overlay() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 120
	_fade_layer.name = "TransitionLayer"
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color("#060918")
	_fade_rect.modulate.a = 0.0
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)

func _setup_toast_layer() -> void:
	_toast_layer = CanvasLayer.new()
	_toast_layer.layer = 115
	_toast_layer.name = "ToastLayer"
	add_child(_toast_layer)

func reset_hazard_time_scale() -> void:
	hazard_time_scale = 1.0

func get_hazard_time_scale() -> float:
	return hazard_time_scale

func show_toast(title: String, subtitle: String, accent: Color = Color("#00e5ff")) -> void:
	_toast_queue.append({"title": title, "subtitle": subtitle, "accent": accent})
	if not _toast_showing:
		_pop_next_toast()

func _pop_next_toast() -> void:
	if _toast_queue.is_empty():
		_toast_showing = false
		return
	_toast_showing = true
	var info: Dictionary = _toast_queue.pop_front()
	var ac: Color = info["accent"]

	var card := PanelContainer.new()
	card.position = Vector2(46, -90)
	card.size = Vector2(448, 66)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := UITheme.make_panel_style(Color(0.04, 0.07, 0.19, 0.96), ac, 18, 2, 0.45)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", style)
	_toast_layer.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	card.add_child(vb)

	var t_lbl := Label.new()
	t_lbl.text = str(info["title"])
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_lbl.add_theme_font_size_override("font_size", 15)
	t_lbl.add_theme_color_override("font_color", ac.lightened(0.22))
	vb.add_child(t_lbl)

	var s_lbl := Label.new()
	s_lbl.text = str(info["subtitle"])
	s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_lbl.add_theme_font_size_override("font_size", 12)
	s_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	vb.add_child(s_lbl)

	var target_y := 18.0 + UITheme.get_safe_top_offset() * 0.5
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(card, "position:y", target_y, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(2.0)
	tw.tween_property(card, "position:y", -96.0, 0.26).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if is_instance_valid(card):
			card.queue_free()
		_pop_next_toast()
	)

func change_scene(scene_path: String, fade_duration: float = 0.20, tint_color: Color = Color("#060918")) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	hazard_time_scale = 1.0
	AudioManager.set_thrust_active(false)
	_fade_rect.color = tint_color
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_fade_rect, "modulate:a", 1.0, fade_duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await tw.finished

	get_tree().paused = false
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("GameManager: Failed to change scene to %s (err %d)" % [scene_path, err])

	await get_tree().process_frame
	await get_tree().process_frame

	var tw2 := create_tween()
	tw2.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw2.tween_property(_fade_rect, "modulate:a", 0.0, fade_duration * 1.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await tw2.finished

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false

func start_level(level_num: int) -> void:
	is_daily_adventure = false
	current_level = clampi(level_num, 1, LevelManager.get_level_count())
	current_world = WorldThemes.get_world_id(current_level)
	hazard_time_scale = 1.0
	var theme := WorldThemes.get_theme(current_level)
	var sel_env := SaveManager.get_selected_environment()
	if sel_env != "campaign_default" and EnvironmentCatalog != null:
		theme = EnvironmentCatalog.build_theme_override(sel_env, theme)
	AudioManager.play_sfx("transition", 0.02, 0.55)
	AudioManager.set_world_music_pitch(current_level)
	change_scene("res://scenes/game.tscn", 0.20, theme["transition"])

func start_daily_adventure(day_num: int = -1) -> void:
	is_daily_adventure = true
	current_daily_day = clampi(day_num if day_num > 0 else DailyAdventureManager.get_today_day_number(), 1, 365)
	hazard_time_scale = 1.0
	var meta := DailyAdventureLayouts.get_level_meta(current_daily_day)
	var theme := EnvironmentCatalog.build_theme_override(str(meta["env_id"]), WorldThemes.get_theme(1))
	AudioManager.play_sfx("transition", 0.02, 0.55)
	AudioManager.set_world_music_pitch(clampi(int(meta["difficulty_group"]) * 3, 1, 20))
	change_scene("res://scenes/game.tscn", 0.20, theme["transition"])

func restart_level() -> void:
	hazard_time_scale = 1.0
	if is_daily_adventure:
		start_daily_adventure(current_daily_day)
		return
	var theme := WorldThemes.get_theme(current_level)
	var sel_env := SaveManager.get_selected_environment()
	if sel_env != "campaign_default" and EnvironmentCatalog != null:
		theme = EnvironmentCatalog.build_theme_override(sel_env, theme)
	AudioManager.set_world_music_pitch(current_level)
	change_scene("res://scenes/game.tscn", 0.14, theme["transition"])

func go_to_main_menu() -> void:
	is_daily_adventure = false
	hazard_time_scale = 1.0
	AudioManager.set_world_music_pitch(1)
	change_scene("res://scenes/main_menu.tscn", 0.20)

func go_to_level_select() -> void:
	is_daily_adventure = false
	hazard_time_scale = 1.0
	AudioManager.set_world_music_pitch(1)
	change_scene("res://scenes/level_select.tscn", 0.18)

func get_skin_data(skin_id: String = "") -> Dictionary:
	if SKINS.is_empty():
		_build_skins_catalog()
	var target := skin_id if not skin_id.is_empty() else SaveManager.get_selected_skin()
	for s in SKINS:
		if str(s["id"]) == target:
			return s
	return SKINS[0]

func get_all_skins() -> Array:
	if SKINS.is_empty():
		_build_skins_catalog()
	return SKINS

func get_rarity_color(rarity: String) -> Color:
	return RARITY_COLORS.get(rarity, UITheme.CYAN)
