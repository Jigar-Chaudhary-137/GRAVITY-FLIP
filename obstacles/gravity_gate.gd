class_name GravityGate
extends Area2D

## Visual Gravity Gate for Daily Adventures.
## Emits a crisp glowing pulse ring and gently nudges vertical velocity up or down
## when the player passes through (never kills, always fair & telegraphed!).

@export var gate_height: float = 210.0
@export var push_direction: float = -1.0 # -1 = upward boost, +1 = downward pull
@export var push_impulse: float = 165.0

var _triggered: bool = false
var _time: float = 0.0
var _hit_shape: CollisionShape2D
var _col_a: Color = Color("#00e5ff")
var _col_b: Color = Color("#c084fc")

func configure(h: float, dir: float = -1.0, impulse: float = 165.0) -> void:
	gate_height = maxf(120.0, h)
	push_direction = -1.0 if dir < 0.0 else 1.0
	push_impulse = clampf(impulse, 60.0, 260.0)
	_rebuild_shape()
	queue_redraw()

func apply_theme(theme: Dictionary) -> void:
	_col_a = theme.get("primary", _col_a)
	_col_b = theme.get("secondary", _col_b)
	queue_redraw()

func _ready() -> void:
	collision_layer = 8 # Collectible / trigger
	collision_mask = 2  # Player
	monitoring = true
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	_rebuild_shape()

func _rebuild_shape() -> void:
	if _hit_shape == null:
		_hit_shape = CollisionShape2D.new()
		_hit_shape.name = "GateShape"
		add_child(_hit_shape)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36.0, gate_height)
	_hit_shape.shape = rect

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var hh := gate_height * 0.5
	var col := _col_a if push_direction < 0.0 else _col_b
	var alpha := 0.25 if _triggered else 0.72
	# Top & bottom glowing emitter caps
	draw_rect(Rect2(-14, -hh - 8, 28, 12), Color(col.r, col.g, col.b, 0.85))
	draw_rect(Rect2(-14, hh - 4, 28, 12), Color(col.r, col.g, col.b, 0.85))
	# Translucent energy field ribbon
	draw_rect(Rect2(-14, -hh, 28, gate_height), Color(col.r, col.g, col.b, 0.14 if not _triggered else 0.06))
	draw_line(Vector2(-14, -hh), Vector2(-14, hh), Color(col.r, col.g, col.b, alpha * 0.7), 2.0)
	draw_line(Vector2(14, -hh), Vector2(14, hh), Color(col.r, col.g, col.b, alpha * 0.7), 2.0)
	# Animated directional chevrons indicating push direction
	var count := maxi(2, int(gate_height / 48.0))
	for i in range(count):
		var flow := fposmod(float(i) / float(count) + _time * (0.9 if push_direction < 0.0 else -0.9), 1.0)
		var cy := lerpf(hh - 14.0, -hh + 14.0, flow)
		var tip_y := cy + push_direction * 9.0
		var base_y := cy - push_direction * 5.0
		draw_polyline(PackedVector2Array([
			Vector2(-9.0, base_y),
			Vector2(0.0, tip_y),
			Vector2(9.0, base_y),
		]), Color(1.0, 1.0, 1.0, alpha * 0.85), 2.4, true)

func _on_body_entered(body: Node2D) -> void:
	if _triggered or not (body is PlayerController):
		return
	var p := body as PlayerController
	if p.is_dead or p.is_victorious:
		return
	_triggered = true
	p.velocity.y = clampf(p.velocity.y + push_direction * push_impulse, p.max_up_speed, p.max_down_speed)
	AudioManager.play_sfx("flip", 0.08, 0.35)
	queue_redraw()
