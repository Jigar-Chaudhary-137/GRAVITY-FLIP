class_name AchievementsMenu
extends CanvasLayer

## Scrollable Achievements gallery showing all 9 offline badges, progress bars, and rewards.

signal closed

var _card: PanelContainer
var _summary_lbl: Label
var _list_box: VBoxContainer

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
	_card.custom_minimum_size = Vector2(472, 710)
	var style := UITheme.make_panel_style(Color(0.055, 0.085, 0.22, 0.98), Color(0.0, 0.88, 1.0, 0.62), 28, 2, 0.68)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 24
	style.content_margin_bottom = 22
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	var title := Label.new()
	title.text = "ACHIEVEMENTS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	v.add_child(title)

	_summary_lbl = Label.new()
	_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_summary_lbl.add_theme_font_size_override("font_size", 14)
	_summary_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(_summary_lbl)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 510)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_list_box)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(0, 48)
	close_btn.add_theme_font_size_override("font_size", 16)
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
	_rebuild_list()
	show()
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.88, 0.88)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _rebuild_list() -> void:
	for child in _list_box.get_children():
		child.queue_free()

	AchievementManager.evaluate_all()
	var defs := AchievementManager.get_all_definitions()
	_summary_lbl.text = "%d / %d UNLOCKED" % [AchievementManager.get_unlocked_count(), defs.size()]

	for d in defs:
		var aid := str(d["id"])
		var unlocked := AchievementManager.is_unlocked(aid)
		var cur := AchievementManager.get_progress(aid)
		var target := maxi(1, int(d["target"]))

		var row := PanelContainer.new()
		var border := UITheme.GOLD_BRIGHT if unlocked else Color(0.28, 0.40, 0.65, 0.45)
		var bg := Color(0.08, 0.12, 0.28, 0.96) if unlocked else Color(0.038, 0.056, 0.15, 0.92)
		var rs := UITheme.make_panel_style(bg, border, 16, 2 if unlocked else 1, 0.25 if unlocked else 0.10)
		rs.content_margin_left = 14
		rs.content_margin_right = 14
		rs.content_margin_top = 10
		rs.content_margin_bottom = 10
		row.add_theme_stylebox_override("panel", rs)
		_list_box.add_child(row)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		row.add_child(vb)

		var top := HBoxContainer.new()
		vb.add_child(top)

		var nm := Label.new()
		nm.text = str(d["title"])
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.add_theme_font_size_override("font_size", 16)
		nm.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT if unlocked else UITheme.TEXT_WHITE)
		top.add_child(nm)

		var badge := Label.new()
		badge.text = "UNLOCKED" if unlocked else "+%d COINS" % int(d["reward"])
		badge.add_theme_font_size_override("font_size", 12)
		badge.add_theme_color_override("font_color", UITheme.SUCCESS if unlocked else UITheme.GOLD_BRIGHT)
		top.add_child(badge)

		var ds := Label.new()
		ds.text = str(d["desc"])
		ds.add_theme_font_size_override("font_size", 12)
		ds.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		vb.add_child(ds)

		if not unlocked and target > 1:
			var pb_row := HBoxContainer.new()
			pb_row.add_theme_constant_override("separation", 8)
			vb.add_child(pb_row)

			var track := ColorRect.new()
			track.custom_minimum_size = Vector2(260, 7)
			track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			track.color = Color(0.11, 0.16, 0.34)
			pb_row.add_child(track)

			var fill := ColorRect.new()
			fill.size = Vector2(260.0 * clampf(float(cur) / float(target), 0.0, 1.0), 7)
			fill.color = UITheme.CYAN
			track.add_child(fill)

			var pl := Label.new()
			pl.text = "%d/%d" % [cur, target]
			pl.add_theme_font_size_override("font_size", 11)
			pl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
			pb_row.add_child(pl)
