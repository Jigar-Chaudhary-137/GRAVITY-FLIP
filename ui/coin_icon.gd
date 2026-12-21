class_name CoinIcon
extends Control

## Crisp vector gold Energy Coin icon for HUD, Main Menu, and Skin Shop.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.44
	draw_circle(c, r * 1.05, Color(1.0, 0.82, 0.28, 0.20))
	draw_circle(c, r, Color("#d98a00"))
	draw_circle(c, r * 0.82, Color("#ffd166"))
	draw_circle(c, r * 0.58, Color("#fff3b0"))
	var d := PackedVector2Array([
		c + Vector2(0, -r * 0.42),
		c + Vector2(r * 0.3, 0),
		c + Vector2(0, r * 0.42),
		c + Vector2(-r * 0.3, 0),
	])
	draw_colored_polygon(d, Color("#00b8e6"))
