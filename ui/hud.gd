class_name GameHUD
extends CanvasLayer

## Clean, high-contrast gameplay HUD kept strictly inside the top ceiling rail band
## so the entire neon gameplay corridor stays 100% unobstructed.

signal pause_pressed

var _level_label: Label
var _world_label: Label
var _star_icons: Array[StarIcon] = []
var _coin_label: Label
var _progress_fill: ColorRect
var _progress_knob: ColorRect
var _progress_track: Control
var _pause_btn: Button
var _coin_pill: PanelContainer

func _ready() -> void:
	layer = 20
	_build_ui()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Top bar safely inside y = 0..112 (nudged down gracefully on notched mobile screens)
	var safe_y := UITheme.get_safe_top_offset() * 0.45
	var bar := Control.new()
	bar.position = Vector2(18, 16 + safe_y)
	bar.size = Vector2(504, 56)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar)

	# Pause button (left)
	_pause_btn = Button.new()
	_pause_btn.text = "II"
	_pause_btn.position = Vector2(0, 4)
	_pause_btn.size = Vector2(48, 48)
	_pause_btn.add_theme_font_size_override("font_size", 18)
	UITheme.apply_icon_button(_pause_btn, UITheme.CYAN)
	_pause_btn.pressed.connect(func(): pause_pressed.emit())
	bar.add_child(_pause_btn)

	# Level badge + tiny world theme name stacked neatly
	_level_label = Label.new()
	_level_label.text = "LVL 01"
	_level_label.position = Vector2(58, 7)
	_level_label.size = Vector2(124, 24)
	_level_label.add_theme_font_size_override("font_size", 17)
	_level_label.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	bar.add_child(_level_label)

	_world_label = Label.new()
	_world_label.text = "NEON CITY"
	_world_label.position = Vector2(58, 29)
	_world_label.size = Vector2(128, 18)
	_world_label.add_theme_font_size_override("font_size", 10)
	_world_label.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	bar.add_child(_world_label)

	# Three star slots (centered slightly right to give room for world name)
	var stars_box := HBoxContainer.new()
	stars_box.position = Vector2(204, 9)
	stars_box.size = Vector2(124, 38)
	stars_box.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_box.add_theme_constant_override("separation", 5)
	stars_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(stars_box)

	for i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(34, 34)
		si.filled = false
		stars_box.add_child(si)
		_star_icons.append(si)

	# Coin counter pill (right)
	_coin_pill = PanelContainer.new()
	_coin_pill.position = Vector2(394, 8)
	_coin_pill.size = Vector2(110, 40)
	_coin_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ps := UITheme.make_panel_style(Color(0.05, 0.08, 0.22, 0.85), Color(1.0, 0.82, 0.30, 0.5), 20, 2, 0.25)
	ps.content_margin_left = 10
	ps.content_margin_right = 12
	ps.content_margin_top = 4
	ps.content_margin_bottom = 4
	_coin_pill.add_theme_stylebox_override("panel", ps)
	bar.add_child(_coin_pill)

	var coin_row := HBoxContainer.new()
	coin_row.alignment = BoxContainer.ALIGNMENT_CENTER
	coin_row.add_theme_constant_override("separation", 6)
	coin_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coin_pill.add_child(coin_row)

	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(22, 22)
	coin_row.add_child(ci)

	_coin_label = Label.new()
	_coin_label.text = "0"
	_coin_label.add_theme_font_size_override("font_size", 18)
	_coin_label.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	coin_row.add_child(_coin_label)

	# Sleek slim progress bar sitting right above the ceiling energy rail
	var track_bg := Panel.new()
	track_bg.position = Vector2(22, 86)
	track_bg.size = Vector2(496, 10)
	track_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(0.09, 0.14, 0.32, 0.85)
	ts.border_color = Color(0.0, 0.88, 1.0, 0.32)
	ts.set_border_width_all(1)
	ts.set_corner_radius_all(5)
	track_bg.add_theme_stylebox_override("panel", ts)
	root.add_child(track_bg)
	_progress_track = track_bg

	_progress_fill = ColorRect.new()
	_progress_fill.color = UITheme.CYAN
	_progress_fill.position = Vector2(2, 2)
	_progress_fill.size = Vector2(0, 6)
	_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track_bg.add_child(_progress_fill)

	_progress_knob = ColorRect.new()
	_progress_knob.color = Color.WHITE
	_progress_knob.position = Vector2(-2, -1)
	_progress_knob.size = Vector2(8, 12)
	_progress_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track_bg.add_child(_progress_knob)

func setup_level(level_num: int, theme: Dictionary = {}) -> void:
	var th := theme if not theme.is_empty() else WorldThemes.get_theme(level_num)
	var p_col: Color = th["primary"]
	_level_label.text = "LVL %02d" % level_num
	_level_label.add_theme_color_override("font_color", p_col.lightened(0.22))
	if _world_label != null:
		_world_label.text = str(th["title"])
	_progress_fill.color = p_col
	if _progress_track is Panel:
		var ts := (_progress_track as Panel).get_theme_stylebox("panel")
		if ts is StyleBoxFlat:
			(ts as StyleBoxFlat).border_color = Color(p_col.r, p_col.g, p_col.b, 0.45)
	_coin_label.text = "0"
	for si in _star_icons:
		si.filled = false
	set_progress(0.0)

func set_star_collected(idx: int) -> void:
	if idx >= 0 and idx < _star_icons.size():
		_star_icons[idx].pop_fill()

func set_coins(amount: int) -> void:
	_coin_label.text = str(amount)
	_coin_pill.pivot_offset = _coin_pill.size * 0.5
	var tw := create_tween()
	tw.tween_property(_coin_pill, "scale", Vector2(1.12, 1.12), 0.08)
	tw.tween_property(_coin_pill, "scale", Vector2.ONE, 0.12)

func is_point_in_pause_button(screen_pos: Vector2) -> bool:
	if _pause_btn == null:
		return false
	return _pause_btn.get_global_rect().grow(10.0).has_point(screen_pos)

func set_progress(p: float) -> void:
	var ratio := clampf(p, 0.0, 1.0)
	var max_w := _progress_track.size.x - 4.0
	var fw := max_w * ratio
	_progress_fill.size.x = fw
	_progress_knob.position.x = fw - 2.0
