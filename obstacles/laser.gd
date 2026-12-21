class_name LaserGate
extends Area2D

## Animated laser gate with IDLE -> WARNING -> ACTIVE cycle.
## Always displays a clear telegraph line before activating for fair gameplay.

@export var beam_height: float = 220.0
@export var off_duration: float = 1.6
@export var warn_duration: float = 0.65
@export var on_duration: float = 1.2
@export var phase_offset: float = 0.0
@export var always_on: bool = false

enum LaserState { OFF, WARNING, ON }

var state: LaserState = LaserState.OFF
var _timer: float = 0.0
var _time: float = 0.0
var _hit_shape: CollisionShape2D

func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	_timer = phase_offset
	_rebuild_collision()
	_update_state_from_timer(0.0)

func configure(h: float, off_t: float = 1.6, warn_t: float = 0.65, on_t: float = 1.2, phase: float = 0.0, continuous: bool = false) -> void:
	beam_height = h
	off_duration = off_t
	warn_duration = warn_t
	on_duration = on_t
	phase_offset = phase
	always_on = continuous
	_timer = phase_offset
	if is_inside_tree():
		_rebuild_collision()
		_update_state_from_timer(0.0)
	queue_redraw()

func _rebuild_collision() -> void:
	if _hit_shape == null:
		_hit_shape = CollisionShape2D.new()
		add_child(_hit_shape)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12.0, maxf(24.0, beam_height - 20.0))
	_hit_shape.shape = rect
	_hit_shape.position = Vector2.ZERO
	_hit_shape.disabled = true

func _process(delta: float) -> void:
	_time += delta
	_update_state_from_timer(delta)
	queue_redraw()

func _update_state_from_timer(delta: float) -> void:
	if always_on:
		state = LaserState.ON
		if _hit_shape != null:
			_hit_shape.disabled = false
		return

	var cycle := off_duration + warn_duration + on_duration
	if cycle <= 0.1:
		return
	var prev_state := state
	_timer = fposmod(_timer + delta, cycle)
	if _timer < off_duration:
		state = LaserState.OFF
	elif _timer < off_duration + warn_duration:
		state = LaserState.WARNING
	else:
		state = LaserState.ON

	if _hit_shape != null:
		_hit_shape.disabled = (state != LaserState.ON)

	# Play warning ping softly when transitioning into WARNING while near camera
	if state == LaserState.WARNING and prev_state != LaserState.WARNING:
		var cam := get_viewport().get_camera_2d()
		if cam != null and absf(global_position.x - cam.global_position.x) < 340.0:
			AudioManager.play_sfx("laser_warn", 0.03, 0.36)

	# Check overlaps immediately when turning on so a stationary player inside dies cleanly
	if state == LaserState.ON and prev_state != LaserState.ON:
		for body in get_overlapping_bodies():
			if body is PlayerController:
				(body as PlayerController).kill()

func _draw() -> void:
	var hh := beam_height * 0.5
	var top := Vector2(0, -hh)
	var bot := Vector2(0, hh)

	# Beam rendering
	if state == LaserState.WARNING:
		var blink := 0.45 + 0.55 * sin(_time * 30.0)
		draw_line(top, bot, Color(1.0, 0.72, 0.20, 0.22 * blink), 12.0)
		draw_line(top, bot, Color(1.0, 0.85, 0.35, 0.75 * blink), 3.0)
		# Warning dots traveling along beam
		var p := fposmod(_time * 2.2, 1.0)
		draw_circle(top.lerp(bot, p), 5.0, Color(1.0, 0.9, 0.4, 0.85))
		draw_circle(bot.lerp(top, p), 5.0, Color(1.0, 0.9, 0.4, 0.85))
	elif state == LaserState.ON:
		var flicker := 0.9 + 0.1 * sin(_time * 55.0)
		draw_line(top, bot, Color(1.0, 0.12, 0.42, 0.24 * flicker), 28.0)
		draw_line(top, bot, Color(1.0, 0.20, 0.48, 0.55 * flicker), 14.0)
		draw_line(top, bot, Color(1.0, 0.55, 0.72, 0.92), 6.5)
		draw_line(top, bot, Color(1.0, 0.97, 1.0, 1.0), 2.5)
		# Sparks at emitters
		draw_circle(top + Vector2(0, 10), 8.0 * flicker, Color(1.0, 0.45, 0.65, 0.6))
		draw_circle(bot - Vector2(0, 10), 8.0 * flicker, Color(1.0, 0.45, 0.65, 0.6))
	else:
		# Subtle dotted inactive guide so player knows a laser gate is here
		var segs := int(beam_height / 20.0)
		for i in range(segs):
			var y0 := -hh + float(i) * 20.0 + 4.0
			draw_line(Vector2(0, y0), Vector2(0, minf(y0 + 7.0, hh)), Color(1.0, 0.28, 0.52, 0.16), 1.5)

	# Emitter housings (top & bottom)
	var cap_col := Color("#ff3b6b") if state == LaserState.ON else (Color("#ffd166") if state == LaserState.WARNING else Color("#4a5d8a"))
	for sign_y in [-1.0, 1.0]:
		var cy: float = sign_y * hh
		var h_off := -12.0 if sign_y < 0.0 else 0.0
		draw_rect(Rect2(-18.0, cy + h_off, 36.0, 14.0), Color("#172140"))
		draw_rect(Rect2(-18.0, cy + h_off, 36.0, 14.0), Color("#465d94"), false, 2.0)
		draw_rect(Rect2(-11.0, cy + (-2.0 if sign_y < 0.0 else -12.0), 22.0, 14.0), Color("#0d142b"))
		draw_circle(Vector2(0, cy + (-5.0 if sign_y < 0.0 else 5.0)), 4.6, cap_col)
		draw_circle(Vector2(0, cy + (-5.0 if sign_y < 0.0 else 5.0)), 2.2, Color(1, 1, 1, 0.8))

func _on_body_entered(body: Node2D) -> void:
	if state == LaserState.ON and body is PlayerController:
		(body as PlayerController).kill()
