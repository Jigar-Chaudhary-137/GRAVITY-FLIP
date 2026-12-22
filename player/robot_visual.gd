class_name RobotVisual
extends Node2D

## Original NextBuildX mascot robot renderer for GRAVITY FLIP.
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
var shield_active: bool = false
var shield_remaining: float = 0.0
var shield_expire_flash: float = 0.0
var magnet_active: bool = false
var warp_active: bool = false
var damaged_flash: float = 0.0
var coin_flash: float = 0.0
var _time: float = 0.0
var _blink_timer: float = 2.6
var _is_blinking: bool = false
var _skin: Dictionary = {}
var _cosmetic_overrides: Dictionary = {}

func set_cosmetic_preview(overrides: Dictionary) -> void:
	_cosmetic_overrides = overrides.duplicate(true)
	queue_redraw()

func clear_cosmetic_preview() -> void:
	_cosmetic_overrides.clear()
	queue_redraw()

func _get_equipped_id(slot: String) -> String:
	if _cosmetic_overrides.has(slot):
		return str(_cosmetic_overrides[slot])
	if SaveManager != null and SaveManager.has_method("get_equipped_cosmetic"):
		return SaveManager.get_equipped_cosmetic(slot)
	return "none"

func _get_cosmetic_style(slot: String) -> Dictionary:
	var cid := _get_equipped_id(slot)
	if cid == "none" or cid.is_empty() or CosmeticCatalog == null:
		return {}
	return CosmeticCatalog.get_item(cid)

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
	if damaged_flash > 0.0:
		damaged_flash = maxf(0.0, damaged_flash - delta)
	if coin_flash > 0.0:
		coin_flash = maxf(0.0, coin_flash - delta)
	if shield_expire_flash > 0.0:
		shield_expire_flash = maxf(0.0, shield_expire_flash - delta)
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

	# Power-up background rings (Magnet & Time Warp)
	if magnet_active and anim_state != AnimState.DEATH:
		var m_r := 30.0 + fposmod(_time * 42.0, 18.0)
		var m_a := (1.0 - (m_r - 30.0) / 18.0) * 0.42
		draw_arc(offset, m_r, 0.0, TAU, 28, Color(1.0, 0.37, 0.77, m_a), 2.0, true)
		draw_arc(offset, 28.0, _time * 2.4, _time * 2.4 + PI * 0.7, 14, Color("#ffd166", 0.55), 2.0, true)
		draw_arc(offset, 28.0, _time * 2.4 + PI, _time * 2.4 + PI * 1.7, 14, Color("#ff5ec4", 0.55), 2.0, true)
	if warp_active and anim_state != AnimState.DEATH:
		draw_arc(offset, 34.0, -_time * 1.6, -_time * 1.6 + PI * 1.4, 24, Color("#c084fc", 0.55), 2.2, true)
		draw_arc(offset, 38.0, _time * 1.1, _time * 1.1 + PI * 0.9, 18, Color("#ffd166", 0.35), 1.6, true)

	# Coin pickup glint halo
	if coin_flash > 0.0 and anim_state != AnimState.DEATH:
		var cf := coin_flash / 0.25
		draw_arc(offset, 24.0 + (1.0 - cf) * 14.0, 0.0, TAU, 24, Color(1.0, 0.85, 0.40, cf * 0.70), 2.4, true)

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

	# Skin-specific silhouette style metadata (keeps identical proportions & hitbox!)
	var wing_style := str(_skin.get("wing_style", "fin"))
	var antenna_style := str(_skin.get("antenna_style", "orb"))
	var core_style := str(_skin.get("core_style", "circle"))
	var eye_style := str(_skin.get("eye_style", "oval"))

	# Small cute rear cape/fin wing on left side for strong forward silhouette
	var wing_angle := -0.18 if anim_state == AnimState.THRUST else (0.14 if anim_state == AnimState.FALLING else 0.0)
	var wing_pts := PackedVector2Array()
	match wing_style:
		"stealth":
			wing_pts = PackedVector2Array([
				offset + Vector2(-17.0, 0.0),
				offset + Vector2(-31.0, -7.0 + wing_angle * 16.0),
				offset + Vector2(-24.0, 3.0 + wing_angle * 12.0),
				offset + Vector2(-28.0, 11.0 + wing_angle * 14.0),
				offset + Vector2(-16.0, 10.0),
			])
		"turbo", "flare":
			wing_pts = PackedVector2Array([
				offset + Vector2(-16.0, 0.0),
				offset + Vector2(-32.0, -5.0 + wing_angle * 18.0),
				offset + Vector2(-27.0, 4.0 + wing_angle * 14.0),
				offset + Vector2(-16.0, 11.0),
			])
		"hydro", "angel":
			wing_pts = PackedVector2Array([
				offset + Vector2(-16.0, -2.0),
				offset + Vector2(-30.0, -10.0 + wing_angle * 14.0),
				offset + Vector2(-27.0, 2.0 + wing_angle * 14.0),
				offset + Vector2(-23.0, 10.0 + wing_angle * 12.0),
				offset + Vector2(-16.0, 11.0),
			])
		"heavy":
			wing_pts = PackedVector2Array([
				offset + Vector2(-16.0, -2.0),
				offset + Vector2(-27.0, -2.0 + wing_angle * 10.0),
				offset + Vector2(-27.0, 11.0 + wing_angle * 10.0),
				offset + Vector2(-16.0, 11.0),
			])
		"glitch":
			draw_rect(Rect2(offset + Vector2(-30.0, -4.0), Vector2(12.0, 5.0)), trim)
			draw_rect(Rect2(offset + Vector2(-26.0, 4.0), Vector2(10.0, 5.0)), eye_col)
		_:
			wing_pts = PackedVector2Array([
				offset + Vector2(-17.0, 2.0),
				offset + Vector2(-28.0, -3.0 + wing_angle * 18.0),
				offset + Vector2(-25.0, 8.0 + wing_angle * 14.0),
				offset + Vector2(-16.0, 10.0),
			])
	if wing_pts.size() >= 3:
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

	# Distinctive skin-specific antenna on top
	var ant_sway := sin(_time * 8.0) * 1.6 - (2.4 if anim_state == AnimState.THRUST else -1.5 if anim_state == AnimState.FALLING else 0.0)
	var ant_base := offset + Vector2(0.0, -17.0)
	var ant_tip := offset + Vector2(ant_sway, -27.0)
	match antenna_style:
		"twin":
			for side in [-1.0, 1.0]:
				var tb := offset + Vector2(side * 6.5, -16.5)
				var tt := offset + Vector2(side * 8.5 + ant_sway * 0.6, -26.0)
				draw_line(tb, tt, outline, 3.8, true)
				draw_line(tb, tt, body_light, 2.0, true)
				draw_circle(tt, 2.8, eye_col if side > 0.0 else core_col)
		"blade", "fin":
			var fin := PackedVector2Array([
				offset + Vector2(-3.5, -17.0),
				offset + Vector2(3.5, -17.0),
				offset + Vector2(-2.0 + ant_sway * 0.7, -28.0),
			])
			draw_colored_polygon(fin, trim)
			fin.append(fin[0])
			draw_polyline(fin, outline, 1.8, true)
			draw_circle(offset + Vector2(-0.5 + ant_sway * 0.5, -24.5), 2.2, eye_col)
		"crown":
			draw_arc(offset + Vector2(0.0, -23.5), 8.5, 0.0, TAU, 18, Color("#fde68a"), 2.0, true)
			draw_circle(offset + Vector2(0.0, -26.5), 3.0, Color("#fffbeb"))
		"horn":
			for side in [-1.0, 1.0]:
				var hpts := PackedVector2Array([
					offset + Vector2(side * 8.0, -15.5),
					offset + Vector2(side * 13.5, -14.0),
					offset + Vector2(side * 14.5, -24.5),
				])
				draw_colored_polygon(hpts, trim)
				hpts.append(hpts[0])
				draw_polyline(hpts, outline, 1.6, true)
		"bolt":
			var bpts := PackedVector2Array([
				offset + Vector2(-1.0, -17.0),
				offset + Vector2(3.5, -22.5),
				offset + Vector2(-1.5, -22.5),
				offset + Vector2(2.0 + ant_sway * 0.4, -29.0),
			])
			draw_polyline(bpts, eye_col, 2.8, true)
		_:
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

	# Chest energy core (unique emblem per skin style!)
	var core_pos := offset + Vector2(0.0, 10.2)
	var core_pulse := 0.85 + 0.15 * sin(_time * 6.0)
	var c_draw := core_col if anim_state != AnimState.DEATH else Color("#ff3b6b")
	draw_circle(core_pos, 5.6, Color(c_draw.r, c_draw.g, c_draw.b, 0.30 * core_pulse))
	match core_style:
		"diamond":
			var dm := PackedVector2Array([
				core_pos + Vector2(0.0, -4.6),
				core_pos + Vector2(4.6, 0.0),
				core_pos + Vector2(0.0, 4.6),
				core_pos + Vector2(-4.6, 0.0),
			])
			draw_colored_polygon(dm, outline)
			var dm2 := PackedVector2Array([
				core_pos + Vector2(0.0, -3.2),
				core_pos + Vector2(3.2, 0.0),
				core_pos + Vector2(0.0, 3.2),
				core_pos + Vector2(-3.2, 0.0),
			])
			draw_colored_polygon(dm2, c_draw)
		"shield":
			var sh := PackedVector2Array([
				core_pos + Vector2(0.0, -4.4),
				core_pos + Vector2(3.9, -2.5),
				core_pos + Vector2(3.2, 2.0),
				core_pos + Vector2(0.0, 4.6),
				core_pos + Vector2(-3.2, 2.0),
				core_pos + Vector2(-3.9, -2.5),
			])
			draw_colored_polygon(sh, c_draw)
		"square":
			draw_rect(Rect2(core_pos - Vector2(3.8, 3.8), Vector2(7.6, 7.6)), outline)
			draw_rect(Rect2(core_pos - Vector2(2.6, 2.6), Vector2(5.2, 5.2)), c_draw)
		"ring":
			draw_circle(core_pos, 4.4, outline)
			draw_arc(core_pos, 3.1, 0.0, TAU, 14, c_draw, 2.0, true)
			draw_circle(core_pos, 1.3, Color.WHITE)
		"star":
			var spts := PackedVector2Array()
			for i in range(8):
				var sa := float(i) * (PI * 0.25) - PI * 0.5
				var sr := 4.8 if i % 2 == 0 else 2.2
				spts.append(core_pos + Vector2(cos(sa), sin(sa)) * sr)
			draw_colored_polygon(spts, c_draw)
		_:
			draw_circle(core_pos, 4.4, outline)
			draw_circle(core_pos, 3.2, c_draw)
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
		# Adorable rosy cheeks for joyful kid-friendly mascot vibe!
		draw_circle(visor_center + Vector2(-8.6, 4.0), 2.3, Color(1.0, 0.45, 0.68, 0.52))
		draw_circle(visor_center + Vector2(9.2, 4.0), 2.3, Color(1.0, 0.45, 0.68, 0.52))
	elif _is_blinking and anim_state != AnimState.THRUST:
		for ep in [eye_left, eye_right]:
			draw_line(ep + Vector2(-3.5, 0.5), ep + Vector2(3.5, 0.5), eye_col, 2.4, true)
	else:
		var er_y := 4.4 if anim_state == AnimState.FALLING else (3.6 if anim_state == AnimState.THRUST else 3.9)
		var er_x := 3.4 if anim_state == AnimState.THRUST else 3.2
		var eye_off := Vector2(0.0, -0.9 if anim_state == AnimState.THRUST else (1.0 if anim_state == AnimState.FALLING else 0.0))
		match eye_style:
			"slit":
				for ep in [eye_left, eye_right]:
					var p: Vector2 = ep + eye_off
					draw_rect(Rect2(p - Vector2(4.0, 1.6), Vector2(8.0, 3.2)), eye_col)
			"bar":
				draw_rect(Rect2(visor_center + Vector2(-8.6, -1.7) + eye_off, Vector2(17.6, 3.4)), eye_col)
				draw_line(visor_center + Vector2(-6.0, -1.1) + eye_off, visor_center + Vector2(6.0, -1.1) + eye_off, Color(1, 1, 1, 0.7), 1.0)
			"angry":
				draw_line(eye_left + Vector2(-3.5, -2.5) + eye_off, eye_left + Vector2(3.5, 1.8) + eye_off, eye_col, 3.0, true)
				draw_line(eye_right + Vector2(3.5, -2.5) + eye_off, eye_right + Vector2(-3.5, 1.8) + eye_off, eye_col, 3.0, true)
			"chevron":
				for ep in [eye_left, eye_right]:
					var p: Vector2 = ep + eye_off
					draw_line(p + Vector2(-2.6, -2.8), p + Vector2(2.6, 0.0), eye_col, 2.5, true)
					draw_line(p + Vector2(2.6, 0.0), p + Vector2(-2.6, 2.8), eye_col, 2.5, true)
			"glitch":
				draw_rect(Rect2(eye_left + eye_off - Vector2(3.5, 2.2), Vector2(7.0, 4.4)), eye_col)
				draw_rect(Rect2(eye_right + eye_off - Vector2(2.8, 3.4), Vector2(5.6, 5.2)), core_col)
				draw_rect(Rect2(eye_right + eye_off - Vector2(3.6, 0.8), Vector2(7.2, 1.6)), eye_col)
			"star":
				for ep in [eye_left, eye_right]:
					var p: Vector2 = ep + eye_off
					var spts := PackedVector2Array()
					for i in range(8):
						var sa := float(i) * (PI * 0.25)
						var sr := 4.0 if i % 2 == 0 else 1.8
						spts.append(p + Vector2(cos(sa), sin(sa)) * sr)
					draw_colored_polygon(spts, eye_col)
			_:
				for ep in [eye_left, eye_right]:
					var p: Vector2 = ep + eye_off
					draw_circle(p, er_x + 2.2, Color(eye_col.r, eye_col.g, eye_col.b, 0.28))
					_draw_ellipse(p, er_x, er_y, eye_col)
					draw_circle(p + Vector2(-1.0, -1.2), 1.3, Color(1, 1, 1, 0.92))

	# Small cute cheek glow dots on visor edges for friendly personality
	if anim_state != AnimState.DEATH:
		var cheek_col := Color(eye_col.r, eye_col.g, eye_col.b, 0.22)
		draw_circle(visor_center + Vector2(-9.6, 3.6), 1.5, cheek_col)
		draw_circle(visor_center + Vector2(10.0, 3.6), 1.5, cheek_col)

	# Energy Shield hex dome overlay (pulses faster in final 1.25s before expiring!)
	if shield_active and anim_state != AnimState.DEATH:
		var expiring_soon := shield_remaining > 0.0 and shield_remaining <= 1.25
		var pulse_freq := 18.0 if expiring_soon else 6.5
		var sh_pulse := 0.88 + 0.12 * sin(_time * pulse_freq)
		var sh_r := 31.0 * sh_pulse
		var sh_col := Color("#ffe066") if (expiring_soon and int(_time * 12.0) % 2 == 0) else Color(0.0, 0.92, 1.0)
		draw_circle(offset, sh_r, Color(sh_col.r, sh_col.g, sh_col.b, 0.11))
		var hex := PackedVector2Array()
		for i in range(6):
			var ha := _time * 0.65 + TAU * float(i) / 6.0
			hex.append(offset + Vector2(cos(ha), sin(ha)) * sh_r)
		hex.append(hex[0])
		draw_polyline(hex, Color(sh_col.r, sh_col.g, sh_col.b, 0.84), 2.3, true)
		draw_arc(offset, sh_r - 3.0, -PI * 0.75, -PI * 0.25, 12, Color(1, 1, 1, 0.58), 2.0, true)

	# Smooth shield expiration ring fade-out
	if shield_expire_flash > 0.0 and anim_state != AnimState.DEATH:
		var ef := shield_expire_flash / 0.38
		draw_arc(offset, 30.0 + (1.0 - ef) * 24.0, 0.0, TAU, 28, Color(0.0, 0.90, 1.0, ef * 0.75), 2.8, true)

	# Brief cyan shatter / damage flash ring
	if damaged_flash > 0.0 and anim_state != AnimState.DEATH:
		var df := damaged_flash / 0.45
		draw_arc(offset, 28.0 + (1.0 - df) * 20.0, 0.0, TAU, 24, Color(0.55, 0.98, 1.0, df * 0.85), 3.0, true)

	# Equipped Coin Shop Cosmetic Accessories (purely visual — never changes hitbox!)
	_draw_cosmetic_accessories(offset, visor_center, eye_left, eye_right, ant_tip)

