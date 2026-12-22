class_name ExitPortal
extends Area2D

## Signature multi-ring animated Exit Portal that completes the level.
## Uses a generous outer-ring Area2D capture collider PLUS a physics-step
## distance & finish-plane fallback so fast or angled approaches can never
## miss the portal and cause an infinite run.

signal portal_entered(portal_center: Vector2)

@export var radius: float = 64.0
@export var capture_scale: float = 1.15
@export var player_hitbox_padding: float = 15.0
@export var is_finale: bool = false

var is_activated: bool = false
var _time: float = 0.0
var _hit_shape: CollisionShape2D
var _col_a: Color = Color("#00f0ff")
var _col_b: Color = Color("#c084fc")
var _col_c: Color = Color("#38bdf8")

func apply_theme(theme: Dictionary) -> void:
	_col_a = theme.get("portal_a", _col_a)
	_col_b = theme.get("portal_b", _col_b)
	_col_c = theme.get("portal_c", _col_c)
	# Apply player's equipped Coin Shop Portal Skin (strictly visual!)
	if SaveManager != null and CosmeticCatalog != null:
		var p_id := SaveManager.get_equipped_cosmetic("portal")
		var p_item := CosmeticCatalog.get_item(p_id)
		if not p_item.is_empty() and str(p_item.get("style", "default")) != "default":
			_col_a = p_item.get("primary", _col_a)
			_col_b = p_item.get("secondary", _col_b)
			_col_c = p_item.get("col_c", _col_c)
	queue_redraw()

func get_visual_radius() -> float:
	return radius * (1.18 if is_finale else 1.0)

func get_capture_radius() -> float:
	return get_visual_radius() * capture_scale

func get_effective_capture_radius() -> float:
	return get_capture_radius() + player_hitbox_padding

func _ready() -> void:
	collision_layer = 16 # Portal
	collision_mask = 2   # Player
	monitoring = true
	monitorable = true
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	_rebuild_collision_shape()

func _rebuild_collision_shape() -> void:
	if _hit_shape == null:
		_hit_shape = CollisionShape2D.new()
		_hit_shape.name = "CaptureShape"
		add_child(_hit_shape)
	var c := CircleShape2D.new()
	c.radius = get_capture_radius()
	_hit_shape.shape = c
	_hit_shape.disabled = false

func reset_portal() -> void:
	is_activated = false
	monitoring = true
	monitorable = true
	_rebuild_collision_shape()
	queue_redraw()

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _physics_process(_delta: float) -> void:
	if is_activated:
		return

	# Fallback 1: check current Area2D overlapping bodies directly
	for body in get_overlapping_bodies():
		if body is PlayerController:
			_try_activate(body as PlayerController)
			return

	# Fallback 2: distance & finish-line plane safety check against active player
	# Guarantees no missed Area2D signal or high-speed fly-over can ever softlock a level.
	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if player == null or player.is_dead or player.is_victorious or not player.is_active:
		return

	var dist := player.global_position.distance_to(global_position)
	if dist <= get_effective_capture_radius():
		_try_activate(player)
		return

	# Finish-line crossing fail-safe (only after the robot passes the portal center X)
	if player.global_position.x >= global_position.x + 12.0:
		_try_activate(player)

func _draw() -> void:
	var r := get_visual_radius()
	var pulse := 0.92 + 0.08 * sin(_time * 4.8)

	# Huge atmospheric glow
	draw_circle(Vector2.ZERO, r * 1.55 * pulse, Color(_col_a.r, _col_a.g, _col_a.b, 0.10))
	draw_circle(Vector2.ZERO, r * 1.25 * pulse, Color(_col_b.r, _col_b.g, _col_b.b, 0.14))
	draw_circle(Vector2.ZERO, r * 0.95, Color("#0a061c"))

	# Subtle capture ring cue matching exact forgiving outer activation boundary
	draw_arc(Vector2.ZERO, get_capture_radius(), 0.0, TAU, 48, Color(_col_a.r, _col_a.g, _col_a.b, 0.22), 1.6, true)

	# Swirling outer energy rings
	var col_a := _col_a
	var col_b := _col_b
	var col_c := Color("#fff3c4") if is_finale else _col_c

	for i in range(4):
		var a := _time * (1.8 if i % 2 == 0 else -2.3) + float(i) * (PI * 0.5)
		draw_arc(Vector2.ZERO, r * 0.96, a, a + 1.05, 28, col_a, 4.0, true)
	for i in range(3):
		var a := -_time * 2.6 + float(i) * (TAU / 3.0)
		draw_arc(Vector2.ZERO, r * 0.76, a, a + 1.25, 28, col_b, 3.4, true)
	for i in range(3):
		var a := _time * 3.4 + float(i) * (TAU / 3.0)
		draw_arc(Vector2.ZERO, r * 0.54, a, a + 1.15, 24, col_c, 2.8, true)

	# Bright vortex center
	draw_circle(Vector2.ZERO, r * 0.34 * pulse, Color(col_a.r, col_a.g, col_a.b, 0.55))
	draw_circle(Vector2.ZERO, r * 0.20 * pulse, Color(1.0, 1.0, 1.0, 0.92))

	# Orbiting energy sparks
	for i in range(8):
		var ang := _time * 1.9 + float(i) * (TAU / 8.0)
		var dist := r * (0.98 + 0.14 * sin(_time * 4.0 + float(i)))
		var p := Vector2(cos(ang), sin(ang)) * dist
		draw_circle(p, 3.2 if i % 2 == 0 else 2.2, col_a if i % 2 == 0 else col_c)

	# Vertical framing finish-line beacon beam for unmistakable full-corridor sightline
	draw_line(Vector2(0, -r - 220.0), Vector2(0, -r - 8.0), Color(col_a.r, col_a.g, col_a.b, 0.24), 3.0)
	draw_line(Vector2(0, r + 8.0), Vector2(0, r + 220.0), Color(col_a.r, col_a.g, col_a.b, 0.24), 3.0)

	# Finale extra crown halo
	if is_finale:
		draw_arc(Vector2.ZERO, r * 1.18, _time * 0.8, _time * 0.8 + TAU * 0.8, 40, Color(1.0, 0.82, 0.4, 0.38), 2.0, true)

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		_try_activate(body as PlayerController)

func _try_activate(player: PlayerController) -> void:
	if is_activated:
		return
	if player == null or player.is_dead or player.is_victorious:
		return
	is_activated = true
	set_deferred("monitoring", false)
	if _hit_shape != null:
		_hit_shape.set_deferred("disabled", true)
	player.win(global_position)
	portal_entered.emit(global_position)
