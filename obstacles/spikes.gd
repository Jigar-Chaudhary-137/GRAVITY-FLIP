class_name EnergySpikes
extends Area2D

## Reusable futuristic energy spikes hazard.
## Distinct red/magenta warning glow with slightly inset fair collision polygon.

@export var spike_count: int = 3
@export var spike_width: float = 34.0
@export var spike_height: float = 46.0
@export var facing_up: bool = true

var _time: float = 0.0
var _hit_shape: CollisionShape2D
var _haz_col: Color = Color("#ff2e63")
var _core_col: Color = Color("#ff99b8")
var _base_col: Color = Color("#230c20")

func apply_theme(theme: Dictionary) -> void:
	_haz_col = theme.get("hazard", _haz_col)
	_core_col = theme.get("hazard_core", _core_col)
	_base_col = theme.get("hazard_base", _base_col)
	queue_redraw()

func _ready() -> void:
	collision_layer = 4 # Hazard
	collision_mask = 2  # Player
	body_entered.connect(_on_body_entered)
	_rebuild_collision()

func configure(count: int, up: bool = true, w: float = 34.0, h: float = 46.0) -> void:
	spike_count = maxi(1, count)
	facing_up = up
	spike_width = w
	spike_height = h
	if is_inside_tree():
		_rebuild_collision()
	queue_redraw()

func _rebuild_collision() -> void:
	if _hit_shape == null:
		_hit_shape = CollisionShape2D.new()
		add_child(_hit_shape)
	var total_w := float(spike_count) * spike_width
	var rect := RectangleShape2D.new()
	# Fair inset hitbox: slightly narrower and shorter than visual tips
	rect.size = Vector2(maxf(12.0, total_w - 14.0), maxf(14.0, spike_height * 0.72))
	_hit_shape.shape = rect
	var sign_y := -1.0 if facing_up else 1.0
	_hit_shape.position = Vector2(0.0, sign_y * (spike_height * 0.36))

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var total_w := float(spike_count) * spike_width
	var start_x := -total_w * 0.5
	var dir := -1.0 if facing_up else 1.0
	var pulse := 0.78 + 0.22 * sin(_time * 6.0)

	# Grounded hazard base bar
	var base_y := 0.0 if facing_up else -10.0
	draw_rect(Rect2(start_x - 4.0, base_y, total_w + 8.0, 10.0), _base_col)
	draw_rect(Rect2(start_x - 2.0, base_y + (2.0 if facing_up else 5.0), total_w + 4.0, 3.0), Color(_haz_col.r, _haz_col.g, _haz_col.b, 0.72 * pulse))

	var hc := bool(SaveManager.data.get("high_contrast", false))
	var dark_edge := _haz_col.darkened(0.55)
	var mid_edge := _haz_col.darkened(0.22)
	for i in range(spike_count):
		var cx := start_x + (float(i) + 0.5) * spike_width
		var hw := spike_width * 0.46
		var tip := Vector2(cx, dir * spike_height)
		var bl := Vector2(cx - hw, 0.0)
		var br := Vector2(cx + hw, 0.0)

		# Outer soft warning halo
		var halo_pts := PackedVector2Array([
			Vector2(cx - hw - 4.0, 0.0),
			Vector2(cx + hw + 4.0, 0.0),
			Vector2(cx, dir * (spike_height + 7.0)),
		])
		draw_colored_polygon(halo_pts, Color(_haz_col.r, _haz_col.g, _haz_col.b, (0.28 if hc else 0.18) * pulse))

		# Dark armored outer blade
		var outer := PackedVector2Array([bl, br, tip])
		draw_colored_polygon(outer, dark_edge)

		# Bright inner energy facet
		var facet_l := PackedVector2Array([bl + Vector2(2.0, 0.0), Vector2(cx, 0.0), tip])
		draw_colored_polygon(facet_l, _haz_col)
		var facet_r := PackedVector2Array([Vector2(cx, 0.0), br - Vector2(2.0, 0.0), tip])
		draw_colored_polygon(facet_r, mid_edge)

		# Hot core center spine
		draw_line(Vector2(cx, dir * 4.0), tip - Vector2(0.0, dir * 4.0), Color(1.0, 0.94, 0.96, 0.88 * pulse), 2.2, true)
		# Crisp bright edge outline
		draw_polyline(PackedVector2Array([bl, tip, br]), _core_col, 2.2 if hc else 1.6, true)

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		(body as PlayerController).kill()