func _draw_cosmetic_accessories(offset: Vector2, visor_center: Vector2, eye_left: Vector2, eye_right: Vector2, ant_tip: Vector2) -> void:
	# 1. Shoulder decorations
	var sh := _get_cosmetic_style("shoulder")
	if not sh.is_empty():
		var p: Color = sh["primary"]
		var s: Color = sh["secondary"]
		match str(sh.get("style", "")):
			"fins":
				for side in [-1.0, 1.0]:
					var pts := PackedVector2Array([
						offset + Vector2(side * 18.0, -7.0),
						offset + Vector2(side * 30.0, -14.0),
						offset + Vector2(side * 25.0, 0.0),
					])
					draw_colored_polygon(pts, p)
					draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), s, 1.6, true)
			"pauldrons":
				for side in [-1.0, 1.0]:
					_draw_rounded_rect(offset + Vector2(side * 20.5, -5.0), Vector2(11.0, 10.0), 4.0, p, s, 1.8)
			"wings":
				var flap := sin(_time * 7.0) * 3.0
				for side in [-1.0, 1.0]:
					var wp := PackedVector2Array([
						offset + Vector2(side * 16.0, -4.0),
						offset + Vector2(side * 35.0, -16.0 + flap),
						offset + Vector2(side * 32.0, -2.0 + flap * 0.6),
						offset + Vector2(side * 26.0, 6.0),
					])
					draw_colored_polygon(wp, Color(p.r, p.g, p.b, 0.92))
					draw_polyline(PackedVector2Array([wp[0], wp[1], wp[2], wp[3], wp[0]]), s, 1.5, true)
			"jets":
				for side in [-1.0, 1.0]:
					_draw_rounded_rect(offset + Vector2(side * 22.5, -4.0), Vector2(9.0, 16.0), 3.0, p, s, 1.6)
					draw_circle(offset + Vector2(side * 22.5, 6.5), 3.8 + sin(_time * 24.0) * 1.2, s)

	# 2. Custom face expressions overlay
	var fc := _get_cosmetic_style("face")
	if not fc.is_empty() and anim_state != AnimState.DEATH:
		var fp: Color = fc["primary"]
		var fs: Color = fc["secondary"]
		match str(fc.get("style", "")):
			"happy":
				draw_arc(visor_center + Vector2(0.0, 2.2), 5.6, 0.2, PI - 0.2, 12, fp, 2.2, true)
			"wink":
				draw_line(eye_right + Vector2(-3.6, 0.0), eye_right + Vector2(3.6, 0.0), fp, 2.4, true)
				draw_arc(visor_center + Vector2(0.5, 2.6), 4.6, 0.15, PI - 0.15, 10, fs, 2.0, true)
			"smirk":
				draw_line(visor_center + Vector2(-2.0, 4.0), visor_center + Vector2(5.5, 2.2), fp, 2.2, true)
			"blush":
				draw_circle(visor_center + Vector2(-8.4, 3.8), 3.2, Color(fp.r, fp.g, fp.b, 0.62))
				draw_circle(visor_center + Vector2(8.8, 3.8), 3.2, Color(fp.r, fp.g, fp.b, 0.62))
				draw_arc(visor_center + Vector2(0.2, 2.6), 4.0, 0.2, PI - 0.2, 10, fs, 1.8, true)
			"pixel":
				for ep in [eye_left, eye_right]:
					draw_rect(Rect2(ep - Vector2(3.5, 3.5), Vector2(7.0, 7.0)), fp)
					draw_rect(Rect2(ep - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color("#0E1738"))
			"starry":
				for ep in [eye_left, eye_right]:
					var pts := PackedVector2Array()
					for i in range(8):
						var sa := float(i) * (PI * 0.25) + _time * 1.4
						var sr := 5.0 if i % 2 == 0 else 2.2
						pts.append(ep + Vector2(cos(sa), sin(sa)) * sr)
					draw_colored_polygon(pts, fp)

	# 3. Glasses
	var gl := _get_cosmetic_style("glasses")
	if not gl.is_empty():
		var gp: Color = gl["primary"]
		var gs: Color = gl["secondary"]
		match str(gl.get("style", "")):
			"round":
				draw_arc(eye_left, 5.4, 0.0, TAU, 16, gp, 2.0, true)
				draw_arc(eye_right, 5.4, 0.0, TAU, 16, gp, 2.0, true)
				draw_line(eye_left + Vector2(5.0, 0), eye_right + Vector2(-5.0, 0), gp, 2.0)
			"shades":
				draw_rect(Rect2(eye_left - Vector2(5.2, 3.6), Vector2(10.4, 7.2)), Color(gp.r, gp.g, gp.b, 0.92))
				draw_rect(Rect2(eye_right - Vector2(5.2, 3.6), Vector2(10.4, 7.2)), Color(gp.r, gp.g, gp.b, 0.92))
				draw_line(eye_left + Vector2(5.0, -1.0), eye_right + Vector2(-5.0, -1.0), gp, 2.4)
				draw_line(eye_left + Vector2(-3.0, -2.0), eye_left + Vector2(1.5, 2.0), gs, 1.4)
				draw_line(eye_right + Vector2(-3.0, -2.0), eye_right + Vector2(1.5, 2.0), gs, 1.4)
			"visor":
				_draw_rounded_rect(visor_center + Vector2(0.2, 0.0), Vector2(24.0, 9.0), 4.0, Color(gp.r, gp.g, gp.b, 0.45), gs, 2.0)
			"star":
				for ep in [eye_left, eye_right]:
					var sp := PackedVector2Array()
					for i in range(10):
						var a := float(i) * (PI / 5.0) - PI * 0.5
						var r := 6.6 if i % 2 == 0 else 3.2
						sp.append(ep + Vector2(cos(a), sin(a)) * r)
					draw_colored_polygon(sp, Color(gp.r, gp.g, gp.b, 0.85))
					draw_polyline(sp, gs, 1.2, true)
			"holo":
				_draw_rounded_rect(eye_left, Vector2(10.0, 8.0), 2.5, Color(gp.r, gp.g, gp.b, 0.35), gp, 1.8)
				_draw_rounded_rect(eye_right, Vector2(10.0, 8.0), 2.5, Color(gs.r, gs.g, gs.b, 0.35), gs, 1.8)
				draw_line(eye_left + Vector2(5, 0), eye_right + Vector2(-5, 0), gp, 1.8)

	# 4. Antenna addon
	var an := _get_cosmetic_style("antenna")
	if not an.is_empty():
		var ap: Color = an["primary"]
		var as_col: Color = an["secondary"]
		match str(an.get("style", "")):
			"spring":
				var pts := PackedVector2Array()
				for i in range(6):
					pts.append(offset + Vector2(sin(float(i) * 2.1 + _time * 6.0) * 4.2, -17.0 - float(i) * 2.6))
				draw_polyline(pts, ap, 2.4, true)
				draw_circle(pts[pts.size() - 1], 4.2, as_col)
			"heart":
				var hc := ant_tip + Vector2(0, -5.0 + sin(_time * 5.0) * 1.6)
				draw_circle(hc + Vector2(-2.6, 0), 3.0, ap)
				draw_circle(hc + Vector2(2.6, 0), 3.0, ap)
				draw_colored_polygon(PackedVector2Array([hc + Vector2(-5.4, 0.5), hc + Vector2(5.4, 0.5), hc + Vector2(0, 6.2)]), ap)
			"dish":
				draw_arc(ant_tip + Vector2(0, -2.0), 8.0, PI * 0.1, PI * 0.9, 12, ap, 2.6, true)
				draw_circle(ant_tip + Vector2(0, -7.0), 2.4, as_col)
			"tesla":
				var tc := ant_tip + Vector2(0, -4.0)
				draw_circle(tc, 6.5, Color(ap.r, ap.g, ap.b, 0.30))
				draw_circle(tc, 3.6, as_col)
				var ang := _time * 9.0
				draw_line(tc, tc + Vector2(cos(ang), sin(ang)) * 9.0, ap, 1.8)
				draw_line(tc, tc + Vector2(cos(ang + 2.4), sin(ang + 2.4)) * 9.0, as_col, 1.8)

	# 5. Hats (drawn over top of body!)
	var ht := _get_cosmetic_style("hat")
	if not ht.is_empty():
		var hp: Color = ht["primary"]
		var hs: Color = ht["secondary"]
		match str(ht.get("style", "")):
			"cap":
				draw_arc(offset + Vector2(0.0, -14.0), 15.0, PI, TAU, 14, hp, 9.0, true)
				draw_rect(Rect2(offset + Vector2(-4.0, -15.5), Vector2(24.0, 4.5)), hs)
			"beanie":
				draw_arc(offset + Vector2(0.0, -13.0), 14.5, PI, TAU, 14, hp, 10.0, true)
				draw_rect(Rect2(offset + Vector2(-16.0, -15.0), Vector2(32.0, 5.0)), hp.darkened(0.2))
				draw_circle(offset + Vector2(0.0, -25.0), 4.6, hs)
			"wizard":
				var wiz := PackedVector2Array([
					offset + Vector2(-16.0, -13.5),
					offset + Vector2(16.0, -13.5),
					offset + Vector2(-2.0, -40.0),
				])
				draw_colored_polygon(wiz, hp)
				draw_rect(Rect2(offset + Vector2(-20.0, -16.0), Vector2(40.0, 4.5)), hp.darkened(0.18))
				draw_circle(offset + Vector2(-1.0, -24.0), 3.0, hs)
			"tophat":
				draw_rect(Rect2(offset + Vector2(-20.0, -17.0), Vector2(40.0, 4.5)), hp)
				draw_rect(Rect2(offset + Vector2(-12.5, -36.0), Vector2(25.0, 20.0)), hp)
				draw_rect(Rect2(offset + Vector2(-12.5, -21.5), Vector2(25.0, 4.5)), hs)
			"crown":
				var cr := PackedVector2Array([
					offset + Vector2(-14.0, -13.0),
					offset + Vector2(-16.0, -29.0),
					offset + Vector2(-7.0, -20.5),
					offset + Vector2(0.0, -32.0),
					offset + Vector2(7.0, -20.5),
					offset + Vector2(16.0, -29.0),
					offset + Vector2(14.0, -13.0),
				])
				draw_colored_polygon(cr, hp)
				draw_polyline(PackedVector2Array([cr[0], cr[1], cr[2], cr[3], cr[4], cr[5], cr[6], cr[0]]), Color("#78350F"), 1.8, true)
				draw_circle(offset + Vector2(0.0, -19.5), 2.8, hs)

	# 6. Special Ornaments
	var orn := _get_cosmetic_style("ornament")
	if not orn.is_empty():
		var op: Color = orn["primary"]
		var os: Color = orn["secondary"]
		match str(orn.get("style", "")):
			"bowtie":
				var bc := offset + Vector2(0.0, 9.2)
				draw_colored_polygon(PackedVector2Array([bc, bc + Vector2(-8.0, -4.5), bc + Vector2(-8.0, 4.5)]), op)
				draw_colored_polygon(PackedVector2Array([bc, bc + Vector2(8.0, -4.5), bc + Vector2(8.0, 4.5)]), op)
				draw_circle(bc, 2.8, os)
			"medal":
				var mc := offset + Vector2(-10.0, 10.0)
				draw_line(offset + Vector2(-12.0, 4.0), mc, os, 2.4)
				draw_line(offset + Vector2(-8.0, 4.0), mc, os, 2.4)
				draw_circle(mc, 4.8, op)
				draw_circle(mc, 2.2, os)
			"halo":
				var hc := offset + Vector2(0.0, -34.0 + sin(_time * 4.0) * 1.8)
				draw_arc(hc, 13.0, 0.0, TAU, 24, Color(op.r, op.g, op.b, 0.90), 3.0, true)
			"orbit":
				var a := _time * 2.1
				var pp := offset + Vector2(cos(a) * 32.0, sin(a) * 14.0 - 6.0)
				draw_arc(pp, 6.2, 0.0, PI, 10, os, 1.8, true)
				draw_circle(pp, 4.0, op)
				draw_arc(pp, 6.2, PI, TAU, 10, os, 1.4, true)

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
