class_name PlayerController
extends CharacterBody2D

## Smooth hold-to-rise / release-to-fall arcade physics controller for GRAVITY FLIP.
## Shared identically between Windows (Space/W/Up/Mouse) and Android (Touch and Hold).

signal died
signal victory_reached
signal shield_absorbed
signal shield_activated
signal shield_expired

const SHIELD_DURATION := 5.0

@export var forward_speed: float = 225.0
@export var gravity_accel: float = 1380.0
@export var upward_thrust_accel: float = 1520.0
@export var turn_assist_multiplier: float = 1.38
@export var max_up_speed: float = -450.0
@export var max_down_speed: float = 490.0
@export var tilt_strength: float = 0.00088
@export var max_tilt_rad: float = 0.44

@onready var visual: RobotVisual = $RobotVisual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var trail_particles: CPUParticles2D = $TrailParticles
@onready var death_particles: CPUParticles2D = $DeathParticles
@onready var thrust_particles: CPUParticles2D = $ThrustParticles

var is_active: bool = false
var is_dead: bool = false
var is_victorious: bool = false
var has_shield: bool = false
var invuln_timer: float = 0.0
var _shield_timer: Timer
var _last_shield_hit_ms: int = -99999
var _input_held: bool = false
var _prev_input_held: bool = false
var _touch_held: bool = false
var _trail: MotionTrail
var _thrust_blend: float = 0.0
var _portal_target: Vector2 = Vector2.ZERO
var _skin_accent: Color = Color("#00e5ff")

func _ready() -> void:
	add_to_group("player")
	_shield_timer = Timer.new()
	_shield_timer.name = "ShieldTimer"
	_shield_timer.one_shot = true
	_shield_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	_shield_timer.timeout.connect(_on_shield_expired)
	add_child(_shield_timer)
	apply_skin(SaveManager.get_selected_skin())
	visual.set_state(RobotVisual.AnimState.IDLE)
	velocity = Vector2.ZERO
	_setup_particles()
	_trail = MotionTrail.new()
	_trail.name = "MotionTrail"
	_trail.z_index = -1
	add_child(_trail)
	_apply_trail_colors()

func _apply_trail_colors() -> void:
	if _trail == null:
		return
	var s := GameManager.get_skin_data(SaveManager.get_selected_skin())
	var tcol: Color = s.get("trail_color", s["flame_outer"])
	_trail.set_colors(tcol, s["flame_inner"])

func get_shield_remaining() -> float:
	if not has_shield or _shield_timer == null or _shield_timer.is_stopped():
		return 0.0
	return _shield_timer.time_left

var _dot_texture: GradientTexture2D

func _get_glow_dot_texture() -> GradientTexture2D:
	if _dot_texture != null:
		return _dot_texture
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	grad.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	_dot_texture = GradientTexture2D.new()
	_dot_texture.gradient = grad
	_dot_texture.fill = GradientTexture2D.FILL_RADIAL
	_dot_texture.fill_from = Vector2(0.5, 0.5)
	_dot_texture.fill_to = Vector2(1.0, 0.5)
	_dot_texture.width = 24
	_dot_texture.height = 24
	return _dot_texture

func _setup_particles() -> void:
	var dot := _get_glow_dot_texture()
	trail_particles.texture = dot
	thrust_particles.texture = dot
	death_particles.texture = dot
	trail_particles.scale_amount_min = 0.35
	trail_particles.scale_amount_max = 0.72
	thrust_particles.scale_amount_min = 0.30
	thrust_particles.scale_amount_max = 0.60
	death_particles.scale_amount_min = 0.35
	death_particles.scale_amount_max = 0.90
	trail_particles.color = Color(_skin_accent.r, _skin_accent.g, _skin_accent.b, 0.78)
	thrust_particles.color = Color(_skin_accent.r, _skin_accent.g, _skin_accent.b, 0.92)
	death_particles.color = _skin_accent
	var pd := str(SaveManager.data.get("particle_density", "high"))
	var ratio := 0.35 if pd == "low" else (0.68 if pd == "medium" else 1.0)
	trail_particles.amount = maxi(4, int(round(16.0 * ratio)))
	thrust_particles.amount = maxi(4, int(round(18.0 * ratio)))
	death_particles.amount = maxi(8, int(round(28.0 * maxf(0.45, ratio))))

func apply_skin(skin_id: String) -> void:
	var s := GameManager.get_skin_data(skin_id)
	_skin_accent = s["flame_outer"]
	if visual != null:
		visual.set_skin(skin_id)
	if trail_particles != null:
		_setup_particles()
	_apply_trail_colors()

func set_touch_held(held: bool) -> void:
	_touch_held = held

