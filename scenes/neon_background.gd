class_name NeonBackground
extends Node2D

## Unified lightweight 2D parallax renderer for all 10 distinct GRAVITY FLIP worlds.
## Uses pure CanvasItem vector primitives for locked 60 FPS on Intel UHD graphics
## and modest Android devices while making every level visually unmistakable.

@export var theme_id: int = 1:
	set(value):
		var raw_id := clampi(value, 1, 200)
		if raw_id <= 10:
			theme_id = raw_id
		elif raw_id == 200:
			theme_id = 10
		else:
			var w := WorldThemes.get_world_id(raw_id)
			theme_id = int(WorldThemes.get_world_meta(w)["bg_style"])
		_theme = WorldThemes.get_theme(raw_id)
		_generate_world_layers()
		queue_redraw()

@export var auto_scroll_speed: float = 55.0
@export var use_manual_scroll: bool = false
@export var manual_scroll_x: float = 0.0

var _theme: Dictionary = {}
var _time := 0.0
var _scroll := 0.0

var _far_items: Array[Dictionary] = []
var _mid_items: Array[Dictionary] = []
var _stars: Array[Dictionary] = []
var _motes: Array[Dictionary] = []
var _extra_items: Array[Dictionary] = []

const SKY_W := 540.0
const SKY_H := 960.0
const TOP_Y := 116.0
const BOT_Y := 876.0

func _ready() -> void:
	_theme = WorldThemes.get_theme(theme_id)
	_generate_world_layers()

func set_theme_id(new_id: int) -> void:
	theme_id = new_id

func set_custom_theme(custom_theme: Dictionary) -> void:
	_theme = custom_theme.duplicate(true)
	theme_id = clampi(int(custom_theme.get("bg_style", 1)), 1, 13)
	_generate_world_layers()
	queue_redraw()

func _generate_world_layers() -> void:
	if _theme.is_empty():
		_theme = WorldThemes.get_theme(theme_id)
	_far_items.clear()
	_mid_items.clear()
	_stars.clear()
	_motes.clear()
	_extra_items.clear()

	var rng := RandomNumberGenerator.new()
	rng.seed = 202600 + theme_id * 97

	var p_col: Color = _theme["primary"]
	var s_col: Color = _theme["secondary"]
	var pt_a: Color = _theme["particle_col"]
	var pt_b: Color = _theme["particle_alt"]

	# Background stars / specks
	var star_count := 62 if theme_id == 3 else (46 if theme_id == 10 else 28)
	for i in range(star_count):
		_stars.append({
			"x": rng.randf_range(0.0, SKY_W),
			"y": rng.randf_range(24.0, 860.0 if theme_id in [3, 10] else 580.0),
			"r": rng.randf_range(0.9, 2.6),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(1.0, 3.2),
			"col": p_col if rng.randf() < 0.6 else s_col,
		})

	# Far parallax layer (wraps every 720px)
	var x := 0.0
	while x < 720.0:
		var w := rng.randf_range(48.0, 96.0)
		var h := rng.randf_range(190.0, 410.0)
		_far_items.append({
			"x": x,
			"w": w,
			"h": h,
			"seed": rng.randf(),
			"spire": rng.randf() < 0.42,
			"spire_h": rng.randf_range(26.0, 68.0),
			"col": p_col if rng.randf() < 0.58 else s_col,
			"alt_y": rng.randf_range(170.0, 560.0),
		})
		x += w + rng.randf_range(8.0, 26.0)

	# Mid parallax layer (wraps every 860px)
	x = 0.0
	while x < 860.0:
		var w := rng.randf_range(58.0, 118.0)
		var h := rng.randf_range(140.0, 310.0)
		var bands: Array[float] = []
		var row_y := 22.0
		while row_y < h - 26.0:
			if rng.randf() < 0.48:
				bands.append(row_y)
			row_y += rng.randf_range(18.0, 32.0)
		_mid_items.append({
			"x": x,
			"w": w,
			"h": h,
			"bands": bands,
			"col": p_col if rng.randf() < 0.56 else s_col,
			"seed": rng.randf(),
			"alt_y": rng.randf_range(210.0, 690.0),
		})
		x += w + rng.randf_range(12.0, 34.0)

	# Extra landmarks/traces for worlds with rich repeating motifs
	for i in range(12):
		_extra_items.append({
			"x": rng.randf_range(0.0, 760.0),
			"y": rng.randf_range(150.0, 820.0),
			"len": rng.randf_range(70.0, 180.0),
			"dir": 1.0 if rng.randf() < 0.5 else -1.0,
			"h": rng.randf_range(35.0, 95.0),
			"col": p_col if i % 2 == 0 else s_col,
			"phase": rng.randf_range(0.0, TAU),
		})

	# Theme-specific atmospheric particles
	var p_count := 26 if theme_id in [4, 5, 8, 10] else 20
	for i in range(p_count):
		var vy := -18.0
		var vx := -10.0
		match theme_id:
			4: # Inferno rising sparks
				vy = rng.randf_range(-62.0, -24.0)
				vx = rng.randf_range(-16.0, 8.0)
			5: # Frozen falling snow
				vy = rng.randf_range(26.0, 64.0)
				vx = rng.randf_range(-24.0, -6.0)
			6: # Golden floating sanctum dust
				vy = rng.randf_range(-14.0, -4.0)
				vx = rng.randf_range(-8.0, 8.0)
			7: # Toxic rising bio bubbles
				vy = rng.randf_range(-34.0, -14.0)
				vx = rng.randf_range(-8.0, 8.0)
			8: # Aqua rising bubbles
				vy = rng.randf_range(-44.0, -18.0)
				vx = rng.randf_range(-12.0, 4.0)
			9: # Glitch fast horizontal bits
				vy = rng.randf_range(-6.0, 6.0)
				vx = rng.randf_range(-90.0, -35.0)
			10: # Singularity drifting golden embers
				vy = rng.randf_range(-26.0, 12.0)
				vx = rng.randf_range(-22.0, -6.0)
			_:
				vy = rng.randf_range(-18.0, -6.0)
				vx = rng.randf_range(-12.0, -4.0)

		_motes.append({
			"x": rng.randf_range(0.0, SKY_W),
			"y": rng.randf_range(TOP_Y + 8.0, BOT_Y - 8.0),
			"vx": vx,
			"vy": vy,
			"r": rng.randf_range(1.6, 5.2 if theme_id in [7, 8] else 3.2),
			"a": rng.randf_range(0.24, 0.62),
			"phase": rng.randf_range(0.0, TAU),
			"col": pt_a if rng.randf() < 0.65 else pt_b,
		})

