class_name MotionTrail
extends Node2D

## Lightweight world-space dynamic ribbon trail + gravity-switch energy pulse rings.
## Respects trail_intensity, effects_quality, and reduced_motion settings with zero allocations per ring.

const MAX_POINTS := 34
const MAX_PULSES := 8

var trail_color: Color = Color("#00e5ff")
var secondary_color: Color = Color("#ffffff")
var _points: Array[Vector2] = []
var _pulses: Array[Dictionary] = []
var _active: bool = false
var _sample_accum: float = 0.0

func set_colors(primary: Color, secondary: Color = Color.WHITE) -> void:
	trail_color = primary
	secondary_color = secondary

func set_active(on: bool) -> void:
	_active = on
	if not on:
		_points.clear()
		_pulses.clear()
		queue_redraw()

func add_point(world_pos: Vector2, delta: float) -> void:
	if not _active:
		return
	var tr_setting := str(SaveManager.data.get("trail_intensity", "high"))
	var reduced := bool(SaveManager.data.get("reduced_motion", false))
	var max_pts := 10 if (reduced or tr_setting == "low") else (20 if tr_setting == "medium" else MAX_POINTS)

	_sample_accum += delta
	if _sample_accum >= 0.016 or _points.is_empty():
		_sample_accum = 0.0
		_points.append(world_pos)
		while _points.size() > max_pts:
			_points.pop_front()

	# Age pulse rings in-place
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
	_pulses.append({
		"pos": world_pos,
		"age": 0.0,
		"life": 0.30,
		"col": trail_color if rising else secondary_color.lerp(trail_color, 0.5),
	})

func _draw() -> void:
	var n := _points.size()
	if n >= 2:
		var tr_setting := str(SaveManager.data.get("trail_intensity", "high"))
		var alpha_scale := 0.35 if tr_setting == "low" else (0.68 if tr_setting == "medium" else 0.95)
		var eff := str(SaveManager.data.get("effects_quality", "high"))
		var do_glow := (eff != "low")
		for i in range(1, n):
			var t := float(i) / float(n)
			var p0 := to_local(_points[i - 1])
			var p1 := to_local(_points[i])
			var w := lerpf(1.8, 12.0, t)
			if do_glow:
				draw_line(p0, p1, Color(trail_color.r, trail_color.g, trail_color.b, 0.20 * t * alpha_scale), w * 1.9, true)
			draw_line(p0, p1, Color(trail_color.r, trail_color.g, trail_color.b, 0.72 * t * alpha_scale), w * 0.75, true)
			draw_line(p0, p1, Color(secondary_color.r, secondary_color.g, secondary_color.b, 0.85 * t * alpha_scale), maxf(1.2, w * 0.28), true)

	for p in _pulses:
		var ratio := float(p["age"]) / maxf(0.01, float(p["life"]))
		var c: Color = p["col"]
		var lp := to_local(p["pos"])
		var r := lerpf(12.0, 44.0, ratio)
		draw_arc(lp, r, 0.0, TAU, 24, Color(c.r, c.g, c.b, (1.0 - ratio) * 0.75), maxf(1.0, (1.0 - ratio) * 3.5), true)