func start_run(speed: float = 225.0) -> void:
	forward_speed = speed
	is_active = true
	is_dead = false
	is_victorious = false
	has_shield = false
	invuln_timer = 0.0
	if _shield_timer != null:
		_shield_timer.stop()
	if collision_shape != null:
		collision_shape.disabled = false
	velocity = Vector2(forward_speed, 0.0)
	visual.set_state(RobotVisual.AnimState.FLYING)
	visual.shield_active = false
	visual.shield_remaining = 0.0
	visual.shield_expire_flash = 0.0
	visual.magnet_active = false
	visual.warp_active = false
	visual.damaged_flash = 0.0
	visual.coin_flash = 0.0
	visual.scale = Vector2.ONE
	visual.rotation = 0.0
	trail_particles.emitting = true
	if _trail != null:
		_trail.set_active(true)
	_prev_input_held = false

func activate_shield(duration: float = SHIELD_DURATION) -> bool:
	# Timed 5-second shield: never stacks multiple timers; re-collecting refreshes timer to 5s!
	var was_active := has_shield
	has_shield = true
	if _shield_timer != null:
		_shield_timer.start(duration)
	visual.shield_active = true
	visual.shield_remaining = duration
	visual.shield_expire_flash = 0.0
	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector2(1.16, 1.16), 0.09)
	tw.tween_property(visual, "scale", Vector2.ONE, 0.14)
	if not was_active:
		shield_activated.emit()
	return not was_active

func _on_shield_expired() -> void:
	if not has_shield:
		return
	has_shield = false
	visual.shield_active = false
	visual.shield_remaining = 0.0
	visual.shield_expire_flash = 0.38
	if is_active and not is_dead and not is_victorious:
		AudioManager.play_sfx("shield_expire", 0.02, 0.65)
	shield_expired.emit()

func clear_shield() -> void:
	has_shield = false
	if _shield_timer != null:
		_shield_timer.stop()
	if visual != null:
		visual.shield_active = false
		visual.shield_remaining = 0.0

func absorb_hit_with_shield() -> void:
	# Protects player continuously while the 5-second timer is active (duplicate-collision throttled).
	var now_ms := Time.get_ticks_msec()
	if now_ms - _last_shield_hit_ms < 220:
		return
	_last_shield_hit_ms = now_ms
	visual.damaged_flash = 0.36
	AudioManager.play_sfx("shield_break", 0.06, 0.62)
	AudioManager.vibrate(35)
	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector2(1.15, 0.88), 0.05)
	tw.tween_property(visual, "scale", Vector2.ONE, 0.12)
	shield_absorbed.emit()

func trigger_coin_flash() -> void:
	if visual != null:
		visual.coin_flash = 0.25

