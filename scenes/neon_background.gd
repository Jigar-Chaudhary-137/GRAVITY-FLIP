class_name NeonBackground
extends Node2D

## High-craft lightweight parallax futuristic city background for World 01: NEON CITY.
## Designed for locked 60 FPS on integrated graphics and modest Android devices.
## Maintains strong contrast and low visual noise behind the gameplay corridor.

@export var auto_scroll_speed: float = 55.0
@export var use_manual_scroll: bool = false
@export var manual_scroll_x: float = 0.0

var _time := 0.0
var _scroll := 0.0

var _far_buildings: Array[Dictionary] = []
var _mid_buildings: Array[Dictionary] = []
var _near_pillars: Array[Dictionary] = []
var _stars: Array[Dictionary] = []
var _motes: Array[Dictionary] = []

const SKY_W := 540.0
const SKY_H := 960.0

func _ready() -> void:
	_generate_city_layers()

func _generate_city_layers() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 202601

	# Distant atmospheric stars
	for i in range(38):
		_stars.append({
			"x": rng.randf_range(0.0, SKY_W),
			"y": rng.randf_range(20.0, 560.0),
			"r": rng.randf_range(1.0, 2.3),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(1.0, 2.8),
			"col": Color("#8ce8ff") if rng.randf() < 0.65 else Color("#c99eff"),
		})

	# Far skyline (wraps every 720px)
	var x := 0.0
	while x < 720.0:
		var w := rng.randf_range(44.0, 82.0)
		var h := rng.randf_range(210.0, 420.0)
		_far_buildings.append({
			"x": x,
			"w": w,
			"h": h,
			"spire": rng.randf() < 0.35,
			"spire_h": rng.randf_range(26.0, 64.0),
			"slanted": rng.randf() < 0.25,
			"accent_col": Color("#00d8ff") if rng.randf() < 0.6 else Color("#9333ea"),
		})
		x += w + rng.randf_range(4.0, 14.0)

	# Mid skyline with subtle lit window strips (wraps every 860px)
	x = 0.0
	while x < 860.0:
		var w := rng.randf_range(56.0, 108.0)
		var h := rng.randf_range(150.0, 310.0)
		var bands: Array[float] = []
		var row_y := 22.0
		while row_y < h - 30.0:
			if rng.randf() < 0.45:
				bands.append(row_y)
			row_y += rng.randf_range(18.0, 30.0)
		_mid_buildings.append({
			"x": x,
			"w": w,
			"h": h,
			"bands": bands,
			"neon_top": rng.randf() < 0.55,
			"col": Color("#00e5ff") if rng.randf() < 0.58 else Color("#b066ff"),
		})
		x += w + rng.randf_range(10.0, 26.0)

	# Faint structural bridge arches/pylons (wraps every 920px)
	x = 0.0
	while x < 920.0:
		_near_pillars.append({
			"x": x,
			"w": rng.randf_range(24.0, 40.0),
		})
		x += rng.randf_range(210.0, 300.0)

	# Floating atmospheric neon dust motes
	for i in range(20):
		_motes.append({
			"x": rng.randf_range(0.0, SKY_W),
			"y": rng.randf_range(130.0, 860.0),
			"vy": rng.randf_range(-16.0, -6.0),
			"vx": rng.randf_range(-12.0, -4.0),
			"r": rng.randf_range(1.4, 3.0),
			"a": rng.randf_range(0.18, 0.48),
			"col": Color("#00e5ff") if rng.randf() < 0.6 else Color("#b366ff"),
		})

func _process(delta: float) -> void:
	_time += delta
	if use_manual_scroll:
		_scroll = manual_scroll_x
	else:
		_scroll += auto_scroll_speed * delta

	for m in _motes:
		m["x"] += (float(m["vx"]) - (auto_scroll_speed * 0.12 if not use_manual_scroll else 12.0)) * delta
		m["y"] += float(m["vy"]) * delta
		if m["x"] < -10.0:
			m["x"] = SKY_W + 10.0
		if m["y"] < 120.0:
			m["y"] = 870.0
	queue_redraw()