func _process(delta: float) -> void:
	var reduced := bool(SaveManager.data.get("reduced_motion", false))
	var motion_mult := 0.35 if reduced else 1.0
	_time += delta * motion_mult
	if use_manual_scroll:
		_scroll = manual_scroll_x
	else:
		_scroll += auto_scroll_speed * delta * motion_mult

	for m in _motes:
		var sway := sin(_time * 2.2 + float(m["phase"])) * (14.0 if theme_id in [5, 8] else 4.0)
		m["x"] += (float(m["vx"]) + sway * 0.4 - (auto_scroll_speed * 0.12 if not use_manual_scroll else 10.0)) * delta * motion_mult
		m["y"] += float(m["vy"]) * delta * motion_mult
		if float(m["x"]) < -14.0:
			m["x"] = SKY_W + 14.0
		elif float(m["x"]) > SKY_W + 14.0:
			m["x"] = -14.0
		if float(m["y"]) < TOP_Y + 4.0:
			m["y"] = BOT_Y - 8.0
		elif float(m["y"]) > BOT_Y - 4.0:
			m["y"] = TOP_Y + 8.0
	queue_redraw()

func _draw() -> void:
	if _theme.is_empty():
		_theme = WorldThemes.get_theme(theme_id)

	_draw_sky_gradient()

	match theme_id:
		1: _draw_neon_city()
		2: _draw_cyber_circuit()
		3: _draw_cosmic_void()
		4: _draw_inferno_core()
		5: _draw_frozen_realm()
		6: _draw_golden_temple()
		7: _draw_toxic_lab()
		8: _draw_aqua_dimension()
		9: _draw_glitch_world()
		10: _draw_final_singularity()
		11: _draw_candy_kingdom()
		12: _draw_jungle_adventure()
		13: _draw_dream_dimension()
		_: _draw_neon_city()

	_draw_particles()

	# Optional Accessibility: High Contrast dims background subtly so player & hazards pop crisply
	if bool(SaveManager.data.get("high_contrast", false)):
		draw_rect(Rect2(0, TOP_Y, SKY_W, BOT_Y - TOP_Y), Color(0.0, 0.0, 0.0, 0.28))

func _draw_sky_gradient() -> void:
	var c_top: Color = _theme["sky_top"]
	var c_mid: Color = _theme["sky_mid"]
	var c_bot: Color = _theme["sky_bot"]
	var h_glow: Color = _theme["horizon_glow"]

	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(SKY_W, 0), Vector2(SKY_W, SKY_H * 0.56), Vector2(0, SKY_H * 0.56)]),
		PackedColorArray([c_top, c_top, c_mid, c_mid])
	)
	draw_polygon(
		PackedVector2Array([Vector2(0, SKY_H * 0.56), Vector2(SKY_W, SKY_H * 0.56), Vector2(SKY_W, SKY_H), Vector2(0, SKY_H)]),
		PackedColorArray([c_mid, c_mid, c_bot, c_bot])
	)
	# Controlled horizon atmospheric band
	for i in range(3):
		var gh := 180.0 - float(i) * 44.0
		draw_rect(Rect2(0, 700.0 - gh * 0.5, SKY_W, gh), Color(h_glow.r, h_glow.g, h_glow.b, 0.045 + float(i) * 0.02))

func _draw_stars(alpha_mult: float = 0.55) -> void:
	for s in _stars:
		var pulse := 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * float(s["speed"]) + float(s["phase"])))
		var c: Color = s["col"]
		draw_circle(Vector2(s["x"], s["y"]), float(s["r"]), Color(c.r, c.g, c.b, pulse * alpha_mult))

func _draw_particles() -> void:
	var hollow_bubbles := theme_id in [7, 8]
	for m in _motes:
		var c: Color = m["col"]
		var pos := Vector2(m["x"], m["y"])
		var r := float(m["r"])
		var a := float(m["a"])
		if hollow_bubbles:
			draw_arc(pos, r, 0.0, TAU, 12, Color(c.r, c.g, c.b, a * 0.9), 1.4, true)
			draw_circle(pos + Vector2(-r * 0.3, -r * 0.3), maxf(1.0, r * 0.28), Color(1, 1, 1, a * 0.8))
		elif theme_id == 9:
			draw_rect(Rect2(pos.x, pos.y, r * 4.2, maxf(2.0, r * 0.7)), Color(c.r, c.g, c.b, a * 0.75))
		else:
			draw_circle(pos, r * 2.1, Color(c.r, c.g, c.b, a * 0.20))
			draw_circle(pos, r, Color(c.r, c.g, c.b, a))

