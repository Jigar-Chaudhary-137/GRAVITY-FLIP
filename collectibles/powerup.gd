class_name PowerUpItem
extends Area2D

## Optional balanced power-up collectible (Energy Shield, Coin Magnet, Time Warp).
## Lightweight procedural vector icon, radial burst particles, duplicate-proof pickup.

signal collected(kind: String)

enum Type { SHIELD, MAGNET, TIME_WARP }

@export var power_type: Type = Type.SHIELD

static var _shared_dot_tex: GradientTexture2D

var _is_collected: bool = false
var _time: float = 0.0
var _base_y: float = 0.0
var _burst: CPUParticles2D

static func kind_to_string(t: Type) -> String:
	match t:
		Type.SHIELD:
			return "shield"
		Type.MAGNET:
			return "magnet"
		Type.TIME_WARP:
			return "time_warp"
	return "shield"

static func string_to_kind(k: String) -> Type:
	match k:
		"magnet":
			return Type.MAGNET
		"time_warp":
			return Type.TIME_WARP
		_:
			return Type.SHIELD

static func get_accent_color(k: String) -> Color:
	match k:
		"shield":
			return Color("#00e5ff")
		"magnet":
			return Color("#ff5ec4")
		"time_warp":
			return Color("#c084fc")
	return Color("#00e5ff")

static func get_display_name(k: String) -> String:
	match k:
		"shield":
			return "SHIELD"
		"magnet":
			return "MAGNET"
		"time_warp":
			return "TIME WARP"
	return "BOOST"

func configure(kind: String) -> void:
	power_type = string_to_kind(kind)
	if _burst != null:
		_burst.color = get_accent_color(kind)
	queue_redraw()

func get_kind_string() -> String:
	return kind_to_string(power_type)

func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	_base_y = position.y
	_time = position.x * 0.013

	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 24.0
	cs.shape = c
	add_child(cs)

	_burst = CPUParticles2D.new()
	_burst.emitting = false
	_burst.one_shot = true
	_burst.explosiveness = 0.96
	_burst.amount = 14
	_burst.lifetime = 0.45
	_burst.spread = 180.0
	_burst.gravity = Vector2.ZERO
	_burst.initial_velocity_min = 65.0
	_burst.initial_velocity_max = 175.0
	if _shared_dot_tex == null:
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		grad.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
		_shared_dot_tex = GradientTexture2D.new()
		_shared_dot_tex.gradient = grad
		_shared_dot_tex.fill = GradientTexture2D.FILL_RADIAL
		_shared_dot_tex.fill_from = Vector2(0.5, 0.5)
		_shared_dot_tex.fill_to = Vector2(1.0, 0.5)
		_shared_dot_tex.width = 22
		_shared_dot_tex.height = 22
	_burst.texture = _shared_dot_tex
	_burst.scale_amount_min = 0.40
	_burst.scale_amount_max = 0.85
	_burst.color = get_accent_color(get_kind_string())
	add_child(_burst)

	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if _is_collected:
		return
	_time += delta
	position.y = _base_y + sin(_time * 3.1) * 5.5
	queue_redraw()

func _draw() -> void:
	if _is_collected:
		return
	var k := get_kind_string()
	var col := get_accent_color(k)
	var pulse := 0.85 + 0.15 * sin(_time * 5.2)

	# Outer rotating halo aura
	draw_circle(Vector2.ZERO, 24.0 * pulse, Color(col.r, col.g, col.b, 0.14))
	draw_arc(Vector2.ZERO, 19.5, _time * 1.8, _time * 1.8 + PI * 1.35, 22, Color(col.r, col.g, col.b, 0.72), 2.2, true)
	draw_arc(Vector2.ZERO, 19.5, _time * 1.8 + PI, _time * 1.8 + PI + 1.0, 10, Color(1, 1, 1, 0.55), 1.6, true)

	# Translucent gem core plate
	draw_circle(Vector2.ZERO, 15.5, Color(0.05, 0.08, 0.20, 0.90))
	draw_arc(Vector2.ZERO, 15.5, 0.0, TAU, 24, col, 2.0, true)

	match power_type:
		Type.SHIELD:
			var pts := PackedVector2Array([
				Vector2(0.0, -9.2),
				Vector2(7.6, -5.2),
				Vector2(6.4, 2.8),
				Vector2(0.0, 9.2),
				Vector2(-6.4, 2.8),
				Vector2(-7.6, -5.2),
			])
			draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.30))
			var closed := pts.duplicate()
			closed.append(pts[0])
			draw_polyline(closed, Color("#dffcff"), 2.1, true)
			draw_circle(Vector2(0.0, -0.5), 2.6, Color("#00e5ff"))
		Type.MAGNET:
			# Crisp U-magnet icon
			draw_arc(Vector2(0.0, 1.5), 5.8, 0.0, PI, 14, col, 3.8, true)
			draw_line(Vector2(-5.8, -6.5), Vector2(-5.8, 1.5), col, 3.8, true)
			draw_line(Vector2(5.8, -6.5), Vector2(5.8, 1.5), col, 3.8, true)
			# Bright metallic poles
			draw_line(Vector2(-5.8, -7.2), Vector2(-5.8, -4.0), Color("#ffd166"), 4.2, true)
			draw_line(Vector2(5.8, -7.2), Vector2(5.8, -4.0), Color("#ffd166"), 4.2, true)
		Type.TIME_WARP:
			# Sleek hourglass / clock glyph
			var top_tri := PackedVector2Array([Vector2(-6.2, -7.5), Vector2(6.2, -7.5), Vector2(0.0, 0.0)])
			var bot_tri := PackedVector2Array([Vector2(-6.2, 7.5), Vector2(6.2, 7.5), Vector2(0.0, 0.0)])
			draw_colored_polygon(top_tri, Color(col.r, col.g, col.b, 0.55))
			draw_colored_polygon(bot_tri, Color("#ffd166").lerp(col, 0.35))
			draw_line(Vector2(-7.0, -7.5), Vector2(7.0, -7.5), Color("#f5ebff"), 2.2, true)
			draw_line(Vector2(-7.0, 7.5), Vector2(7.0, 7.5), Color("#f5ebff"), 2.2, true)
			draw_line(Vector2(-6.2, -7.5), Vector2(6.2, 7.5), Color("#f5ebff"), 1.6, true)
			draw_line(Vector2(6.2, -7.5), Vector2(-6.2, 7.5), Color("#f5ebff"), 1.6, true)

func _on_body_entered(body: Node2D) -> void:
	if _is_collected:
		return
	if body is PlayerController:
		_collect()

func _collect() -> void:
	_is_collected = true
	set_deferred("monitoring", false)
	_burst.restart()
	_burst.emitting = true
	queue_redraw()
	collected.emit(get_kind_string())
	await get_tree().create_timer(0.48).timeout
	queue_free()
