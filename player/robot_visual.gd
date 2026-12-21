class_name RobotVisual
extends Node2D

## Original Next BuildX mascot robot renderer for GRAVITY FLIP.
## Supports 6 animation states (idle, flying, thrust, falling, death, victory)
## and 4 unlockable skins (default, cyan, purple, golden).

enum AnimState { IDLE, FLYING, THRUST, FALLING, DEATH, VICTORY }

@export var skin_id: String = "default":
	set(value):
		skin_id = value
		_skin = GameManager.get_skin_data(value)
		queue_redraw()

var anim_state: AnimState = AnimState.IDLE
var thrust_amount: float = 0.0 # 0..1 smooth blend
var _time: float = 0.0
var _blink_timer: float = 2.6
var _is_blinking: bool = false
var _skin: Dictionary = {}

func _ready() -> void:
	_skin = GameManager.get_skin_data(skin_id)

func set_skin(new_skin_id: String) -> void:
	skin_id = new_skin_id
	_skin = GameManager.get_skin_data(new_skin_id)
	queue_redraw()

func set_state(state: AnimState) -> void:
	anim_state = state

func _process(delta: float) -> void:
	_time += delta
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		if _is_blinking:
			_is_blinking = false
			_blink_timer = randf_range(2.2, 4.2)
		else:
			_is_blinking = true
			_blink_timer = 0.12
	queue_redraw()

