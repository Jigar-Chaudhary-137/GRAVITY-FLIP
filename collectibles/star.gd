class_name CollectibleStar
extends Area2D

## Signature level Star collectible (3 per level).
## Saves index (0, 1, 2) so players can track which stars they have earned.

signal collected(star_index: int)

@export var star_index: int = 0
@export var already_owned: bool = false

static var _shared_dot_tex: GradientTexture2D

var _is_collected: bool = false
var _time: float = 0.0
var _base_y: float = 0.0
var _burst: CPUParticles2D

func _ready() -> void:
	collision_layer = 8 # Collectible
	collision_mask = 2  # Player
	_base_y = position.y
	_time = float(star_index) * 1.1

	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 26.0 # Generous arcade pickup radius
	cs.shape = c
	add_child(cs)

	_burst = CPUParticles2D.new()
	_burst.emitting = false
	_burst.one_shot = true
	_burst.explosiveness = 0.95
	_burst.amount = 18
	_burst.lifetime = 0.55
	_burst.spread = 180.0
	_burst.gravity = Vector2(0, 60)
	_burst.initial_velocity_min = 90.0
	_burst.initial_velocity_max = 210.0
	if _shared_dot_tex == null:
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		_shared_dot_tex = GradientTexture2D.new()
		_shared_dot_tex.gradient = grad
		_shared_dot_tex.fill = GradientTexture2D.FILL_RADIAL
		_shared_dot_tex.fill_from = Vector2(0.5, 0.5)
		_shared_dot_tex.fill_to = Vector2(1.0, 0.5)
		_shared_dot_tex.width = 24
		_shared_dot_tex.height = 24
	_burst.texture = _shared_dot_tex
	_burst.scale_amount_min = 0.45
	_burst.scale_amount_max = 0.95
	_burst.color = Color("#ffe58a")
	add_child(_burst)

	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if _is_collected:
		return
	_time += delta
	position.y = _base_y + sin(_time * 3.0) * 6.5
	queue_redraw()

func _draw() -> void:
	if _is_collected:
		return
	var pulse := 0.92 + 0.08 * sin(_time * 5.2)
	var spin_scale_x := 0.86 + 0.14 * cos(_time * 2.4)

	# Outer golden glow halo
	draw_circle(Vector2.ZERO, 30.0 * pulse, Color(1.0, 0.84, 0.30, 0.12))
	draw_circle(Vector2.ZERO, 20.0 * pulse, Color(1.0, 0.88, 0.42, 0.22))

	# Subtle rotating orbital ring
	draw_arc(Vector2.ZERO, 23.0, _time * 1.8, _time * 1.8 + 1.4, 14, Color(1.0, 0.92, 0.55, 0.5), 1.8, true)
	draw_arc(Vector2.ZERO, 23.0, _time * 1.8 + PI, _time * 1.8 + PI + 1.4, 14, Color(0.0, 0.92, 1.0, 0.45), 1.8, true)

	# Outer gold star polygon
	var outer_r := 18.0 * pulse
	var inner_r := 8.2 * pulse
	var pts := PackedVector2Array()
	for i in range(10):
		var a := -PI * 0.5 + float(i) * PI / 5.0
		var r := outer_r if i % 2 == 0 else inner_r
		pts.append(Vector2(cos(a) * r * spin_scale_x, sin(a) * r))
	draw_colored_polygon(pts, Color("#ffb703") if not already_owned else Color("#8ee8ff"))

	# Bright inner highlight facet
	var in_pts := PackedVector2Array()
	for i in range(10):
		var a := -PI * 0.5 + float(i) * PI / 5.0
		var r := (outer_r * 0.64) if i % 2 == 0 else (inner_r * 0.64)
		in_pts.append(Vector2(cos(a) * r * spin_scale_x, sin(a) * r))
	draw_colored_polygon(in_pts, Color("#fff3b0") if not already_owned else Color("#e0fbff"))

	pts.append(pts[0])
	draw_polyline(pts, Color("#ffffff"), 1.6, true)

	# Tiny center sparkle
	draw_circle(Vector2(-2.0, -2.5), 2.4, Color(1, 1, 1, 0.9))

func _on_body_entered(body: Node2D) -> void:
	if _is_collected:
		return
	if body is PlayerController:
		_is_collected = true
		set_deferred("monitoring", false)
		AudioManager.play_sfx("star", 0.02, 0.92)
		AudioManager.vibrate(30)
		_burst.restart()
		_burst.emitting = true
		queue_redraw()
		collected.emit(star_index)
		await get_tree().create_timer(0.6).timeout
		queue_free()