# ==============================================================================
# 01: NEON CITY — Electric cyan/blue/purple skyline with synth moon
# ==============================================================================
func _draw_neon_city() -> void:
	var p_col: Color = _theme["primary"]
	var moon := Vector2(416, 232)
	draw_circle(moon, 94.0, Color(0.32, 0.16, 0.68, 0.08))
	draw_circle(moon, 60.0, Color(0.18, 0.42, 0.85, 0.11))
	draw_arc(moon, 46.0, 0.0, TAU, 48, Color(p_col.r, p_col.g, p_col.b, 0.22), 1.6, true)
	_draw_stars(0.55)

	var far_off := fposmod(_scroll * 0.12, 720.0)
	for rep in range(2):
		var bx0 := -far_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"])
			if bx + bw < -10 or bx > SKY_W + 10:
				continue
			var bh := float(b["h"])
			var ty := BOT_Y - bh
			draw_rect(Rect2(bx, ty, bw, bh), Color("#0b1230"))
			if bool(b["spire"]):
				var sx := bx + bw * 0.5
				var sh := float(b["spire_h"])
				draw_line(Vector2(sx, ty), Vector2(sx, ty - sh), Color("#1d326e"), 2.0)
				var ac: Color = b["col"]
				var blink := 0.4 + 0.6 * (0.5 + 0.5 * sin(_time * 2.5 + bx * 0.1))
				draw_circle(Vector2(sx, ty - sh), 2.6, Color(ac.r, ac.g, ac.b, 0.65 * blink))
			draw_line(Vector2(bx, ty), Vector2(bx + bw, ty), Color(0.22, 0.42, 0.82, 0.32), 1.5)

	var mid_off := fposmod(_scroll * 0.28, 860.0)
	for rep in range(2):
		var bx0 := -mid_off + float(rep) * 860.0
		for b in _mid_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"])
			if bx + bw < -10 or bx > SKY_W + 10:
				continue
			var bh := float(b["h"])
			var ty := BOT_Y - bh
			draw_rect(Rect2(bx, ty, bw, bh), Color("#0e1639"))
			var ac: Color = b["col"]
			draw_line(Vector2(bx + 2, ty + 1), Vector2(bx + bw - 2, ty + 1), Color(ac.r, ac.g, ac.b, 0.42), 2.0)
			for ry in b["bands"]:
				draw_rect(Rect2(bx + 10, ty + float(ry), bw - 20, 3.0), Color(ac.r, ac.g, ac.b, 0.14))

