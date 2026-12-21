extends Control

## Animated Next BuildX studio splash screen leading smoothly into the Main Menu.

var _logo_holder: Control
var _brand_lbl: Label
var _sub_lbl: Label
var _bar_fill: ColorRect
var _elapsed: float = 0.0
var _leaving: bool = false

func _ready() -> void:
	_build_ui()
	_animate()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#050817")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Subtle animated radial accent behind emblem
	var glow := _EmblemCanvas.new()
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(glow)

	var center := VBoxContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	center.offset_left = -220
	center.offset_right = 220
	center.offset_top = -150
	center.offset_bottom = 170
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 18)
	add_child(center)

	_logo_holder = Control.new()
	_logo_holder.custom_minimum_size = Vector2(0, 110)
	center.add_child(_logo_holder)

	var mark := _NextBuildXMark.new()
	mark.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	mark.position = Vector2(-50, -50)
	mark.size = Vector2(100, 100)
	_logo_holder.add_child(mark)

	_brand_lbl = Label.new()
	_brand_lbl.text = "NEXT BUILDX"
	_brand_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_brand_lbl.add_theme_font_size_override("font_size", 36)
	_brand_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	center.add_child(_brand_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.text = "PRESENTS  •  GRAVITY FLIP"
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.add_theme_font_size_override("font_size", 14)
	_sub_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	center.add_child(_sub_lbl)

	var track := Panel.new()
	track.custom_minimum_size = Vector2(220, 6)
	track.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(0.12, 0.18, 0.38, 0.8)
	ts.set_corner_radius_all(3)
	track.add_theme_stylebox_override("panel", ts)
	center.add_child(track)

	_bar_fill = ColorRect.new()
	_bar_fill.color = UITheme.CYAN
	_bar_fill.size = Vector2(0, 6)
	track.add_child(_bar_fill)

func _animate() -> void:
	_brand_lbl.modulate.a = 0.0
	_sub_lbl.modulate.a = 0.0
	_logo_holder.scale = Vector2(0.75, 0.75)
	_logo_holder.pivot_offset = Vector2(220, 55)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_logo_holder, "scale", Vector2.ONE, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_brand_lbl, "modulate:a", 1.0, 0.45).set_delay(0.15)
	tw.tween_property(_sub_lbl, "modulate:a", 1.0, 0.45).set_delay(0.32)
	tw.tween_property(_bar_fill, "size:x", 220.0, 1.35).set_ease(Tween.EASE_IN_OUT).set_delay(0.1)

	await get_tree().create_timer(1.7).timeout
	_go_next()

func _unhandled_input(event: InputEvent) -> void:
	if _leaving:
		return
	if event is InputEventScreenTouch and event.pressed:
		_go_next()
	elif event is InputEventKey and event.pressed:
		_go_next()

func _go_next() -> void:
	if _leaving:
		return
	_leaving = true
	GameManager.go_to_main_menu()

class _EmblemCanvas extends Control:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		draw_circle(c + Vector2(0, -40), 190.0, Color(0.0, 0.85, 1.0, 0.055))
		draw_circle(c + Vector2(0, -40), 120.0, Color(0.55, 0.28, 1.0, 0.075))
		for i in range(6):
			var y := fposmod(_t * 45.0 + float(i) * 180.0, size.y)
			draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.0, 0.88, 1.0, 0.03), 1.0)

class _NextBuildXMark extends Control:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		draw_arc(c, 44.0, _t * 1.4, _t * 1.4 + 4.4, 32, Color("#00e5ff"), 3.2, true)
		draw_arc(c, 36.0, -_t * 1.8, -_t * 1.8 + 4.0, 28, Color("#a855f7"), 2.4, true)
		# Crisp geometric X-chevron emblem
		var pts_a := PackedVector2Array([
			c + Vector2(-18, -18), c + Vector2(-6, -18),
			c + Vector2(18, 18), c + Vector2(6, 18),
		])
		draw_colored_polygon(pts_a, Color("#00f0ff"))
		var pts_b := PackedVector2Array([
			c + Vector2(18, -18), c + Vector2(6, -18),
			c + Vector2(-18, 18), c + Vector2(-6, 18),
		])
		draw_colored_polygon(pts_b, Color("#f4f8ff"))