func _physics_process(delta: float) -> void:
	if is_dead:
		AudioManager.set_thrust_active(false)
		return

	if is_victorious:
		AudioManager.set_thrust_active(false)
		global_position = global_position.lerp(_portal_target, clampf(delta * 5.5, 0.0, 1.0))
		visual.rotation += delta * 2.2
		visual.scale = visual.scale.lerp(Vector2(0.18, 0.18), clampf(delta * 2.6, 0.0, 1.0))
		return

	if not is_active:
		AudioManager.set_thrust_active(false)
		visual.set_state(RobotVisual.AnimState.IDLE)
		return

	if invuln_timer > 0.0:
		invuln_timer = maxf(0.0, invuln_timer - delta)
		# Subtle blink during post-shield invulnerability frames
		visual.modulate.a = 0.55 if int(invuln_timer * 18.0) % 2 == 0 else 1.0
	else:
		visual.modulate.a = 1.0

	var key_held := Input.is_action_pressed("thrust")
	_input_held = key_held or _touch_held

	if _input_held != _prev_input_held:
		_prev_input_held = _input_held
		if _trail != null:
			_trail.emit_flip_pulse(global_position, _input_held)
		if is_active:
			AudioManager.play_sfx("flip", 0.08, 0.22 if _input_held else 0.14)

	if _trail != null:
		_trail.add_point(global_position, delta)

	# Smooth vertical acceleration (hold to rise / release to fall) scaled by user control_sensitivity
	var sens := clampf(float(SaveManager.data.get("control_sensitivity", 1.0)), 0.85, 1.20)
	if _input_held:
		var accel := upward_thrust_accel * sens
		if velocity.y > 0.0:
			accel *= turn_assist_multiplier # Crisp reversal when catching a fall
		velocity.y -= accel * delta
		_thrust_blend = move_toward(_thrust_blend, 1.0, delta * 10.0)
		visual.set_state(RobotVisual.AnimState.THRUST)
	else:
		var accel := gravity_accel * sens
		if velocity.y < 0.0:
			accel *= turn_assist_multiplier # Crisp arc release
		velocity.y += accel * delta
		_thrust_blend = move_toward(_thrust_blend, 0.0, delta * 9.0)
		visual.set_state(RobotVisual.AnimState.FALLING if velocity.y > 70.0 else RobotVisual.AnimState.FLYING)

	velocity.y = clampf(velocity.y, max_up_speed, max_down_speed)
	velocity.x = forward_speed

	visual.thrust_amount = _thrust_blend
	thrust_particles.emitting = _input_held
	AudioManager.set_thrust_active(_input_held)

	var prev_y := velocity.y
	move_and_slide()

	# Keep player safely clamped to corridor floor/ceiling rails (touching rails glides cleanly, never kills unfairly!)
	var min_y := GameManager.PLAYFIELD_TOP + 18.0
	var max_y := GameManager.PLAYFIELD_BOTTOM - 18.0
	if global_position.y <= min_y:
		global_position.y = min_y
		if velocity.y < 0.0:
			velocity.y = 0.0
	elif global_position.y >= max_y:
		global_position.y = max_y
		if velocity.y > 0.0:
			velocity.y = 0.0

	# If player hits a solid energy block from the front, check collision normal
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var normal := col.get_normal()
		# Gently slide off top/bottom of blocks; frontal crash kills cleanly (deflects safely while Shield is active!)
		if normal.x < -0.62:
			if has_shield and get_shield_remaining() > 0.0:
				absorb_hit_with_shield()
				var push_dir := -1.0 if global_position.y > 496.0 else 1.0
				velocity.y = push_dir * 290.0
				global_position.y = clampf(global_position.y + push_dir * 18.0, min_y, max_y)
			else:
				kill()
				return
		elif absf(normal.y) > 0.7 and prev_y * normal.y < 0.0:
			velocity.y = 0.0

	# Smooth nose tilt & subtle squash/stretch for lively game feel
	var target_rot := clampf(velocity.y * tilt_strength, -max_tilt_rad, max_tilt_rad)
	visual.rotation = lerp_angle(visual.rotation, target_rot, clampf(delta * 13.0, 0.0, 1.0))

	var stretch_y := 1.0 + clampf(absf(velocity.y) / 1900.0, 0.0, 0.14)
	var stretch_x := 1.0 / sqrt(stretch_y)
	visual.scale = visual.scale.lerp(Vector2(stretch_x, stretch_y), clampf(delta * 12.0, 0.0, 1.0))

func kill(bypass_shield: bool = false) -> void:
	if is_dead or is_victorious:
		return
	if has_shield:
		visual.shield_remaining = get_shield_remaining()
	if not bypass_shield:
		if invuln_timer > 0.0:
			return
		if has_shield and get_shield_remaining() > 0.0:
			absorb_hit_with_shield()
			return
	is_dead = true
	is_active = false
	clear_shield()
	invuln_timer = 0.0
	velocity = Vector2.ZERO
	AudioManager.set_thrust_active(false)
	AudioManager.play_sfx("crash", 0.05, 0.95)
	AudioManager.vibrate(85)
	collision_shape.set_deferred("disabled", true)
	trail_particles.emitting = false
	thrust_particles.emitting = false
	visual.shield_active = false
	visual.magnet_active = false
	visual.warp_active = false
	visual.modulate.a = 1.0
	visual.set_state(RobotVisual.AnimState.DEATH)
	death_particles.restart()
	death_particles.emitting = true
	if _trail != null:
		_trail.set_active(false)

	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector2(1.25, 0.78), 0.06)
	tw.tween_property(visual, "modulate:a", 0.0, 0.28).set_delay(0.12)
	died.emit()

func win(portal_center: Vector2) -> void:
	if is_dead or is_victorious:
		return
	is_victorious = true
	is_active = false
	_input_held = false
	_touch_held = false
	_portal_target = portal_center
	velocity = Vector2.ZERO
	AudioManager.set_thrust_active(false)
	AudioManager.play_sfx("complete", 0.0, 0.95)
	AudioManager.vibrate(45)
	collision_shape.set_deferred("disabled", true)
	trail_particles.emitting = false
	thrust_particles.emitting = false
	visual.shield_active = false
	visual.shield_remaining = 0.0
	if _shield_timer != null:
		_shield_timer.stop()
	has_shield = false
	visual.magnet_active = false
	visual.warp_active = false
	visual.modulate.a = 1.0
	visual.set_state(RobotVisual.AnimState.VICTORY)
	if _trail != null:
		_trail.set_active(false)
	victory_reached.emit()
