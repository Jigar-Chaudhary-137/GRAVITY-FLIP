extends Node

## Central state manager, skin catalog, and smooth fade scene transition controller.

const SKINS := [
	{
		"id": "default",
		"name": "NOVA-01",
		"tagline": "Next BuildX Classic",
		"price": 0,
		"body_light": Color("#eef7ff"),
		"body_mid": Color("#b4cde6"),
		"body_dark": Color("#5d769b"),
		"outline": Color("#14213d"),
		"trim": Color("#385682"),
		"visor_bg": Color("#09152e"),
		"eye": Color("#00f0ff"),
		"core": Color("#a855f7"),
		"flame_inner": Color("#e0ffff"),
		"flame_outer": Color("#00d4ff"),
		"accent": Color("#00e5ff"),
	},
	{
		"id": "cyan",
		"name": "CRYO-PULSE",
		"tagline": "Electric Arctic Frame",
		"price": 120,
		"body_light": Color("#c8fbff"),
		"body_mid": Color("#34c8ea"),
		"body_dark": Color("#0b6d96"),
		"outline": Color("#072238"),
		"trim": Color("#0095c7"),
		"visor_bg": Color("#031526"),
		"eye": Color("#a6ffff"),
		"core": Color("#00f5d4"),
		"flame_inner": Color("#ffffff"),
		"flame_outer": Color("#00f5d4"),
		"accent": Color("#00f0ff"),
	},
	{
		"id": "purple",
		"name": "VOID-X",
		"tagline": "Quantum Violet Edition",
		"price": 240,
		"body_light": Color("#f3e0ff"),
		"body_mid": Color("#9f5aff"),
		"body_dark": Color("#4c1d95"),
		"outline": Color("#1c0a38"),
		"trim": Color("#7c3aed"),
		"visor_bg": Color("#120526"),
		"eye": Color("#ff5df0"),
		"core": Color("#38bdf8"),
		"flame_inner": Color("#ffe6ff"),
		"flame_outer": Color("#d946ef"),
		"accent": Color("#c084fc"),
	},
	{
		"id": "golden",
		"name": "SOLARIS",
		"tagline": "Championship Alloy",
		"price": 450,
		"body_light": Color("#fff5c2"),
		"body_mid": Color("#f5b82e"),
		"body_dark": Color("#9a5f06"),
		"outline": Color("#2b1804"),
		"trim": Color("#d97706"),
		"visor_bg": Color("#1c1104"),
		"eye": Color("#5ff5ff"),
		"core": Color("#ff70a6"),
		"flame_inner": Color("#fffbe0"),
		"flame_outer": Color("#ff9100"),
		"accent": Color("#ffd54f"),
	},
]

const PLAYFIELD_TOP := 116.0
const PLAYFIELD_BOTTOM := 876.0
const VIEWPORT_W := 540.0
const VIEWPORT_H := 960.0

var current_level: int = 1
var current_world: int = 1
var _is_transitioning := false
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_fade_overlay()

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

func change_scene(scene_path: String, fade_duration: float = 0.22, tint_color: Color = Color("#060918")) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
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
	current_level = clampi(level_num, 1, LevelManager.get_level_count())
	var theme := WorldThemes.get_theme(current_level)
	AudioManager.play_sfx("transition", 0.02, 0.55)
	change_scene("res://scenes/game.tscn", 0.22, theme["transition"])

func restart_level() -> void:
	var theme := WorldThemes.get_theme(current_level)
	change_scene("res://scenes/game.tscn", 0.14, theme["transition"])

func go_to_main_menu() -> void:
	change_scene("res://scenes/main_menu.tscn", 0.22)

func go_to_level_select() -> void:
	change_scene("res://scenes/level_select.tscn", 0.2)

func get_skin_data(skin_id: String = "") -> Dictionary:
	var target := skin_id if not skin_id.is_empty() else SaveManager.get_selected_skin()
	for s in SKINS:
		if str(s["id"]) == target:
			return s
	return SKINS[0]

func get_all_skins() -> Array:
	return SKINS
