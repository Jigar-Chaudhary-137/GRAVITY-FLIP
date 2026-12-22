class_name CollectibleCoin
extends Area2D

## Energy Coin collectible with gentle bob, glint animation, and duplicate-proof pickup.

signal collected(value: int)

@export var value: int = 1

static var _shared_dot_tex: GradientTexture2D

var _is_collected: bool = false
var _time: float = 0.0
var _base_y: float = 0.0
var _burst: CPUParticles2D
var _is_magnetized: bool = false

func is_collected() -> bool:
	return _is_collected

func attract_toward(target_pos: Vector2, delta: float, speed: float = 490.0) -> void:
	if _is_collected:
		return
	_is_magnetized = true
	var to_target := target_pos - global_position
	var dist := to_target.length()
	if dist <= 18.0:
		_collect_internal()
		return
	var step := minf(dist, speed * delta)
	global_position += to_target.normalized() * step
	_base_y = position.y

func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	_base_y = position.y
	_time = position.x * 0.015

	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 20.0
	cs.shape = c
	add_child(cs)

	_burst = CPUParticles2D.new()
	_burst.emitting = false
	_burst.one_shot = true
	_burst.explosiveness = 0.95
	_burst.amount = 10
	_burst.lifetime = 0.38
	_burst.spread = 180.0
	_burst.gravity = Vector2(0, 80)
	_burst.initial_velocity_min = 55.0
	_burst.initial_velocity_max = 135.0
	if _shared_dot_tex == null:
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
		grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		_shared_dot_tex = GradientTexture2D.new()
		_shared_dot_tex.gradient = grad
		_shared_dot_tex.fill = GradientTexture2D.FILL_RADIAL
		_shared_dot_tex.fill_from = Vector2(0.5, 0.5)
		_shared_dot_tex.fill_to = Vector2(1.0, 0.5)
		_shared_dot_tex.width = 20
		_shared_dot_tex.height = 20
	_burst.texture = _shared_dot_tex
	_burst.scale_amount_min = 0.35
	_burst.scale_amount_max = 0.72
	_burst.color = Color("#ffd166")
	add_child(_burst)

	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if _is_collected:
		return
	_time += delta
	if not _is_magnetized:
		position.y = _base_y + sin(_time * 3.8) * 4.2
	queue_redraw()

func _draw() -> void:
	if _is_collected:
		return
	var spin_w := 0.55 + 0.45 * absf(cos(_time * 2.8))
	var r := 11.5

	# Soft warm glow
	draw_circle(Vector2.ZERO, 17.5, Color(1.0, 0.82, 0.30, 0.14))

	# Outer coin ellipse
	_draw_ellipse(Vector2.ZERO, r * spin_w, r, Color("#d98a00"))
	_draw_ellipse(Vector2.ZERO, (r - 1.8) * spin_w, r - 1.8, Color("#ffd166"))
	_draw_ellipse(Vector2.ZERO, (r - 4.6) * spin_w, r - 4.6, Color("#fff3b0"))

	# Center neon diamond energy emblem
	if spin_w > 0.65:
		var d := PackedVector2Array([
			Vector2(0, -4.6),
			Vector2(3.4 * spin_w, 0),
			Vector2(0, 4.6),
			Vector2(-3.4 * spin_w, 0),
		])
		draw_colored_polygon(d, Color("#00c4f0"))

func _draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(14):
		var a := TAU * float(i) / 14.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)

func _on_body_entered(body: Node2D) -> void:
	if _is_collected:
		return
	if body is PlayerController:
		_collect_internal()

func _collect_internal() -> void:
	if _is_collected:
		return
	_is_collected = true
	set_deferred("monitoring", false)
	AudioManager.play_sfx("coin", 0.06, 0.72)
	_burst.restart()
	_burst.emitting = true
	queue_redraw()
	collected.emit(value)
	await get_tree().create_timer(0.45).timeout
	queue_free()
