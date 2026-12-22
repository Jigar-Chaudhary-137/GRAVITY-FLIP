class_name AchievementsMenu
extends CanvasLayer

## GRAVITY FLIP — Colorful Kid-Friendly BADGES Gallery!

signal closed

var _card: PanelContainer
var _summary_lbl: Label
var _list_box: VBoxContainer
var _cat_filter: String = "ALL"
var _cat_btns: Dictionary = {}

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	bg.set_palette(Color("#9E6BFF"), Color("#5B7BFF"), Color("#29C6FF"))
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", int(maxf(16.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(16.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 26, 3, 7, 14, 16))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	var title := Label.new()
	title.text = "MY BADGES!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(title, 26, UITheme.FUN_NAVY, true)
	v.add_child(title)

	_summary_lbl = Label.new()
	_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_summary_lbl, 15, UITheme.FUN_PURPLE_DARK, true)
	v.add_child(_summary_lbl)

	var cat_scroll := ScrollContainer.new()
	cat_scroll.custom_minimum_size = Vector2(0, 40)
	cat_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(cat_scroll)
	var cat_row := HBoxContainer.new()
	cat_row.add_theme_constant_override("separation", 6)
	cat_scroll.add_child(cat_row)
	for cat in AchievementManager.get_categories():
		var c_str := str(cat)
		var b := Button.new()
		b.text = c_str.to_upper()
		b.custom_minimum_size = Vector2(90 if c_str != "ALL" else 60, 34)
		b.add_theme_font_size_override("font_size", 12)
		b.pressed.connect(func(tc: String = c_str):
			_cat_filter = tc
			_rebuild_list()
		)
		cat_row.add_child(b)
		_cat_btns[c_str] = b

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_list_box)

	var close_btn := Button.new()
	close_btn.text = "DONE"
	close_btn.custom_minimum_size = Vector2(0, 52)
	close_btn.add_theme_font_size_override("font_size", 20)
	UITheme.style_toy_button(close_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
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

func _rebuild_list() -> void:
	for ck in _cat_btns.keys():
		var cb: Button = _cat_btns[ck]
		var active := (str(ck) == _cat_filter)
		UITheme.style_toy_button(
			cb,
			UITheme.FUN_PURPLE if active else Color("#EEF2FF"),
			UITheme.FUN_PURPLE_DARK if active else Color("#CBD5E1"),
			UITheme.FUN_TEXT_DARK,
			14
		)

	for child in _list_box.get_children():
		child.queue_free()

	AchievementManager.evaluate_all()
	var defs := AchievementManager.get_all_definitions()
	_summary_lbl.text = "%d / %d Badges Won!" % [AchievementManager.get_unlocked_count(), defs.size()]

	for d in defs:
		var cat := str(d.get("category", "Progression"))
		if _cat_filter != "ALL" and cat != _cat_filter:
			continue
		var aid := str(d["id"])
		var unlocked := AchievementManager.is_unlocked(aid)
		var cur := AchievementManager.get_progress(aid)
		var target := maxi(1, int(d["target"]))

		var row := PanelContainer.new()
		var bg_c := Color("#FFF8DC") if unlocked else UITheme.FUN_CREAM
		var bd_c := UITheme.FUN_YELLOW_DARK if unlocked else Color("#CBD5E1")
		row.add_theme_stylebox_override("panel", UITheme.make_toy_card(bg_c, bd_c, 18, 2, 5, 12, 10))
		_list_box.add_child(row)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		row.add_child(hb)

		var medal := Panel.new()
		medal.custom_minimum_size = Vector2(52, 52)
		medal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var mst := StyleBoxFlat.new()
		mst.bg_color = UITheme.FUN_YELLOW if unlocked else Color("#DCE7F8")
		mst.border_color = UITheme.FUN_YELLOW_DARK if unlocked else Color("#94A3B8")
		mst.set_border_width_all(3)
		mst.set_corner_radius_all(26)
		medal.add_theme_stylebox_override("panel", mst)
		hb.add_child(medal)
		var mcc := CenterContainer.new()
		mcc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		medal.add_child(mcc)
		mcc.add_child(DashboardIcon.create("trophy", 26, UITheme.FUN_NAVY if unlocked else Color("#64748B"), 2.4))

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 3)
		hb.add_child(vb)

		var nm := Label.new()
		nm.text = str(d["title"])
		UITheme.apply_fun_font(nm, 16, UITheme.FUN_NAVY, true)
		vb.add_child(nm)

		var ds := Label.new()
		ds.text = str(d["desc"])
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UITheme.apply_fun_font(ds, 13, UITheme.FUN_TEXT_SOFT, false)
		vb.add_child(ds)

		if unlocked:
			var won := Label.new()
			won.text = "WON!  %s" % AchievementManager.get_unlock_date(aid)
			UITheme.apply_fun_font(won, 12, UITheme.FUN_GREEN_DARK, true)
			vb.add_child(won)
		elif target > 1:
			var pr := HBoxContainer.new()
			pr.add_theme_constant_override("separation", 8)
			vb.add_child(pr)
			var track := ColorRect.new()
			track.custom_minimum_size = Vector2(0, 9)
			track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			track.color = Color("#DCE7F8")
			pr.add_child(track)
			var fill := ColorRect.new()
			fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
			fill.anchor_right = clampf(float(cur) / float(target), 0.0, 1.0)
			fill.color = UITheme.FUN_PURPLE
			track.add_child(fill)
			var pl := Label.new()
			pl.text = "%d/%d" % [cur, target]
			UITheme.apply_fun_font(pl, 12, UITheme.FUN_NAVY, true)
			pr.add_child(pl)