func _draw() -> void:
	if _skin.is_empty():
		_skin = GameManager.get_skin_data(skin_id)

	var body_light: Color = _skin["body_light"]
	var body_mid: Color = _skin["body_mid"]
	var body_dark: Color = _skin["body_dark"]
	var outline: Color = _skin["outline"]
	var trim: Color = _skin["trim"]
	var visor_bg: Color = _skin["visor_bg"]
	var eye_col: Color = _skin["eye"]
	var core_col: Color = _skin["core"]
	var flame_in: Color = _skin["flame_inner"]
	var flame_out: Color = _skin["flame_outer"]

	var bob := 0.0
	if anim_state == AnimState.IDLE:
		bob = sin(_time * 3.4) * 3.2
	elif anim_state == AnimState.VICTORY:
		bob = sin(_time * 7.0) * 4.0

	var offset := Vector2(0, bob)

	# Soft ambient aura behind robot (keeps strong contrast against dark neon city)
	var aura_r := 32.0 + thrust_amount * 7.0
	draw_circle(offset, aura_r, Color(eye_col.r, eye_col.g, eye_col.b, 0.09 + thrust_amount * 0.06))
	draw_circle(offset, aura_r * 0.68, Color(core_col.r, core_col.g, core_col.b, 0.07))

	# Thruster plasma flame
	var flame_power := 0.0
	if anim_state == AnimState.THRUST:
		flame_power = maxf(0.85, thrust_amount)
	elif anim_state == AnimState.IDLE or anim_state == AnimState.VICTORY:
		flame_power = 0.42 + 0.15 * sin(_time * 18.0)
	elif anim_state == AnimState.FLYING:
		flame_power = 0.35 + thrust_amount * 0.65
	elif anim_state == AnimState.FALLING:
		flame_power = 0.12

	if flame_power > 0.05 and anim_state != AnimState.DEATH:
		var flicker := 1.0 + sin(_time * 42.0) * 0.14
		var fl := (14.0 + flame_power * 20.0) * flicker
		var fw := 7.0 + flame_power * 3.2
		# Outer glow plume
		var outer_pts := PackedVector2Array([
			offset + Vector2(-fw - 2.0, 15.0),
			offset + Vector2(fw + 2.0, 15.0),
			offset + Vector2(0.0, 16.0 + fl + 5.0),
		])
		draw_colored_polygon(outer_pts, Color(flame_out.r, flame_out.g, flame_out.b, 0.35))
		# Main flame cone
		var mid_pts := PackedVector2Array([
			offset + Vector2(-fw, 15.0),
			offset + Vector2(fw, 15.0),
			offset + Vector2(0.0, 16.0 + fl),
		])
		draw_colored_polygon(mid_pts, flame_out)
		# Hot inner core
		var in_pts := PackedVector2Array([
			offset + Vector2(-fw * 0.55, 15.0),
			offset + Vector2(fw * 0.55, 15.0),
			offset + Vector2(0.0, 15.0 + fl * 0.62),
		])
		draw_colored_polygon(in_pts, flame_in)

		# Mini side stabilizer flames during thrust
		if flame_power > 0.65:
			var sfl := (7.0 + flame_power * 8.0) * (1.0 + cos(_time * 38.0) * 0.16)
			for side in [-1.0, 1.0]:
				var sx: float = side * 20.0
				var spts := PackedVector2Array([
					offset + Vector2(sx - 2.6, 10.0),
					offset + Vector2(sx + 2.6, 10.0),
					offset + Vector2(sx, 10.0 + sfl),
				])
				draw_colored_polygon(spts, Color(flame_out.r, flame_out.g, flame_out.b, 0.8))

	# Small cute rear cape/fin wing on left side for strong forward silhouette
	var wing_angle := -0.18 if anim_state == AnimState.THRUST else (0.14 if anim_state == AnimState.FALLING else 0.0)
	var wing_pts := PackedVector2Array([
		offset + Vector2(-17.0, 2.0),
		offset + Vector2(-28.0, -3.0 + wing_angle * 18.0),
		offset + Vector2(-25.0, 8.0 + wing_angle * 14.0),
		offset + Vector2(-16.0, 10.0),
	])
	draw_colored_polygon(wing_pts, trim)
	wing_pts.append(wing_pts[0])
	draw_polyline(wing_pts, outline, 2.0, true)

	# Bottom thruster nozzle
	var noz := PackedVector2Array([
		offset + Vector2(-9.5, 13.0),
		offset + Vector2(9.5, 13.0),
		offset + Vector2(7.0, 18.5),
		offset + Vector2(-7.0, 18.5),
	])
	draw_colored_polygon(noz, Color("#2c3f5e"))
	noz.append(noz[0])
	draw_polyline(noz, outline, 2.0, true)

	# Side jet pods (left + right)
	for side in [-1.0, 1.0]:
		var px: float = side * 20.0
		_draw_rounded_rect(offset + Vector2(px, 2.0), Vector2(9.5, 18.0), 4.0, body_dark, outline, 2.0)
		var strip_col := Color(eye_col.r, eye_col.g, eye_col.b, 0.85 if flame_power > 0.5 else 0.5)
		draw_rect(Rect2(offset + Vector2(px - 1.3, -3.5), Vector2(2.6, 10.0)), strip_col)

	# Cute spring antenna on top
	var ant_sway := sin(_time * 8.0) * 1.6 - (2.4 if anim_state == AnimState.THRUST else -1.5 if anim_state == AnimState.FALLING else 0.0)
	var ant_base := offset + Vector2(0.0, -17.0)
	var ant_tip := offset + Vector2(ant_sway, -27.0)
	draw_line(ant_base, ant_tip, outline, 4.4, true)
	draw_line(ant_base, ant_tip, body_light, 2.2, true)
	draw_circle(ant_tip, 5.8, Color(eye_col.r, eye_col.g, eye_col.b, 0.28))
	draw_circle(ant_tip, 3.6, eye_col if anim_state != AnimState.DEATH else Color("#ff3b6b"))
	draw_circle(ant_tip + Vector2(-1.1, -1.1), 1.3, Color(1, 1, 1, 0.85))

	# Main rounded futuristic body (layered metallic shading)
	_draw_rounded_rect(offset + Vector2(0, -1), Vector2(38.0, 34.0), 13.0, body_dark, outline, 2.6)
	# Mid metallic shell shifted slightly up for crisp rim
	_draw_rounded_rect(offset + Vector2(0, -2.5), Vector2(34.5, 29.0), 11.5, body_mid, Color.TRANSPARENT, 0.0)
	# Bright top crown highlight
	_draw_rounded_rect(offset + Vector2(0, -8.5), Vector2(29.0, 14.5), 7.2, body_light, Color.TRANSPARENT, 0.0)
	# Crisp specular gloss arc
	draw_arc(offset + Vector2(-3.0, -7.5), 11.0, PI * 1.12, PI * 1.68, 14, Color(1, 1, 1, 0.72), 2.2, true)

	# Panel seam accents
	draw_line(offset + Vector2(-16.0, 6.0), offset + Vector2(16.0, 6.0), Color(outline.r, outline.g, outline.b, 0.28), 1.2)

	# Chest purple energy core
	var core_pos := offset + Vector2(0.0, 10.2)
	var core_pulse := 0.85 + 0.15 * sin(_time * 6.0)
	draw_circle(core_pos, 5.4, Color(core_col.r, core_col.g, core_col.b, 0.30 * core_pulse))
	draw_circle(core_pos, 4.4, outline)
	draw_circle(core_pos, 3.2, core_col if anim_state != AnimState.DEATH else Color("#ff3b6b"))
	draw_circle(core_pos + Vector2(-0.9, -0.9), 1.1, Color(1, 1, 1, 0.85))

	# Front dark visor (slightly shifted forward/right to show forward facing direction!)
	var visor_center := offset + Vector2(2.6, -2.8)
	_draw_rounded_rect(visor_center, Vector2(26.5, 15.0), 6.8, visor_bg, trim, 1.8)
	# Subtle visor glass reflection
	draw_line(visor_center + Vector2(-8.0, -4.6), visor_center + Vector2(1.5, -4.6), Color(1, 1, 1, 0.20), 1.8, true)

	# Expressive eyes inside visor
	var eye_left := visor_center + Vector2(-5.4, 0.2)
	var eye_right := visor_center + Vector2(6.0, 0.2)

	if anim_state == AnimState.DEATH:
		var dc := Color("#ff4d79")
		for ep in [eye_left, eye_right]:
			draw_line(ep + Vector2(-3.2, -3.2), ep + Vector2(3.2, 3.2), dc, 2.2, true)
			draw_line(ep + Vector2(-3.2, 3.2), ep + Vector2(3.2, -3.2), dc, 2.2, true)
	elif anim_state == AnimState.VICTORY:
		for ep in [eye_left, eye_right]:
			draw_arc(ep + Vector2(0, 1.6), 3.9, PI * 1.1, PI * 1.9, 10, eye_col, 2.6, true)
	elif _is_blinking and anim_state != AnimState.THRUST:
		for ep in [eye_left, eye_right]:
			draw_line(ep + Vector2(-3.5, 0.5), ep + Vector2(3.5, 0.5), eye_col, 2.4, true)
	else:
		var er_y := 4.4 if anim_state == AnimState.FALLING else (3.6 if anim_state == AnimState.THRUST else 3.9)
		var er_x := 3.4 if anim_state == AnimState.THRUST else 3.2
		var eye_off := Vector2(0.0, -0.9 if anim_state == AnimState.THRUST else (1.0 if anim_state == AnimState.FALLING else 0.0))
		for ep in [eye_left, eye_right]:
			var p: Vector2 = ep + eye_off
			# Soft eye glow
			draw_circle(p, er_x + 2.2, Color(eye_col.r, eye_col.g, eye_col.b, 0.28))
			_draw_ellipse(p, er_x, er_y, eye_col)
			# Bright sparkle catchlight
			draw_circle(p + Vector2(-1.0, -1.2), 1.3, Color(1, 1, 1, 0.92))

	# Small cute cheek glow dots on visor edges for friendly personality
	if anim_state != AnimState.DEATH:
		var cheek_col := Color(eye_col.r, eye_col.g, eye_col.b, 0.22)
		draw_circle(visor_center + Vector2(-9.6, 3.6), 1.5, cheek_col)
		draw_circle(visor_center + Vector2(10.0, 3.6), 1.5, cheek_col)

	# Re-draw thin crisp body outline ring around visor area cleanly already handled

func _draw_rounded_rect(center: Vector2, rect_size: Vector2, radius: float, fill: Color, stroke: Color, stroke_w: float) -> void:
	var half := rect_size * 0.5
	var r := minf(radius, minf(half.x, half.y))
	var pts := PackedVector2Array()
	var corners := [
		Vector2(half.x - r, -half.y + r),
		Vector2(half.x - r, half.y - r),
		Vector2(-half.x + r, half.y - r),
		Vector2(-half.x + r, -half.y + r),
	]
	var starts := [-PI * 0.5, 0.0, PI * 0.5, PI]
	for c_idx in range(4):
		var c: Vector2 = center + corners[c_idx]
		var a0: float = starts[c_idx]
		for s in range(6):
			var a := a0 + (PI * 0.5) * float(s) / 5.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
	if fill.a > 0.0:
		draw_colored_polygon(pts, fill)
	if stroke_w > 0.0 and stroke.a > 0.0:
		pts.append(pts[0])
		draw_polyline(pts, stroke, stroke_w, true)

func _draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(14):
		var a := TAU * float(i) / 14.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)
