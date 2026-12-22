class_name FunBackdrop
extends Control

## Lightweight playful sky backdrop for GRAVITY FLIP's kid-friendly arcade UI.
## Draws a cheerful sky gradient, drifting puffy clouds, twinkling stars, and soft bubbles.
## Zero shaders or heavy textures — ultra-smooth on Intel UHD & low-end Android.

@export var top_color: Color = Color("#24B8FF")
@export var mid_color: Color = Color("#4687FF")
@export var bot_color: Color = Color("#6C5CE7")
@export var cloud_alpha: float = 0.24
@export var show_bubbles: bool = true
@export var respect_menu_theme: bool = false

var _t: float = 0.0
var _clouds: Array[Dictionary] = []
var _stars: Array[Dictionary] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_init_props()
	if respect_menu_theme:
		apply_equipped_menu_theme()

func apply_equipped_menu_theme() -> void:
	if CosmeticCatalog != null:
		var pal := CosmeticCatalog.get_menu_theme_palette()
		set_palette(pal["top"], pal["mid"], pal["bot"])

func _init_props() -> void:
	_clouds = [
		{"x": 0.14, "y": 0.14, "s": 1.05, "spd": 0.012},
		{"x": 0.82, "y": 0.22, "s": 0.88, "spd": 0.009},
		{"x": 0.30, "y": 0.56, "s": 1.15, "spd": 0.007},
		{"x": 0.78, "y": 0.78, "s": 0.96, "spd": 0.010},
		{"x": 0.18, "y": 0.88, "s": 0.75, "spd": 0.013},
	]
	_stars = [
		{"x": 0.09, "y": 0.09, "r": 5.5, "p": 0.2},
		{"x": 0.88, "y": 0.11, "r": 7.0, "p": 1.4},
		{"x": 0.24, "y": 0.28, "r": 4.5, "p": 2.1},
		{"x": 0.76, "y": 0.34, "r": 5.0, "p": 3.0},
		{"x": 0.12, "y": 0.48, "r": 6.0, "p": 4.2},
		{"x": 0.91, "y": 0.54, "r": 4.5, "p": 0.9},
		{"x": 0.20, "y": 0.72, "r": 5.5, "p": 1.9},
		{"x": 0.84, "y": 0.68, "r": 6.5, "p": 2.8},
		{"x": 0.52, "y": 0.06, "r": 4.5, "p": 3.6},
	]

func set_palette(t: Color, m: Color, b: Color) -> void:
	top_color = t
	mid_color = m
	bot_color = b
	queue_redraw()

func _process(delta: float) -> void:
	if bool(SaveManager.data.get("reduced_motion", false)):
		return
	_t += delta
	queue_redraw()

func _draw() -> void:
	var w := size.x if size.x > 10.0 else 540.0
	var h := size.y if size.y > 10.0 else 960.0

	# Smooth banded sky gradient (fast & crisp on GL Compatibility)
	var bands := 14
	for i in range(bands):
		var f0 := float(i) / float(bands)
		var f1 := float(i + 1) / float(bands)
		var col := top_color.lerp(mid_color, f0 * 2.0) if f0 < 0.5 else mid_color.lerp(bot_color, (f0 - 0.5) * 2.0)
		draw_rect(Rect2(0.0, h * f0, w, h * (f1 - f0) + 1.5), col)

	# Subtle playful polka-dot sky sparkles / bubbles
	if show_bubbles:
		for i in range(7):
			var bx := fposmod(float(i * 97 + 42) + sin(_t * 0.4 + float(i)) * 12.0, w)
			var by := fposmod(float(i * 151 + 80) - _t * (8.0 + float(i % 3) * 3.5), h)
			var br := 10.0 + float(i % 4) * 7.0
			draw_circle(Vector2(bx, by), br, Color(1, 1, 1, 0.065))
			draw_arc(Vector2(bx, by), br, 0.0, TAU, 16, Color(1, 1, 1, 0.12), 1.5, true)

	# Fluffy seamless cartoon clouds (single StyleBoxFlat pill per cloud — zero overlap seams!)
	var cloud_sb := StyleBoxFlat.new()
	cloud_sb.bg_color = Color(1.0, 1.0, 1.0, cloud_alpha * 0.78)
	cloud_sb.set_corner_radius_all(36)
	for cl in _clouds:
		var cx := fposmod(float(cl["x"]) + _t * float(cl["spd"]), 1.32) - 0.16
		var pos := Vector2(cx * w, float(cl["y"]) * h)
		var s := float(cl["s"])
		draw_style_box(cloud_sb, Rect2(pos.x - 46 * s, pos.y - 14 * s, 92 * s, 28 * s))
		draw_style_box(cloud_sb, Rect2(pos.x - 24 * s, pos.y - 30 * s, 48 * s, 26 * s))

	# Twinkling sunshine stars
	for st in _stars:
		var pulse := 0.72 + 0.28 * sin(_t * 2.4 + float(st["p"]))
		var r := float(st["r"]) * pulse
		var sp := Vector2(float(st["x"]) * w, float(st["y"]) * h)
		draw_colored_polygon(PackedVector2Array([
			sp + Vector2(0, -r * 1.45),
			sp + Vector2(r * 0.42, -r * 0.42),
			sp + Vector2(r * 1.45, 0),
			sp + Vector2(r * 0.42, r * 0.42),
			sp + Vector2(0, r * 1.45),
			sp + Vector2(-r * 0.42, r * 0.42),
			sp + Vector2(-r * 1.45, 0),
			sp + Vector2(-r * 0.42, -r * 0.42),
		]), Color(1.0, 0.96, 0.65, 0.55 * pulse + 0.20))

	# Friendly curved hill silhouette at the very bottom for ground depth
	draw_circle(Vector2(w * 0.2, h + 165.0), 260.0, Color(0.11, 0.15, 0.36, 0.22))
	draw_circle(Vector2(w * 0.85, h + 185.0), 275.0, Color(0.11, 0.15, 0.36, 0.24))
