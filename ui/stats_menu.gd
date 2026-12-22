class_name StatsMenu
extends CanvasLayer

## Personal records and lifetime statistics modal for GRAVITY FLIP 2.0.

signal closed

var _card: PanelContainer
var _grid: GridContainer

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.11, 0.80)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(462, 610)
	var style := UITheme.make_panel_style(Color(0.055, 0.085, 0.22, 0.98), Color(0.65, 0.38, 1.0, 0.65), 28, 2, 0.68)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 26
	style.content_margin_bottom = 24
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	_card.add_child(v)

	var title := Label.new()
	title.text = "STATISTICS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	v.add_child(title)

	var sub := Label.new()
	sub.text = "PERSONAL RECORDS & LIFETIME TOTALS"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(sub)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	v.add_child(_grid)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(0, 50)
	close_btn.add_theme_font_size_override("font_size", 17)
	UITheme.apply_secondary_button(close_btn)
	close_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_rebuild()
	show()
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.88, 0.88)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _rebuild() -> void:
	for c in _grid.get_children():
		c.queue_free()

	var st := SaveManager.get_stats()
	var play_sec := int(float(st.get("total_playtime", 0.0)))
	var mins := play_sec / 60
	var secs := play_sec % 60
	var playtime_str := "%dm %02ds" % [mins, secs]

	var cards := [
		{"label": "WORLDS CLEARED", "value": "%d / 20" % SaveManager.get_completed_world_count(), "col": UITheme.CYAN},
		{"label": "LEVELS CLEARED", "value": "%d / 200" % SaveManager.get_completed_level_count(), "col": UITheme.SUCCESS},
		{"label": "TOTAL STARS", "value": "%d / 600" % SaveManager.get_total_stars(), "col": UITheme.GOLD_BRIGHT},
		{"label": "SKINS OWNED", "value": "%d / 50" % SaveManager.get_owned_skin_count(), "col": Color("#ff5ec4")},
		{"label": "COINS COLLECTED", "value": str(int(st.get("total_coins_collected", 0))), "col": UITheme.GOLD_BRIGHT},
		{"label": "TOTAL PLAYTIME", "value": playtime_str, "col": UITheme.CYAN_SOFT},
		{"label": "ATTEMPTS / CRASHES", "value": "%d / %d" % [int(st.get("total_attempts", 0)), int(st.get("total_deaths", 0))], "col": UITheme.MAGENTA},
		{"label": "DAILIES / POWER-UPS", "value": "%d / %d" % [int(st.get("daily_completed", 0)), SaveManager.get_total_powerups_used()], "col": Color("#c084fc")},
	]

	for info in cards:
		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var col: Color = info["col"]
		var ps := UITheme.make_panel_style(Color(0.038, 0.056, 0.16, 0.94), Color(col.r, col.g, col.b, 0.45), 16, 1, 0.14)
		ps.content_margin_left = 12
		ps.content_margin_right = 12
		ps.content_margin_top = 14
		ps.content_margin_bottom = 14
		pc.add_theme_stylebox_override("panel", ps)
		_grid.add_child(pc)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 4)
		pc.add_child(vb)

		var val := Label.new()
		val.text = str(info["value"])
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val.add_theme_font_size_override("font_size", 24)
		val.add_theme_color_override("font_color", col)
		vb.add_child(val)

		var lbl := Label.new()
		lbl.text = str(info["label"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		vb.add_child(lbl)
