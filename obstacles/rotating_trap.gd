class_name RotatingTrap
extends Area2D

## Rotating electric hazard trap with armored central hub and crackling energy blades.
## Collision rotates accurately with the visual blades.

@export var blade_length: float = 88.0
@export var blade_count: int = 2
@export var spin_speed: float = 2.1 # rad/s
@export var phase_offset: float = 0.0

var _time: float = 0.0
var _angle: float = 0.0
var _shapes: Array[CollisionShape2D] = []
var _haz_col: Color = Color("#ff2e63")
var _spark_col: Color = Color("#ffdf8e")
var _hub_bg: Color = Color("#151c3b")

func apply_theme(theme: Dictionary) -> void:
	_haz_col = theme.get("hazard", _haz_col)
	_spark_col = theme.get("hazard_core", _spark_col)
	_hub_bg = theme.get("block_dark", _hub_bg)
	queue_redraw()

func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	_angle = phase_offset
	_rebuild_collision()

func configure(b_len: float = 88.0, count: int = 2, speed: float = 2.1, phase: float = 0.0) -> void:
	blade_length = b_len
	blade_count = clampi(count, 2, 4)
	spin_speed = speed
	phase_offset = phase
	_angle = phase_offset
	if is_inside_tree():
		_rebuild_collision()
	queue_redraw()

func _rebuild_collision() -> void:
	for s in _shapes:
		if is_instance_valid(s):
			s.queue_free()
	_shapes.clear()

	# Center hub collision
	var hub := CollisionShape2D.new()
	var hc := CircleShape2D.new()
	hc.radius = 14.0
	hub.shape = hc
	add_child(hub)
	_shapes.append(hub)

	# One capsule per opposing pair or per blade
	var arms := 2 if blade_count == 4 else (1 if blade_count == 2 else blade_count)
	for i in range(arms):
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		if blade_count == 2 or blade_count == 4:
			rect.size = Vector2((blade_length - 10.0) * 2.0, 12.0)
			cs.rotation = float(i) * (PI * 0.5)
		else:
			rect.size = Vector2(blade_length - 10.0, 12.0)
			var a := TAU * float(i) / float(blade_count)
			cs.position = Vector2(cos(a), sin(a)) * (blade_length * 0.5)
			cs.rotation = a
		cs.shape = rect
		add_child(cs)
		_shapes.append(cs)

func _process(delta: float) -> void:
	var dt := delta * GameManager.get_hazard_time_scale()
	_time += dt
	_angle += spin_speed * dt
	rotation = _angle
	queue_redraw()

func _draw() -> void:
	var pulse := 0.8 + 0.2 * sin(_time * 16.0)
	var warp_on := GameManager.get_hazard_time_scale() < 0.99
	var draw_haz := _haz_col.lerp(Color("#c084fc"), 0.50) if warp_on else _haz_col
	# Subtle danger ring preview
	draw_arc(Vector2.ZERO, blade_length, 0.0, TAU, 48, Color(draw_haz.r, draw_haz.g, draw_haz.b, 0.22 if warp_on else 0.16), 1.5, true)

	for i in range(blade_count):
		var a := TAU * float(i) / float(blade_count)
		var dir := Vector2(cos(a), sin(a))
		var tip := dir * blade_length
		var base := dir * 14.0
		var perp := Vector2(-dir.y, dir.x)

		# Outer electric glow
		draw_line(base, tip, Color(_haz_col.r, _haz_col.g, _haz_col.b, 0.26 * pulse), 22.0)
		draw_line(base, tip, Color(_haz_col.r, _haz_col.g, _haz_col.b, 0.65 * pulse), 11.0)
		# Crisp electric core
		draw_line(base, tip, Color(1.0, 0.94, 0.96, 0.95), 3.6)

		# Jagged electric arc along blade
		var arc_pts := PackedVector2Array()
		var segs := 5
		for s in range(segs + 1):
			var p := float(s) / float(segs)
			var jag := 0.0
			if s > 0 and s < segs:
				jag = sin(_time * 36.0 + float(i * 5 + s * 3)) * 5.5
			arc_pts.append(base.lerp(tip, p) + perp * jag)
		draw_polyline(arc_pts, _spark_col, 1.6, true)

		# Tip node cap
		draw_circle(tip, 7.5, _haz_col)
		draw_circle(tip, 3.5, Color(1.0, 0.95, 1.0))

	# Central armored hub
	draw_circle(Vector2.ZERO, 20.0, Color(_haz_col.r, _haz_col.g, _haz_col.b, 0.24 * pulse))
	draw_circle(Vector2.ZERO, 16.5, _hub_bg)
	draw_arc(Vector2.ZERO, 16.5, 0.0, TAU, 24, _haz_col, 2.6, true)
	draw_circle(Vector2.ZERO, 8.0, _haz_col.darkened(0.55))
	draw_circle(Vector2.ZERO, 5.2, _spark_col)
	draw_circle(Vector2(-1.6, -1.6), 1.8, Color.WHITE)

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		(body as PlayerController).kill()
