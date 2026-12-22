class_name MotionTrail
extends Node2D

## Lightweight world-space dynamic ribbon trail + gravity-flip VFX system.
## Supports all 8 Coin Shop Movement Trails and all 6 Gravity Flip Effects.
## Respects trail_intensity, effects_quality, and reduced_motion settings.

const MAX_POINTS := 34
const MAX_PULSES := 10

var trail_color: Color = Color("#00e5ff")
var secondary_color: Color = Color("#ffffff")
var trail_style_override: String = ""
var flip_style_override: String = ""

var _points: Array[Vector2] = []
var _pulses: Array[Dictionary] = []
var _active: bool = false
var _sample_accum: float = 0.0
var _time: float = 0.0

func set_colors(primary: Color, secondary: Color = Color.WHITE) -> void:
	trail_color = primary
	secondary_color = secondary

func _get_trail_style() -> String:
	if not trail_style_override.is_empty():
		return trail_style_override
	if SaveManager != null and CosmeticCatalog != null:
		var item := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("trail"))
		if not item.is_empty():
			return str(item.get("style", "default"))
	return "default"

func _get_flip_style() -> String:
	if not flip_style_override.is_empty():
		return flip_style_override
	if SaveManager != null and CosmeticCatalog != null:
		var item := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("flip"))
		if not item.is_empty():
			return str(item.get("style", "default"))
	return "default"

func set_active(on: bool) -> void:
	_active = on
	if not on:
		_points.clear()
		_pulses.clear()
		queue_redraw()

func add_point(world_pos: Vector2, delta: float) -> void:
	if not _active:
		return
	_time += delta
	var tr_setting := str(SaveManager.data.get("trail_intensity", "high"))
	var reduced := bool(SaveManager.data.get("reduced_motion", false))
	var max_pts := 10 if (reduced or tr_setting == "low") else (20 if tr_setting == "medium" else MAX_POINTS)

	_sample_accum += delta
	if _sample_accum >= 0.016 or _points.is_empty():
		_sample_accum = 0.0
		_points.append(world_pos)
		while _points.size() > max_pts:
			_points.pop_front()

	var i := _pulses.size() - 1
	while i >= 0:
		var p: Dictionary = _pulses[i]
		p["age"] = float(p["age"]) + delta
		if float(p["age"]) >= float(p["life"]):
			_pulses.remove_at(i)
		i -= 1
	queue_redraw()

func emit_flip_pulse(world_pos: Vector2, rising: bool) -> void:
	if not _active or bool(SaveManager.data.get("reduced_motion", false)):
		return
	if str(SaveManager.data.get("effects_quality", "high")) == "low":
		return
	if _pulses.size() >= MAX_PULSES:
		_pulses.pop_front()
	var fstyle := _get_flip_style()
	var col := trail_color if rising else secondary_color.lerp(trail_color, 0.5)
	if CosmeticCatalog != null:
		var fitem := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("flip"))
		if not fitem.is_empty() and fstyle != "default":
			col = fitem["primary"]
	_pulses.append({
		"pos": world_pos,
		"age": 0.0,
		"life": 0.36 if fstyle != "default" else 0.30,
		"col": col,
		"style": fstyle,
		"rising": rising,
	})

