class_name ExitPortal
extends Area2D

## Signature multi-ring animated Exit Portal that completes the level.

signal portal_entered(portal_center: Vector2)

@export var radius: float = 64.0
@export var is_finale: bool = false

var _time: float = 0.0
var _triggered: bool = false
var _hit_shape: CollisionShape2D

func _ready() -> void:
	collision_layer = 16 # Portal
	collision_mask = 2   # Player
	body_entered.connect(_on_body_entered)
	_hit_shape = CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = radius * 0.92
	_hit_shape.shape = c
	add_child(_hit_shape)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var r := radius * (1.18 if is_finale else 1.0)
	var pulse := 0.92 + 0.08 * sin(_time * 4.8)

	# Huge atmospheric glow
	draw_circle(Vector2.ZERO, r * 1.55 * pulse, Color(0.0, 0.88, 1.0, 0.09))
	draw_circle(Vector2.ZERO, r * 1.25 * pulse, Color(0.55, 0.28, 1.0, 0.14))
	draw_circle(Vector2.ZERO, r * 0.95, Color("#0a0626"))

	# Swirling outer energy rings
	var col_a := Color("#00f0ff")
	var col_b := Color("#c084fc")
	var col_c := Color("#ffd166") if is_finale else Color("#38bdf8")

	for i in range(4):
		var a := _time * (1.8 if i % 2 == 0 else -2.3) + float(i) * (PI * 0.5)
		draw_arc(Vector2.ZERO, r * 0.96, a, a + 1.05, 16, col_a, 4.2, true)
	for i in range(3):
		var a := -_time * 2.6 + float(i) * (TAU / 3.0)
		draw_arc(Vector2.ZERO, r * 0.76, a, a + 1.25, 16, col_b, 3.6, true)
	for i in range(3):
		var a := _time * 3.4 + float(i) * (TAU / 3.0)
		draw_arc(Vector2.ZERO, r * 0.54, a, a + 1.15, 14, col_c, 3.0, true)

	# Bright vortex center
	draw_circle(Vector2.ZERO, r * 0.34 * pulse, Color(0.0, 0.95, 1.0, 0.55))
	draw_circle(Vector2.ZERO, r * 0.20 * pulse, Color(1.0, 1.0, 1.0, 0.92))

	# Orbiting energy sparks
	for i in range(8):
		var ang := _time * 1.9 + float(i) * (TAU / 8.0)
		var dist := r * (0.98 + 0.14 * sin(_time * 4.0 + float(i)))
		var p := Vector2(cos(ang), sin(ang)) * dist
		draw_circle(p, 3.2 if i % 2 == 0 else 2.2, col_a if i % 2 == 0 else col_c)

	# Vertical framing beacon beam for immediate sightline clarity
	draw_line(Vector2(0, -r - 120.0), Vector2(0, -r - 8.0), Color(0.0, 0.9, 1.0, 0.18), 3.0)
	draw_line(Vector2(0, r + 8.0), Vector2(0, r + 120.0), Color(0.0, 0.9, 1.0, 0.18), 3.0)

	# Finale extra crown halo
	if is_finale:
		draw_arc(Vector2.ZERO, r * 1.18, _time * 0.8, _time * 0.8 + TAU * 0.8, 36, Color(1.0, 0.82, 0.4, 0.38), 2.0, true)

func _on_body_entered(body: Node2D) -> void:
	if _triggered:
		return
	if body is PlayerController:
		_triggered = true
		var p := body as PlayerController
		p.win(global_position)
		portal_entered.emit(global_position)