func _draw() -> void:
	# 1. Deep midnight navy -> dark indigo -> subtle plum sky gradient (vertical strips)
	var sky_pts := PackedVector2Array([
		Vector2(0, 0), Vector2(SKY_W, 0),
		Vector2(SKY_W, SKY_H * 0.56), Vector2(0, SKY_H * 0.56),
	])
	var sky_cols := PackedColorArray([
		Color("#050817"), Color("#050817"),
		Color("#0d1538"), Color("#0d1538"),
	])
	draw_polygon(sky_pts, sky_cols)

	var low_pts := PackedVector2Array([
		Vector2(0, SKY_H * 0.56), Vector2(SKY_W, SKY_H * 0.56),
		Vector2(SKY_W, SKY_H), Vector2(0, SKY_H),
	])
	var low_cols := PackedColorArray([
		Color("#0d1538"), Color("#0d1538"),
		Color("#1e0e3d"), Color("#1e0e3d"),
	])
	draw_polygon(low_pts, low_cols)

	# 2. Soft horizon synth glow band (very subtle for maximum gameplay readability)
	for i in range(4):
		var gh := 190.0 - float(i) * 38.0
		var alpha := 0.032 + float(i) * 0.012
		draw_rect(Rect2(0, 690.0 - gh * 0.5, SKY_W, gh), Color(0.26, 0.14, 0.58, alpha))
	draw_rect(Rect2(0, 668.0, SKY_W, 56.0), Color(0.0, 0.65, 0.95, 0.045))

	# 3. Distant glowing orb / synth moon behind skyline
	var moon_pos := Vector2(416, 232)
	draw_circle(moon_pos, 96.0, Color(0.32, 0.16, 0.68, 0.08))
	draw_circle(moon_pos, 64.0, Color(0.18, 0.42, 0.85, 0.10))
	draw_circle(moon_pos, 46.0, Color(0.45, 0.85, 1.0, 0.10))
	draw_arc(moon_pos, 46.0, 0.0, TAU, 48, Color(0.0, 0.88, 1.0, 0.18), 1.5, true)

	# 4. Twinkling stars
	for s in _stars:
		var pulse := 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * float(s["speed"]) + float(s["phase"])))
		var c: Color = s["col"]
		draw_circle(Vector2(s["x"], s["y"]), float(s["r"]), Color(c.r, c.g, c.b, pulse * 0.55))

	# 5. Far skyline parallax (0.12x)
	var far_off := fposmod(_scroll * 0.12, 720.0)
	var ground_y := 876.0
	for rep in range(2):
		var base_x := -far_off + float(rep) * 720.0
		for b in _far_buildings:
			var bx := base_x + float(b["x"])
			var bw := float(b["w"])
			if bx + bw < -10.0 or bx > SKY_W + 10.0:
				continue
			var bh := float(b["h"])
			var top_y := ground_y - bh
			draw_rect(Rect2(bx, top_y, bw, bh), Color("#0b1230"))
			if bool(b["spire"]):
				var sx := bx + bw * 0.5
				var sh := float(b["spire_h"])
				draw_line(Vector2(sx, top_y), Vector2(sx, top_y - sh), Color("#19295e"), 2.0)
				var ac: Color = b["accent_col"]
				var blink := 0.4 + 0.6 * (0.5 + 0.5 * sin(_time * 2.4 + bx * 0.1))
				draw_circle(Vector2(sx, top_y - sh), 2.5, Color(ac.r, ac.g, ac.b, 0.55 * blink))
			draw_line(Vector2(bx, top_y), Vector2(bx + bw, top_y), Color(0.18, 0.34, 0.68, 0.30), 1.5)

	# 6. Mid skyline parallax (0.28x) with clean geometric window strips
	var mid_off := fposmod(_scroll * 0.28, 860.0)
	for rep in range(2):
		var base_x := -mid_off + float(rep) * 860.0
		for b in _mid_buildings:
			var bx := base_x + float(b["x"])
			var bw := float(b["w"])
			if bx + bw < -10.0 or bx > SKY_W + 10.0:
				continue
			var bh := float(b["h"])
			var top_y := ground_y - bh
			draw_rect(Rect2(bx, top_y, bw, bh), Color("#0e1639"))
			draw_rect(Rect2(bx, top_y, 3.0, bh), Color(0.22, 0.38, 0.72, 0.12))
			var ac: Color = b["col"]
			if bool(b["neon_top"]):
				draw_line(Vector2(bx + 2, top_y + 1), Vector2(bx + bw - 2, top_y + 1), Color(ac.r, ac.g, ac.b, 0.38), 2.0)
			var bands: Array = b["bands"]
			for row_y in bands:
				draw_rect(Rect2(bx + 10, top_y + float(row_y), bw - 20, 3.0), Color(ac.r, ac.g, ac.b, 0.11))

	# 7. Subtle architectural bridge pylons (0.45x)
	var pil_off := fposmod(_scroll * 0.45, 920.0)
	for rep in range(2):
		var base_x := -pil_off + float(rep) * 920.0
		for p in _near_pillars:
			var px := base_x + float(p["x"])
			var pw := float(p["w"])
			if px + pw < -10.0 or px > SKY_W + 10.0:
				continue
			draw_rect(Rect2(px, 116.0, pw, ground_y - 116.0), Color(0.05, 0.08, 0.22, 0.28))
			draw_line(Vector2(px, 116.0), Vector2(px, ground_y), Color(0.0, 0.8, 1.0, 0.06), 1.0)
			draw_line(Vector2(px + pw, 116.0), Vector2(px + pw, ground_y), Color(0.55, 0.35, 1.0, 0.06), 1.0)

	# 8. Very faint horizontal speed guide lines in corridor
	for i in range(1, 6):
		var ly := 116.0 + float(i) * (760.0 / 6.0)
		draw_line(Vector2(0, ly), Vector2(SKY_W, ly), Color(0.0, 0.85, 1.0, 0.032), 1.0)

	# 9. Vertical parallax grid lines drifting subtly
	var grid_off := fposmod(_scroll * 0.65, 90.0)
	var gx := -grid_off
	while gx < SKY_W + 90.0:
		draw_line(Vector2(gx, 116.0), Vector2(gx, ground_y), Color(0.3, 0.48, 0.9, 0.03), 1.0)
		gx += 90.0

	# 10. Floating atmospheric particles
	for m in _motes:
		var c: Color = m["col"]
		draw_circle(Vector2(m["x"], m["y"]), float(m["r"]) * 2.2, Color(c.r, c.g, c.b, float(m["a"]) * 0.22))
		draw_circle(Vector2(m["x"], m["y"]), float(m["r"]), Color(c.r, c.g, c.b, float(m["a"])))