func _draw() -> void:
	var n := _points.size()
	var tstyle := _get_trail_style()
	var tr_setting := str(SaveManager.data.get("trail_intensity", "high"))
	var alpha_scale := 0.35 if tr_setting == "low" else (0.68 if tr_setting == "medium" else 0.95)
	var eff := str(SaveManager.data.get("effects_quality", "high"))
	var do_glow := (eff != "low")

	if n >= 2:
		var p_col := trail_color
		var s_col := secondary_color
		match tstyle:
			"fire":
				p_col = Color("#FF6B00"); s_col = Color("#FFE066")
			"ice":
				p_col = Color("#7CE8FF"); s_col = Color("#FFFFFF")
			"electric":
				p_col = Color("#38F9FF"); s_col = Color("#FDE047")
			"galaxy":
				p_col = Color("#C084FC"); s_col = Color("#38BDF8")
			"golden":
				p_col = Color("#FFD166"); s_col = Color("#FFFBEB")
			"shadow":
				p_col = Color("#4C1D95"); s_col = Color("#A855F7")
			"pixel":
				p_col = Color("#00FF88"); s_col = Color("#FDE047")

		for i in range(1, n):
			var t := float(i) / float(n)
			var p0 := to_local(_points[i - 1])
			var p1 := to_local(_points[i])
			var w := lerpf(1.8, 13.0, t)

			if tstyle == "pixel":
				var sz := lerpf(4.0, 12.0, t)
				draw_rect(Rect2(p1 - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz)), Color(p_col.r, p_col.g, p_col.b, 0.78 * t * alpha_scale))
				if i % 3 == 0:
					draw_rect(Rect2(p1 + Vector2(-sz * 0.25, sz * 0.55), Vector2(sz * 0.5, sz * 0.5)), Color(s_col.r, s_col.g, s_col.b, 0.65 * t * alpha_scale))
				continue

			var seg_p := p_col
			if tstyle == "rainbow":
				seg_p = Color.from_hsv(fposmod(_time * 0.8 + t * 0.9, 1.0), 0.88, 1.0, 1.0)
			elif tstyle == "electric":
				var jitter := sin(_time * 40.0 + float(i) * 3.1) * 5.0 * (1.0 - t * 0.4)
				p1.y += jitter

			if do_glow:
				draw_line(p0, p1, Color(seg_p.r, seg_p.g, seg_p.b, 0.22 * t * alpha_scale), w * 1.95, true)
			draw_line(p0, p1, Color(seg_p.r, seg_p.g, seg_p.b, 0.76 * t * alpha_scale), w * 0.78, true)
			draw_line(p0, p1, Color(s_col.r, s_col.g, s_col.b, 0.86 * t * alpha_scale), maxf(1.2, w * 0.28), true)

			if tstyle == "galaxy" and i % 4 == 0:
				draw_circle(p1 + Vector2(sin(float(i) * 2.7) * 9.0, cos(float(i) * 3.1) * 9.0), 2.2 * t, Color(1, 1, 1, 0.8 * t))
			elif tstyle == "golden" and i % 4 == 0:
				draw_circle(p1 + Vector2(cos(float(i) * 2.3) * 8.0, sin(float(i) * 1.9) * 8.0), 2.6 * t, Color("#FFFBEB", 0.9 * t))
			elif tstyle == "ice" and i % 4 == 0:
				var sp := p1 + Vector2(sin(float(i) * 3.4) * 8.0, cos(float(i) * 2.2) * 8.0)
				draw_circle(sp, 2.2 * t, Color("#E0F7FF", 0.8 * t))
			elif tstyle == "fire" and i % 3 == 0:
				var fp := p1 + Vector2(cos(float(i) * 4.1) * 6.0, -5.0 * t + sin(_time * 16.0 + float(i)) * 4.0)
				draw_circle(fp, 3.0 * t, Color("#FFE066", 0.75 * t))

	for p in _pulses:
		var ratio := float(p["age"]) / maxf(0.01, float(p["life"]))
		var c: Color = p["col"]
		var lp := to_local(p["pos"])
		var fade := 1.0 - ratio
		var fs := str(p.get("style", "default"))
		match fs:
			"bubble":
				for b in range(5):
					var ba := float(b) * (TAU / 5.0) + ratio * 0.6
					var bp := lp + Vector2(cos(ba), sin(ba)) * lerpf(8.0, 38.0, ratio)
					draw_arc(bp, lerpf(4.0, 8.0, fade), 0.0, TAU, 10, Color(c.r, c.g, c.b, fade * 0.9), 2.0, true)
			"energy":
				var r := lerpf(10.0, 50.0, ratio)
				draw_arc(lp, r, 0.0, TAU, 24, Color(c.r, c.g, c.b, fade * 0.85), maxf(1.2, fade * 4.0), true)
				for k in range(8):
					var ka := float(k) * (TAU / 8.0)
					draw_line(lp + Vector2(cos(ka), sin(ka)) * (r * 0.5), lp + Vector2(cos(ka), sin(ka)) * (r * 1.1), Color(1, 1, 1, fade * 0.75), 2.0)
			"electric":
				for k in range(4):
					var ea := float(k) * (PI * 0.5) + ratio * 1.8
					var d := Vector2(cos(ea), sin(ea))
					var perp := Vector2(-d.y, d.x)
					var len_e := lerpf(14.0, 44.0, ratio)
					draw_polyline(PackedVector2Array([
						lp + d * 8.0,
						lp + d * (len_e * 0.5) + perp * 7.0,
						lp + d * len_e - perp * 5.0,
					]), Color(c.r, c.g, c.b, fade * 0.95), 2.4, true)
			"star":
				var sr := lerpf(14.0, 52.0, ratio)
				var spts := PackedVector2Array()
				for k in range(10):
					var sa := float(k) * (PI / 5.0) - PI * 0.5 + ratio * 1.2
					var rad := sr if k % 2 == 0 else sr * 0.45
					spts.append(lp + Vector2(cos(sa), sin(sa)) * rad)
				spts.append(spts[0])
				draw_polyline(spts, Color(c.r, c.g, c.b, fade * 0.92), 2.6, true)
			"lightning":
				var dir_y := -1.0 if bool(p.get("rising", true)) else 1.0
				for side in [-1.0, 1.0]:
					var lpts := PackedVector2Array([
						lp + Vector2(side * 10.0, 0),
						lp + Vector2(side * 22.0, dir_y * 18.0 * ratio),
						lp + Vector2(side * 12.0, dir_y * 34.0 * ratio),
						lp + Vector2(side * 28.0, dir_y * 54.0 * ratio),
					])
					draw_polyline(lpts, Color("#FDE047", fade * 0.95), 2.8, true)
			"cosmic":
				var r1 := lerpf(14.0, 58.0, ratio)
				draw_arc(lp, r1, 0.0, TAU, 28, Color("#C084FC", fade * 0.85), maxf(1.5, fade * 4.5), true)
				draw_arc(lp, r1 * 0.68, ratio * 3.0, ratio * 3.0 + PI * 1.4, 18, Color("#FF2BD6", fade * 0.85), 2.6, true)
				draw_arc(lp, r1 * 0.42, -ratio * 4.0, -ratio * 4.0 + PI * 1.3, 14, Color("#38BDF8", fade * 0.85), 2.2, true)
			_:
				var r := lerpf(12.0, 44.0, ratio)
				draw_arc(lp, r, 0.0, TAU, 24, Color(c.r, c.g, c.b, fade * 0.75), maxf(1.0, fade * 3.5), true)
