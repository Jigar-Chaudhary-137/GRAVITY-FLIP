class_name DashboardIcon
extends Control

## Consistent lightweight outline glyph icon renderer for the Android Dashboard.
## Zero external PNG dependencies, razor-sharp at every Android DPI.

@export var icon_name: String = "play":
	set(value):
		icon_name = value
		queue_redraw()

@export var icon_color: Color = Color("#00BCEB"):
	set(value):
		icon_color = value
		queue_redraw()

@export var line_width: float = 2.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

static func create(icon_id: String, sz: float = 22.0, col: Color = Color("#00BCEB"), lw: float = 2.0) -> DashboardIcon:
	var ic := DashboardIcon.new()
	ic.custom_minimum_size = Vector2(sz, sz)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.icon_name = icon_id
	ic.icon_color = col
	ic.line_width = lw
	return ic

func _draw() -> void:
	var s := minf(size.x, size.y)
	if s <= 4.0:
		return
	var c := size * 0.5
	var r := s * 0.36
	var col := icon_color
	var lw := line_width

	match icon_name:
		"play":
			var pts := PackedVector2Array([
				c + Vector2(-r * 0.6, -r * 0.85),
				c + Vector2(r * 0.95, 0.0),
				c + Vector2(-r * 0.6, r * 0.85),
			])
			draw_colored_polygon(pts, col)
		"chevron":
			draw_line(c + Vector2(-r * 0.32, -r * 0.62), c + Vector2(r * 0.36, 0.0), col, lw, true)
			draw_line(c + Vector2(r * 0.36, 0.0), c + Vector2(-r * 0.32, r * 0.62), col, lw, true)
		"book": # How to Play
			draw_rect(Rect2(c.x - r * 0.85, c.y - r * 0.72, r * 0.82, r * 1.44), col, false, lw)
			draw_rect(Rect2(c.x + r * 0.03, c.y - r * 0.72, r * 0.82, r * 1.44), col, false, lw)
			draw_line(c + Vector2(-r * 0.58, -r * 0.28), c + Vector2(-r * 0.24, -r * 0.28), col, lw * 0.8)
			draw_line(c + Vector2(r * 0.24, -r * 0.28), c + Vector2(r * 0.58, -r * 0.28), col, lw * 0.8)
		"globe": # World Select
			draw_arc(c, r, 0.0, TAU, 24, col, lw, true)
			draw_line(c + Vector2(-r, 0), c + Vector2(r, 0), col, lw * 0.85)
			draw_line(c + Vector2(0, -r), c + Vector2(0, r), col, lw * 0.85)
			draw_arc(c + Vector2(-r * 0.3, 0), r * 0.9, -0.8, 0.8, 12, col, lw * 0.8, true)
			draw_arc(c + Vector2(r * 0.3, 0), r * 0.9, PI - 0.8, PI + 0.8, 12, col, lw * 0.8, true)
		"skin": # Skin Collection (robot helmet glyph)
			draw_rect(Rect2(c.x - r * 0.82, c.y - r * 0.55, r * 1.64, r * 1.28), col, false, lw)
			draw_line(c + Vector2(0, -r * 0.55), c + Vector2(0, -r * 0.95), col, lw)
			draw_circle(c + Vector2(0, -r * 0.98), lw * 0.85, col)
			draw_circle(c + Vector2(-r * 0.34, r * 0.08), lw * 0.78, col)
			draw_circle(c + Vector2(r * 0.34, r * 0.08), lw * 0.78, col)
		"trophy": # Achievements
			draw_line(c + Vector2(-r * 0.68, -r * 0.78), c + Vector2(r * 0.68, -r * 0.78), col, lw)
			draw_arc(c + Vector2(0, -r * 0.25), r * 0.58, 0.0, PI, 14, col, lw, true)
			draw_line(c + Vector2(-r * 0.58, -r * 0.78), c + Vector2(-r * 0.58, -r * 0.25), col, lw)
			draw_line(c + Vector2(r * 0.58, -r * 0.78), c + Vector2(r * 0.58, -r * 0.25), col, lw)
			draw_line(c + Vector2(0, r * 0.33), c + Vector2(0, r * 0.75), col, lw)
			draw_line(c + Vector2(-r * 0.45, r * 0.75), c + Vector2(r * 0.45, r * 0.75), col, lw)
		"calendar": # Daily Challenge
			draw_rect(Rect2(c.x - r * 0.82, c.y - r * 0.62, r * 1.64, r * 1.44), col, false, lw)
			draw_line(c + Vector2(-r * 0.82, -r * 0.16), c + Vector2(r * 0.82, -r * 0.16), col, lw)
			draw_line(c + Vector2(-r * 0.42, -r * 0.90), c + Vector2(-r * 0.42, -r * 0.46), col, lw)
			draw_line(c + Vector2(r * 0.42, -r * 0.90), c + Vector2(r * 0.42, -r * 0.46), col, lw)
			draw_circle(c + Vector2(0, r * 0.32), lw * 1.05, col)
		"chart": # Statistics
			draw_line(c + Vector2(-r * 0.85, r * 0.78), c + Vector2(r * 0.85, r * 0.78), col, lw)
			draw_line(c + Vector2(-r * 0.55, r * 0.78), c + Vector2(-r * 0.55, r * 0.12), col, lw * 1.4)
			draw_line(c + Vector2(0.0, r * 0.78), c + Vector2(0.0, -r * 0.65), col, lw * 1.4)
			draw_line(c + Vector2(r * 0.55, r * 0.78), c + Vector2(r * 0.55, -r * 0.22), col, lw * 1.4)
		"gear": # Solid recognizable cogwheel icon with transparent center hole
			# Thick ring body (true hollow center works on any button color!)
			draw_arc(c, r * 0.56, 0.0, TAU, 32, col, r * 0.42, true)
			# 8 solid rounded trapezoid gear teeth
			for i in range(8):
				var a := TAU * float(i) / 8.0
				var dir := Vector2(cos(a), sin(a))
				var perp := Vector2(-dir.y, dir.x)
				var base_r := r * 0.62
				var tip_r := r * 1.04
				var bw := r * 0.21
				var tw := r * 0.14
				var tooth := PackedVector2Array([
					c + dir * base_r - perp * bw,
					c + dir * tip_r - perp * tw,
					c + dir * tip_r + perp * tw,
					c + dir * base_r + perp * bw,
				])
				draw_colored_polygon(tooth, col)
		"gift": # Daily promo reward
			draw_rect(Rect2(c.x - r * 0.78, c.y - r * 0.22, r * 1.56, r * 1.05), col, false, lw)
			draw_rect(Rect2(c.x - r * 0.90, c.y - r * 0.58, r * 1.80, r * 0.36), col, false, lw)
			draw_line(c + Vector2(0, -r * 0.58), c + Vector2(0, r * 0.83), col, lw)
			draw_arc(c + Vector2(-r * 0.28, -r * 0.72), r * 0.22, 0.0, TAU, 10, col, lw * 0.85, true)
			draw_arc(c + Vector2(r * 0.28, -r * 0.72), r * 0.22, 0.0, TAU, 10, col, lw * 0.85, true)
		"home":
			var roof := PackedVector2Array([
				c + Vector2(-r * 0.92, 0.0),
				c + Vector2(0.0, -r * 0.85),
				c + Vector2(r * 0.92, 0.0),
			])
			draw_polyline(roof, col, lw, true)
			draw_rect(Rect2(c.x - r * 0.62, c.y - r * 0.05, r * 1.24, r * 0.85), col, false, lw)
		"users": # Credits
			draw_arc(c + Vector2(0, -r * 0.32), r * 0.36, 0.0, TAU, 14, col, lw, true)
			draw_arc(c + Vector2(0, r * 0.85), r * 0.68, PI * 1.15, PI * 1.85, 14, col, lw, true)
		"info": # About
			draw_arc(c, r * 0.88, 0.0, TAU, 20, col, lw, true)
			draw_circle(c + Vector2(0, -r * 0.38), lw * 0.75, col)
			draw_line(c + Vector2(0, -r * 0.06), c + Vector2(0, r * 0.46), col, lw, true)
