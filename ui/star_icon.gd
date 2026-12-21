class_name StarIcon
extends Control

## Crisp vector 5-point star icon (filled gold or empty outline) for HUD & menus.

@export var filled: bool = false:
	set(value):
		filled = value
		queue_redraw()

@export var fill_color: Color = Color("#ffd166")
@export var empty_color: Color = Color(0.20, 0.28, 0.52, 0.45)
@export var outline_color: Color = Color(0.55, 0.72, 1.0, 0.45)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func pop_fill() -> void:
	filled = true
	pivot_offset = size * 0.5
	scale = Vector2(0.3, 0.3)
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(self, "scale", Vector2(1.22, 1.22), 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_ease(Tween.EASE_OUT)

func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.44
	var ir := r * 0.46
	if filled:
		draw_circle(c, r * 1.05, Color(fill_color.r, fill_color.g, fill_color.b, 0.22))
		UITheme.draw_star_polygon(self, c, r, ir, fill_color, Color("#fff7d1"), 1.6)
		UITheme.draw_star_polygon(self, c + Vector2(0, -r * 0.05), r * 0.56, ir * 0.52, Color("#fff5c2"))
	else:
		UITheme.draw_star_polygon(self, c, r, ir, empty_color, outline_color, 1.5)
