class_name MovingWall
extends AnimatableBody2D

## Moving neon wall obstacle that patrols smoothly between start and end positions.
## Draws a subtle dashed track line so motion is always predictable and fair.

@export var wall_size: Vector2 = Vector2(46.0, 150.0)
@export var move_offset: Vector2 = Vector2(0.0, 180.0)
@export var move_speed: float = 1.6 # radians per second for smooth sine patrol
@export var phase_offset: float = 0.0
@export var accent_color: Color = Color("#f43f8e")

var _origin: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _col_shape: CollisionShape2D
var _hazard_area: Area2D
var _hazard_shape: CollisionShape2D
var _body_col: Color = Color("#1e1036")
var _inner_col: Color = Color("#2a164a")

func apply_theme(theme: Dictionary) -> void:
	accent_color = theme.get("hazard", accent_color)
	_body_col = theme.get("hazard_base", _body_col)
	_inner_col = theme.get("block_mid", _inner_col)
	queue_redraw()

func _ready() -> void:
	collision_layer = 1 # World
	collision_mask = 2
	sync_to_physics = false
	_origin = position
	_time = phase_offset
	_rebuild_collision()

func configure(sz: Vector2, offset: Vector2, speed: float = 1.6, phase: float = 0.0) -> void:
	wall_size = sz
	move_offset = offset
	move_speed = speed
	phase_offset = phase
	_origin = position
	_time = phase_offset
	if is_inside_tree():
		_rebuild_collision()
	queue_redraw()

func _rebuild_collision() -> void:
	if _col_shape == null:
		_col_shape = CollisionShape2D.new()
		add_child(_col_shape)
	var rect := RectangleShape2D.new()
	rect.size = wall_size
	_col_shape.shape = rect

	if _hazard_area == null:
		_hazard_area = Area2D.new()
		_hazard_area.collision_layer = 4
		_hazard_area.collision_mask = 2
		_hazard_area.body_entered.connect(_on_hazard_entered)
		add_child(_hazard_area)
		_hazard_shape = CollisionShape2D.new()
		_hazard_area.add_child(_hazard_shape)
	var hrect := RectangleShape2D.new()
	hrect.size = wall_size + Vector2(-4.0, -6.0)
	_hazard_shape.shape = hrect

func _physics_process(delta: float) -> void:
	var dt := delta * GameManager.get_hazard_time_scale()
	_time += dt * move_speed
	var t := 0.5 + 0.5 * sin(_time)
	position = _origin + move_offset * t
	queue_redraw()

func _draw() -> void:
	# Track rail showing full patrol path in local coords
	var local_a := _origin - position
	var local_b := (_origin + move_offset) - position
	draw_line(local_a, local_b, Color(accent_color.r, accent_color.g, accent_color.b, 0.22), 2.0)
	draw_circle(local_a, 4.5, Color(accent_color.r, accent_color.g, accent_color.b, 0.35))
	draw_circle(local_b, 4.5, Color(accent_color.r, accent_color.g, accent_color.b, 0.35))

	var half := wall_size * 0.5
	var r := Rect2(-half, wall_size)

	# Outer warning aura
	var warp_on := GameManager.get_hazard_time_scale() < 0.99
	var frame_col := accent_color.lerp(Color("#c084fc"), 0.55) if warp_on else accent_color
	draw_rect(r.grow(5.0), Color(frame_col.r, frame_col.g, frame_col.b, 0.18 if warp_on else 0.14))
	# Body fill
	draw_rect(r, _body_col)
	# Subtle beveled inner plate
	draw_rect(r.grow(-5.0), _inner_col)

	# Hazard chevron stripes
	var stripe_step := 22.0
	var y := -half.y + 10.0
	while y < half.y - 8.0:
		draw_line(Vector2(-half.x + 8.0, y), Vector2(half.x - 8.0, y + 8.0), Color(frame_col.r, frame_col.g, frame_col.b, 0.32), 2.5)
		y += stripe_step

	# Glowing border frame
	draw_rect(r, frame_col, false, 2.8)
	draw_rect(r.grow(-2.0), Color(1.0, 0.78, 0.88, 0.55), false, 1.0)

	# Center directional indicator core
	draw_circle(Vector2.ZERO, 7.0, Color("#120926"))
	draw_circle(Vector2.ZERO, 4.2, accent_color)
	draw_circle(Vector2.ZERO, 1.8, Color.WHITE)

func _on_hazard_entered(body: Node2D) -> void:
	if body is PlayerController:
		(body as PlayerController).kill()