# ==============================================================================
# 02: CYBER CIRCUIT — Matrix green PCB traces, CPU chips, traveling data pulses
# ==============================================================================
func _draw_cyber_circuit() -> void:
	var g: Color = _theme["primary"]
	var t: Color = _theme["secondary"]

	# Fine digital motherboard grid
	var g_off := fposmod(_scroll * 0.22, 54.0)
	var gx := -g_off
	while gx < SKY_W + 54.0:
		draw_line(Vector2(gx, TOP_Y), Vector2(gx, BOT_Y), Color(g.r, g.g, g.b, 0.055), 1.0)
		gx += 54.0
	var gy := TOP_Y
	while gy < BOT_Y:
		draw_line(Vector2(0, gy), Vector2(SKY_W, gy), Color(t.r, t.g, t.b, 0.05), 1.0)
		gy += 54.0

	# Far PCB trace pathways with moving electric data packets
	var off := fposmod(_scroll * 0.18, 760.0)
	for rep in range(2):
		var bx := -off + float(rep) * 760.0
		for tr in _extra_items:
			var x0 := bx + float(tr["x"])
			var y0 := float(tr["y"])
			var l := float(tr["len"])
			var dy := float(tr["h"]) * float(tr["dir"])
			var c: Color = tr["col"]
			var p1 := Vector2(x0, y0)
			var p2 := Vector2(x0 + l * 0.45, y0)
			var p3 := Vector2(x0 + l * 0.65, y0 + dy)
			var p4 := Vector2(x0 + l, y0 + dy)
			var poly := PackedVector2Array([p1, p2, p3, p4])
			draw_polyline(poly, Color(c.r, c.g, c.b, 0.22), 2.4, true)
			draw_circle(p1, 4.0, Color(c.r, c.g, c.b, 0.35))
			draw_circle(p4, 4.0, Color(c.r, c.g, c.b, 0.35))
			# Traveling data pulse dot
			var u := fposmod(_time * 0.65 + float(tr["phase"]), 1.0)
			var dot_p := p1.lerp(p2, u * 3.0) if u < 0.33 else (p2.lerp(p3, (u - 0.33) * 3.0) if u < 0.66 else p3.lerp(p4, (u - 0.66) * 3.0))
			draw_circle(dot_p, 4.2, Color(0.85, 1.0, 0.9, 0.78))

	# Mid CPU microchip monoliths with side pins
	var m_off := fposmod(_scroll * 0.32, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for b in _mid_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 0.85
			if bx + bw < -20 or bx > SKY_W + 20:
				continue
			var bh := minf(float(b["h"]) * 0.55, 140.0)
			var ty := float(b["alt_y"])
			var r := Rect2(bx, ty, bw, bh)
			draw_rect(r, Color(0.03, 0.14, 0.09, 0.82))
			draw_rect(r, Color(g.r, g.g, g.b, 0.26), false, 2.0)
			# Side IC pins
			var py := ty + 14.0
			while py < ty + bh - 12.0:
				draw_line(Vector2(bx - 10, py), Vector2(bx, py), Color(g.r, g.g, g.b, 0.25), 2.0)
				draw_line(Vector2(bx + bw, py), Vector2(bx + bw + 10, py), Color(g.r, g.g, g.b, 0.25), 2.0)
				py += 16.0
			# Core die square
			draw_rect(r.grow(-18.0), Color(t.r, t.g, t.b, 0.14))

# ==============================================================================
# 03: COSMIC VOID — Deep space nebulae, ringed gas giant planet, comets
# ==============================================================================
func _draw_cosmic_void() -> void:
	var p_col: Color = _theme["primary"]
	var s_col: Color = _theme["secondary"]

	# Soft multi-layered nebula clouds
	var n_off := fposmod(_scroll * 0.05, 540.0)
	draw_circle(Vector2(fposmod(160.0 - n_off, 700.0) - 80.0, 290.0), 180.0, Color(0.45, 0.12, 0.72, 0.11))
	draw_circle(Vector2(fposmod(420.0 - n_off, 700.0) - 80.0, 620.0), 210.0, Color(0.85, 0.20, 0.56, 0.09))
	draw_circle(Vector2(fposmod(280.0 - n_off, 700.0) - 80.0, 470.0), 130.0, Color(0.24, 0.32, 0.85, 0.09))

	_draw_stars(0.78)

	# Iconic ringed planet slowly drifting in far space
	var px := 370.0 - fposmod(_scroll * 0.03, 180.0) * 0.25
	var py := 285.0
	var pc := Vector2(px, py)
	# Back ring arc
	draw_arc(pc, 96.0, PI * 0.9, TAU * 1.05, 42, Color(s_col.r, s_col.g, s_col.b, 0.25), 8.0, true)
	draw_circle(pc, 62.0, Color("#240d4a"))
	draw_circle(pc + Vector2(-10, -10), 50.0, Color("#3a1570"))
	# Subtle planetary bands
	draw_rect(Rect2(pc.x - 54, pc.y - 12, 108, 10), Color(p_col.r, p_col.g, p_col.b, 0.16))
	draw_rect(Rect2(pc.x - 58, pc.y + 8, 116, 8), Color(s_col.r, s_col.g, s_col.b, 0.15))
	draw_arc(pc, 62.0, 0.0, TAU, 48, Color(p_col.r, p_col.g, p_col.b, 0.42), 2.0, true)
	# Front ring arc
	draw_arc(pc, 96.0, 0.0, PI * 0.95, 42, Color(p_col.r, p_col.g, p_col.b, 0.42), 7.0, true)

	# Distant small moon
	var m2 := Vector2(128.0, 610.0)
	draw_circle(m2, 26.0, Color("#1f1242"))
	draw_arc(m2, 26.0, 0.0, TAU, 28, Color(s_col.r, s_col.g, s_col.b, 0.35), 1.6, true)

	# Occasional drifting shooting star streaks
	for i in range(2):
		var u := fposmod(_time * (0.28 + float(i) * 0.11) + float(i) * 0.5, 1.0)
		var sx := SKY_W + 60.0 - u * 720.0
		var sy := (210.0 if i == 0 else 530.0) + u * 160.0
		draw_line(Vector2(sx, sy), Vector2(sx + 56.0, sy - 18.0), Color(1, 0.88, 1, 0.55 * (1.0 - u)), 2.0, true)

# ==============================================================================
# 04: INFERNO CORE — Jagged volcanic peaks, glowing magma pools & heat shimmer
# ==============================================================================
func _draw_inferno_core() -> void:
	var orange: Color = _theme["primary"]
	var gold: Color = _theme["secondary"]

	# Hot molten core glow rising from bottom
	for i in range(4):
		var gh := 260.0 - float(i) * 52.0
		draw_rect(Rect2(0, BOT_Y - gh, SKY_W, gh), Color(1.0, 0.30, 0.05, 0.06 + float(i) * 0.025))

	# Far jagged volcanic mountain range (0.10x)
	var f_off := fposmod(_scroll * 0.10, 720.0)
	for rep in range(2):
		var bx0 := -f_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 1.4
			var bh := float(b["h"]) * 0.92
			var peak := Vector2(bx + bw * 0.5, BOT_Y - bh)
			var poly := PackedVector2Array([Vector2(bx, BOT_Y), peak, Vector2(bx + bw, BOT_Y)])
			draw_colored_polygon(poly, Color("#240908"))
			draw_line(peak, Vector2(bx, BOT_Y), Color(1.0, 0.42, 0.06, 0.28), 2.0)

	# Glowing magma rivers / lava cracks across mid ridges (0.24x)
	var m_off := fposmod(_scroll * 0.24, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for b in _mid_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 1.15
			var bh := float(b["h"]) * 0.72
			var p_top := Vector2(bx + bw * 0.42, BOT_Y - bh)
			var poly := PackedVector2Array([
				Vector2(bx, BOT_Y),
				Vector2(bx + bw * 0.22, BOT_Y - bh * 0.7),
				p_top,
				Vector2(bx + bw * 0.78, BOT_Y - bh * 0.65),
				Vector2(bx + bw, BOT_Y),
			])
			draw_colored_polygon(poly, Color("#1a0606"))
			# Glowing volcanic fissure line
			var pulse := 0.65 + 0.35 * sin(_time * 3.8 + bx * 0.05)
			draw_line(p_top, Vector2(bx + bw * 0.5, BOT_Y - 12.0), Color(orange.r, orange.g, orange.b, 0.42 * pulse), 3.0)

	# Animated magma wave along floor edge
	var wave_pts := PackedVector2Array([Vector2(0, BOT_Y)])
	var wx := 0.0
	while wx <= SKY_W + 20.0:
		var wy := BOT_Y - 16.0 - sin(wx * 0.04 + _time * 2.8) * 6.0 - cos(wx * 0.09 - _time * 1.9) * 3.0
		wave_pts.append(Vector2(wx, wy))
		wx += 24.0
	wave_pts.append(Vector2(SKY_W, BOT_Y))
	draw_colored_polygon(wave_pts, Color(1.0, 0.42, 0.0, 0.48))
	draw_polyline(wave_pts.slice(1, wave_pts.size() - 1), Color(gold.r, gold.g, gold.b, 0.78), 2.5, true)

	# Top stalactite rock silhouettes hanging from ceiling rail
	var c_off := fposmod(_scroll * 0.28, 720.0)
	for rep in range(2):
		var bx0 := -c_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			var sw := float(b["w"]) * 0.75
			var sh := 32.0 + float(b["seed"]) * 66.0
			draw_colored_polygon(PackedVector2Array([Vector2(bx, TOP_Y), Vector2(bx + sw * 0.5, TOP_Y + sh), Vector2(bx + sw, TOP_Y)]), Color("#1f0707"))

# ==============================================================================
# 05: FROZEN REALM — Glacial crystal peaks, aurora ribbons, falling snow
# ==============================================================================
func _draw_frozen_realm() -> void:
	var ice: Color = _theme["primary"]
	var white: Color = _theme["secondary"]

	# Swaying northern lights aurora ribbons in upper sky
	for band in range(2):
		var pts := PackedVector2Array()
		var ax := 0.0
		var base_y := 225.0 + float(band) * 75.0
		while ax <= SKY_W + 20.0:
			var ay := base_y + sin(ax * 0.014 + _time * 1.1 + float(band) * 2.0) * 28.0
			pts.append(Vector2(ax, ay))
			ax += 26.0
		var ac := Color(0.28, 0.96, 0.85, 0.14) if band == 0 else Color(0.45, 0.72, 1.0, 0.12)
		draw_polyline(pts, ac, 34.0, true)
		draw_polyline(pts, Color(ice.r, ice.g, ice.b, 0.20), 6.0, true)

	_draw_stars(0.45)

	# Far sharp crystalline glacier mountains (0.12x)
	var f_off := fposmod(_scroll * 0.12, 720.0)
	for rep in range(2):
		var bx0 := -f_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 1.35
			var bh := float(b["h"]) * 0.95
			var tip := Vector2(bx + bw * 0.45, BOT_Y - bh)
			draw_colored_polygon(PackedVector2Array([Vector2(bx, BOT_Y), tip, Vector2(bx + bw, BOT_Y)]), Color("#0b2c4a"))
			# Illuminated icy left facet
			draw_colored_polygon(PackedVector2Array([Vector2(bx, BOT_Y), tip, Vector2(bx + bw * 0.45, BOT_Y)]), Color("#13426b"))
			draw_line(Vector2(bx, BOT_Y), tip, Color(white.r, white.g, white.b, 0.36), 1.8)

	# Mid translucent ice crystal spires (0.28x)
	var m_off := fposmod(_scroll * 0.28, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for b in _mid_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 0.52
			var bh := float(b["h"]) * 0.78
			var cx := bx + bw * 0.5
			var cry := PackedVector2Array([
				Vector2(cx, BOT_Y - bh),
				Vector2(bx + bw, BOT_Y - bh * 0.65),
				Vector2(bx + bw * 0.85, BOT_Y),
				Vector2(bx + bw * 0.15, BOT_Y),
				Vector2(bx, BOT_Y - bh * 0.65),
			])
			draw_colored_polygon(cry, Color(0.28, 0.72, 0.95, 0.18))
			cry.append(cry[0])
			draw_polyline(cry, Color(ice.r, ice.g, ice.b, 0.38), 1.6, true)

# ==============================================================================
# 06: GOLDEN TEMPLE — Stepped ziggurats, sacred sun disc, floating temple blocks
# ==============================================================================
func _draw_golden_temple() -> void:
	var gold: Color = _theme["primary"]
	var amber: Color = _theme["secondary"]

	# Sacred golden sun halo behind temple skyline
	var sun := Vector2(270.0, 320.0)
	draw_circle(sun, 150.0, Color(amber.r, amber.g, amber.b, 0.08))
	draw_circle(sun, 102.0, Color(gold.r, gold.g, gold.b, 0.12))
	draw_arc(sun, 114.0, _time * 0.2, _time * 0.2 + TAU * 0.85, 48, Color(gold.r, gold.g, gold.b, 0.28), 2.0, true)
	draw_arc(sun, 86.0, -_time * 0.35, -_time * 0.35 + TAU * 0.7, 36, Color(amber.r, amber.g, amber.b, 0.34), 2.2, true)
	# Subtle sun rays
	for i in range(8):
		var a := float(i) * (TAU / 8.0) + _time * 0.08
		var dir := Vector2(cos(a), sin(a))
		draw_line(sun + dir * 124.0, sun + dir * 170.0, Color(gold.r, gold.g, gold.b, 0.16), 2.0)

	# Far stepped pyramid / ziggurat silhouettes (0.11x)
	var f_off := fposmod(_scroll * 0.11, 720.0)
	for rep in range(2):
		var bx0 := -f_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 1.45
			var bh := minf(float(b["h"]) * 0.88, 290.0)
			for step in range(4):
				var sw := bw * (1.0 - float(step) * 0.21)
				var sh := bh / 4.0
				var sy := BOT_Y - sh * float(step + 1)
				var sx := bx + (bw - sw) * 0.5
				draw_rect(Rect2(sx, sy, sw, sh + 2.0), Color("#261908"))
				draw_line(Vector2(sx, sy), Vector2(sx + sw, sy), Color(gold.r, gold.g, gold.b, 0.32), 1.8)

	# Mid floating sandstone/gold monoliths slowly bobbing (0.26x)
	var m_off := fposmod(_scroll * 0.26, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for b in _mid_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 0.65
			var ty := float(b["alt_y"]) + sin(_time * 1.4 + float(b["seed"]) * TAU) * 8.0
			var r := Rect2(bx, ty, bw, 22.0)
			draw_rect(r, Color("#33220a"))
			draw_rect(r, Color(gold.r, gold.g, gold.b, 0.38), false, 1.6)
			draw_line(Vector2(bx + 8, ty + 11), Vector2(bx + bw - 8, ty + 11), Color(amber.r, amber.g, amber.b, 0.26), 2.0)

# ==============================================================================
# 07: TOXIC LAB — Glass chemical vats, warning girders, rising bio-fog
# ==============================================================================
func _draw_toxic_lab() -> void:
	var acid: Color = _theme["primary"]
	var bio: Color = _theme["secondary"]

	# Low toxic green fog bank drifting above floor
	for i in range(3):
		var fh := 210.0 - float(i) * 52.0
		draw_rect(Rect2(0, BOT_Y - fh, SKY_W, fh), Color(acid.r, acid.g, acid.b, 0.035 + float(i) * 0.018))

	# Far structural laboratory trusses & steel columns (0.14x)
	var f_off := fposmod(_scroll * 0.14, 720.0)
	for rep in range(2):
		var bx0 := -f_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			draw_rect(Rect2(bx, TOP_Y, 18.0, BOT_Y - TOP_Y), Color("#101f0f"))
			draw_line(Vector2(bx, TOP_Y), Vector2(bx, BOT_Y), Color(bio.r, bio.g, bio.b, 0.16), 1.5)
			draw_line(Vector2(bx + 18, TOP_Y), Vector2(bx + 18, BOT_Y), Color(bio.r, bio.g, bio.b, 0.16), 1.5)

	# Mid glowing glass chemical containment vats (0.28x)
	var m_off := fposmod(_scroll * 0.28, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for b in _mid_items:
			var bx := bx0 + float(b["x"])
			var vw := clampf(float(b["w"]) * 0.68, 44.0, 68.0)
			var vh := clampf(float(b["h"]) * 0.92, 160.0, 290.0)
			var ty := BOT_Y - vh
			# Glass cylinder
			draw_rect(Rect2(bx, ty, vw, vh), Color(0.06, 0.16, 0.06, 0.85))
			# Bubbling toxic serum level
			var fill_h := vh * (0.48 + 0.18 * float(b["seed"]))
			draw_rect(Rect2(bx + 5, BOT_Y - fill_h, vw - 10, fill_h - 4), Color(acid.r, acid.g, acid.b, 0.22))
			draw_line(Vector2(bx + 5, BOT_Y - fill_h), Vector2(bx + vw - 5, BOT_Y - fill_h), Color(acid.r, acid.g, acid.b, 0.6), 2.5)
			# Metal top/bottom caps & hazard yellow-black tick
			draw_rect(Rect2(bx - 4, ty - 10, vw + 8, 12), Color("#253621"))
			draw_rect(Rect2(bx - 4, BOT_Y - 12, vw + 8, 12), Color("#253621"))
			draw_rect(Rect2(bx, ty, vw, vh), Color(bio.r, bio.g, bio.b, 0.35), false, 1.8)
			# Glass highlight strip
			draw_line(Vector2(bx + 9, ty + 14), Vector2(bx + 9, BOT_Y - 18), Color(0.85, 1.0, 0.8, 0.16), 3.0)

# ==============================================================================
# 08: AQUA DIMENSION — Deep ocean sun shafts, swaying kelp, reef silhouettes
# ==============================================================================
func _draw_aqua_dimension() -> void:
	var turq: Color = _theme["primary"]
	var ocean: Color = _theme["secondary"]

	# Soft angled underwater god-ray sun shafts descending from ceiling
	for i in range(5):
		var rx := fposmod(float(i) * 145.0 - _scroll * 0.08, 720.0) - 90.0
		var sway := sin(_time * 0.7 + float(i)) * 18.0
		var ray := PackedVector2Array([
			Vector2(rx + sway, TOP_Y),
			Vector2(rx + 68.0 + sway, TOP_Y),
			Vector2(rx + 150.0 + sway, BOT_Y),
			Vector2(rx + 28.0 + sway, BOT_Y),
		])
		draw_colored_polygon(ray, Color(ocean.r, ocean.g, ocean.b, 0.055))

	# Far reef arches / underwater ridges (0.12x)
	var f_off := fposmod(_scroll * 0.12, 720.0)
	for rep in range(2):
		var bx0 := -f_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 1.4
			var bh := float(b["h"]) * 0.65
			draw_circle(Vector2(bx + bw * 0.5, BOT_Y - bh * 0.3), bw * 0.55, Color("#052a3b"))

	# Mid swaying kelp silhouettes (0.26x)
	var m_off := fposmod(_scroll * 0.26, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for b in _mid_items:
			var bx := bx0 + float(b["x"]) + float(b["w"]) * 0.5
			var kh := float(b["h"]) * 0.95
			var pts := PackedVector2Array()
			var segs := 7
			for s in range(segs + 1):
				var t := float(s) / float(segs)
				var sx := bx + sin(_time * 1.8 + float(b["seed"]) * TAU + t * 3.2) * (14.0 * t)
				pts.append(Vector2(sx, BOT_Y - kh * t))
			draw_polyline(pts, Color(turq.r, turq.g, turq.b, 0.22), 7.0, true)
			draw_polyline(pts, Color(ocean.r, ocean.g, ocean.b, 0.34), 2.5, true)

# ==============================================================================
# 09: GLITCH WORLD — Magenta/electric blue cyberspace grid, shards & scanlines
# ==============================================================================
func _draw_glitch_world() -> void:
	var mag: Color = _theme["primary"]
	var blu: Color = _theme["secondary"]

	# Subtle horizontal CRT scanlines
	var sy := TOP_Y
	while sy < BOT_Y:
		draw_line(Vector2(0, sy), Vector2(SKY_W, sy), Color(mag.r, mag.g, mag.b, 0.035), 1.0)
		sy += 12.0

	# Perspective floor digital grid radiating toward horizon
	var horizon_y := 520.0
	for i in range(-6, 7):
		var x_bot := SKY_W * 0.5 + float(i) * 82.0
		var x_top := SKY_W * 0.5 + float(i) * 18.0
		draw_line(Vector2(x_top, horizon_y), Vector2(x_bot, BOT_Y), Color(blu.r, blu.g, blu.b, 0.16), 1.4)
	for r in range(6):
		var u := fposmod(float(r) / 6.0 + _time * 0.22, 1.0)
		var gy := lerpf(horizon_y, BOT_Y, u * u)
		draw_line(Vector2(0, gy), Vector2(SKY_W, gy), Color(mag.r, mag.g, mag.b, 0.16 * u), 1.5)

	# Shifting digital glitch slice bars
	for i in range(6):
		var tr: Dictionary = _extra_items[i]
		var jitter := sin(_time * 12.0 + float(tr["phase"]) * 4.0) * 18.0
		var gx := fposmod(float(tr["x"]) - _scroll * 0.35 + jitter, SKY_W + 120.0) - 60.0
		var gy := float(tr["y"])
		var gw := float(tr["len"]) * 0.72
		draw_rect(Rect2(gx, gy, gw, 8.0), Color(mag.r, mag.g, mag.b, 0.18))
		draw_rect(Rect2(gx + 10.0, gy + 4.0, gw * 0.65, 5.0), Color(blu.r, blu.g, blu.b, 0.22))

	# Floating wireframe diamond shards
	var m_off := fposmod(_scroll * 0.24, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for b in _mid_items:
			var cx := bx0 + float(b["x"]) + float(b["w"]) * 0.5
			var cy := float(b["alt_y"])
			var sz := 22.0 + float(b["seed"]) * 28.0
			var pts := PackedVector2Array([
				Vector2(cx, cy - sz),
				Vector2(cx + sz * 0.7, cy),
				Vector2(cx, cy + sz),
				Vector2(cx - sz * 0.7, cy),
				Vector2(cx, cy - sz),
			])
			var c: Color = b["col"]
			draw_polyline(pts, Color(c.r, c.g, c.b, 0.28), 2.0, true)

# ==============================================================================
# 10: FINAL SINGULARITY — Cosmic white/gold vortex, accretion rings & starbeams
# ==============================================================================
func _draw_final_singularity() -> void:
	var wgold: Color = _theme["primary"]
	var gold: Color = _theme["secondary"]

	_draw_stars(0.85)

	# Epic central distant singularity eye
	var eye := Vector2(360.0, 420.0)
	for i in range(5):
		var rad := 230.0 - float(i) * 38.0
		var col := Color(0.55, 0.22, 0.92, 0.06) if i < 3 else Color(gold.r, gold.g, gold.b, 0.11)
		draw_circle(eye, rad, col)

	# Rotating golden starbeams radiating outward
	for i in range(12):
		var a := float(i) * (TAU / 12.0) + _time * 0.14
		var dir := Vector2(cos(a), sin(a))
		draw_line(eye + dir * 70.0, eye + dir * 240.0, Color(wgold.r, wgold.g, wgold.b, 0.08), 3.0)

	# Orbiting accretion disc arcs
	draw_arc(eye, 140.0, _time * 0.45, _time * 0.45 + 2.4, 40, Color(gold.r, gold.g, gold.b, 0.36), 4.0, true)
	draw_arc(eye, 140.0, _time * 0.45 + PI, _time * 0.45 + PI + 2.2, 40, Color(0.75, 0.52, 1.0, 0.32), 3.4, true)
	draw_arc(eye, 102.0, -_time * 0.72, -_time * 0.72 + 2.8, 36, Color(wgold.r, wgold.g, wgold.b, 0.48), 3.0, true)

	# Event horizon core
	draw_circle(eye, 52.0, Color("#0a0314"))
	draw_arc(eye, 54.0, 0.0, TAU, 48, Color(wgold.r, wgold.g, wgold.b, 0.78), 3.2, true)
	draw_arc(eye, 62.0, 0.0, TAU, 48, Color(gold.r, gold.g, gold.b, 0.35), 1.8, true)

	# Subtle silhouette spires along the horizon for depth parallax
	var f_off := fposmod(_scroll * 0.14, 720.0)
	for rep in range(2):
		var bx0 := -f_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			var bw := float(b["w"]) * 0.55
			var bh := float(b["h"]) * 0.48
			draw_colored_polygon(PackedVector2Array([Vector2(bx, BOT_Y), Vector2(bx + bw * 0.5, BOT_Y - bh), Vector2(bx + bw, BOT_Y)]), Color("#140826"))
			draw_line(Vector2(bx + bw * 0.5, BOT_Y - bh), Vector2(bx + bw * 0.5, BOT_Y - bh - 24.0), Color(gold.r, gold.g, gold.b, 0.25), 1.6)

# ==============================================================================
# 11: CANDY KINGDOM — Pastel sugar hills, giant lollipops & sprinkles
# ==============================================================================
func _draw_candy_kingdom() -> void:
	var pink: Color = _theme["primary"]
	var mint: Color = _theme["secondary"]
	_draw_stars(0.45)

	# Far pastel rolling frosting hills
	var f_off := fposmod(_scroll * 0.10, 720.0)
	for rep in range(2):
		var bx0 := -f_off + float(rep) * 720.0
		for i in range(4):
			var hx := bx0 + float(i) * 190.0
			draw_circle(Vector2(hx + 80.0, BOT_Y + 40.0), 150.0, Color("#4a1b61"))
			draw_arc(Vector2(hx + 80.0, BOT_Y + 40.0), 150.0, PI * 1.15, PI * 1.85, 24, Color(pink.r, pink.g, pink.b, 0.26), 5.0, true)

	# Mid giant candy lollipops
	var m_off := fposmod(_scroll * 0.24, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for i in range(6):
			var lx := bx0 + float(i) * 145.0 + 40.0
			var lh := 140.0 + float((i * 43) % 120)
			var top_p := Vector2(lx, BOT_Y - lh)
			draw_line(Vector2(lx, BOT_Y), top_p, Color("#f8fafc", 0.42), 6.0)
			var lc := pink if i % 2 == 0 else mint
			draw_circle(top_p, 28.0, Color(lc.r, lc.g, lc.b, 0.36))
			draw_arc(top_p, 20.0, _time * 0.8 + float(i), _time * 0.8 + float(i) + PI * 1.4, 16, Color(1, 1, 1, 0.45), 3.0, true)
			draw_arc(top_p, 10.0, -_time * 1.2 + float(i), -_time * 1.2 + float(i) + PI * 1.2, 12, Color("#FFE066", 0.50), 2.5, true)

# ==============================================================================
# 12: JUNGLE ADVENTURE — Emerald canopy arches, temple vines & glowing fireflies
# ==============================================================================
func _draw_jungle_adventure() -> void:
	var leaf: Color = _theme["primary"]
	var glow: Color = _theme["secondary"]

	# Soft sunlit emerald canopy shafts
	for i in range(4):
		var rx := fposmod(float(i) * 170.0 - _scroll * 0.08, 720.0) - 80.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(rx, TOP_Y), Vector2(rx + 60.0, TOP_Y),
			Vector2(rx + 140.0, BOT_Y), Vector2(rx + 30.0, BOT_Y),
		]), Color(glow.r, glow.g, glow.b, 0.04))

	# Far lush treetops
	var f_off := fposmod(_scroll * 0.12, 720.0)
	for rep in range(2):
		var bx0 := -f_off + float(rep) * 720.0
		for b in _far_items:
			var bx := bx0 + float(b["x"])
			var bh := float(b["h"]) * 0.72
			draw_rect(Rect2(bx + 18, BOT_Y - bh, 22, bh), Color("#07261a"))
			draw_circle(Vector2(bx + 29, BOT_Y - bh), 52.0, Color("#0c3d28"))

	# Hanging swaying vines from top rail
	var m_off := fposmod(_scroll * 0.25, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for i in range(8):
			var vx := bx0 + float(i) * 110.0 + 30.0
			var vlen := 90.0 + float((i * 57) % 130)
			var pts := PackedVector2Array()
			for s in range(6):
				var t := float(s) / 5.0
				pts.append(Vector2(vx + sin(_time * 1.5 + float(i) + t * 2.5) * 10.0 * t, TOP_Y + vlen * t))
			draw_polyline(pts, Color(leaf.r, leaf.g, leaf.b, 0.28), 3.2, true)
			draw_circle(pts[pts.size() - 1], 4.5, Color(glow.r, glow.g, glow.b, 0.45))

# ==============================================================================
# 13: DREAM DIMENSION — Floating pastel islands, crescent moon & stardust ribbons
# ==============================================================================
func _draw_dream_dimension() -> void:
	var mag: Color = _theme["primary"]
	var cyan: Color = _theme["secondary"]
	_draw_stars(0.75)

	# Glowing dreamy crescent moon
	var mc := Vector2(390.0, 250.0)
	draw_circle(mc, 88.0, Color(mag.r, mag.g, mag.b, 0.08))
	draw_circle(mc, 54.0, Color(cyan.r, cyan.g, cyan.b, 0.30))
	draw_circle(mc + Vector2(18.0, -10.0), 48.0, _theme["sky_mid"])

	# Soft flowing dreamwave ribbons
	for band in range(2):
		var pts := PackedVector2Array()
		var ax := 0.0
		while ax <= SKY_W + 24.0:
			pts.append(Vector2(ax, (340.0 + float(band) * 230.0) + sin(ax * 0.015 + _time * 0.9 + float(band) * 2.4) * 36.0))
			ax += 26.0
		draw_polyline(pts, Color(mag.r if band == 0 else cyan.r, mag.g if band == 0 else cyan.g, mag.b if band == 0 else cyan.b, 0.14), 24.0, true)

	# Floating pastel islands bobbing peacefully
	var m_off := fposmod(_scroll * 0.20, 860.0)
	for rep in range(2):
		var bx0 := -m_off + float(rep) * 860.0
		for i in range(5):
			var ix := bx0 + float(i) * 175.0 + 40.0
			var iy := 300.0 + float((i * 113) % 340) + sin(_time * 1.1 + float(i)) * 12.0
			var iw := 88.0 + float((i * 29) % 34)
			var isl := PackedVector2Array([
				Vector2(ix - iw * 0.5, iy),
				Vector2(ix + iw * 0.5, iy),
				Vector2(ix + iw * 0.22, iy + 36.0),
				Vector2(ix, iy + 52.0),
				Vector2(ix - iw * 0.28, iy + 32.0),
			])
			draw_colored_polygon(isl, Color("#1f114d"))
			draw_line(Vector2(ix - iw * 0.5, iy), Vector2(ix + iw * 0.5, iy), Color(cyan.r if i % 2 == 0 else mag.r, cyan.g if i % 2 == 0 else mag.g, cyan.b if i % 2 == 0 else mag.b, 0.55), 3.0)
