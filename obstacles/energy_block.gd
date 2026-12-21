class_name EnergyBlock
extends StaticBody2D

## Architectural Neon City solid barrier / column / tunnel block for narrow passages.
## Touching top/bottom allows smooth gliding; frontal impact triggers clean failure.

@export var block_size: Vector2 = Vector2(90.0, 220.0)
@export var accent_color: Color = Color("#00e5ff")
@export var is_hazardous_sides: bool = false

var _col_shape: CollisionShape2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 2
	_rebuild_collision()

func configure(sz: Vector2, accent: Color = Color("#00e5ff")) -> void:
	block_size = sz
	accent_color = accent
	if is_inside_tree():
		_rebuild_collision()
	queue_redraw()

func _rebuild_collision() -> void:
	if _col_shape == null:
		_col_shape = CollisionShape2D.new()
		add_child(_col_shape)
	var rect := RectangleShape2D.new()
	rect.size = block_size
	_col_shape.shape = rect

func _draw() -> void:
	var half := block_size * 0.5
	var r := Rect2(-half, block_size)

	# Soft ambient rim halo
	draw_rect(r.grow(3.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.08))

	# Deep metallic body
	draw_rect(r, Color("#0d1536"))
	draw_rect(r.grow(-4.0), Color("#131e4a"))

	# Clean geometric inner panels
	var inner := r.grow(-10.0)
	if inner.size.x > 16.0 and inner.size.y > 16.0:
		draw_rect(inner, Color("#0b122e"))
		var step := 36.0
		var py := inner.position.y + 18.0
		while py < inner.end.y - 12.0:
			draw_line(
				Vector2(inner.position.x + 6.0, py),
				Vector2(inner.end.x - 6.0, py),
				Color(accent_color.r, accent_color.g, accent_color.b, 0.14),
				2.0
			)
			py += step

	# Crisp neon structural frame
	draw_rect(r, Color(accent_color.r, accent_color.g, accent_color.b, 0.72), false, 2.2)
	# Subtle front face warning accent (left face faces incoming player!)
	draw_line(
		Vector2(-half.x, -half.y + 4.0),
		Vector2(-half.x, half.y - 4.0),
		Color("#ff5c8a", 0.72),
		3.0
	)
	# Corner rivets/lights
	for c in [
		Vector2(-half.x + 5.0, -half.y + 5.0),
		Vector2(half.x - 5.0, -half.y + 5.0),
		Vector2(-half.x + 5.0, half.y - 5.0),
		Vector2(half.x - 5.0, half.y - 5.0),
	]:
		draw_circle(c, 2.2, accent_color)
