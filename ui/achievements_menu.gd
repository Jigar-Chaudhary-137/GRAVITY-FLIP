class_name AchievementsMenu
extends CanvasLayer

## GRAVITY FLIP 4.0 — Achievements & Badges screen with category filters,
## unlock dates, coin/XP/reward-skin tags, and crisp progress bars.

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
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.09, 0.88)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", int(maxf(16.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(16.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_BG, UITheme.DASH_BORDER, 22, 1, 14, 16))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	var title := Label.new()
	title.text = "ACHIEVEMENTS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22 + UITheme.get_ui_scale_delta())
	title.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	v.add_child(title)

	_summary_lbl = Label.new()
	_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_summary_lbl.add_theme_font_size_override("font_size", 12)
	_summary_lbl.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	v.add_child(_summary_lbl)

	# Horizontally scrollable category pills
	var cat_scroll := ScrollContainer.new()
	cat_scroll.custom_minimum_size = Vector2(0, 34)
	cat_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(cat_scroll)
	var cat_row := HBoxContainer.new()
	cat_row.add_theme_constant_override("separation", 5)
	cat_scroll.add_child(cat_row)
	for cat in AchievementManager.get_categories():
		var c_str := str(cat)
		var b := Button.new()
		b.text = c_str.to_upper()
		b.custom_minimum_size = Vector2(80 if c_str != "ALL" else 56, 30)
		b.add_theme_font_size_override("font_size", 9)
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
	_list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_list_box)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(0, 44)
	close_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_dash_button(close_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 12, UITheme.DASH_TEXT)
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
	if not bool(SaveManager.data.get("reduced_motion", false)):
		_card.modulate.a = 0.0
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _rebuild_list() -> void:
	for ck in _cat_btns.keys():
		var cb: Button = _cat_btns[ck]
		var active := (str(ck) == _cat_filter)
		UITheme.style_dash_button(
			cb,
			Color("#15304F") if active else UITheme.DASH_CARD,
			UITheme.DASH_CARD_HOV,
			UITheme.DASH_CYAN if active else UITheme.DASH_BORDER,
			9,
			UITheme.DASH_CYAN if active else UITheme.DASH_MUTED
		)

	for child in _list_box.get_children():
		child.queue_free()

	AchievementManager.evaluate_all()
	var defs := AchievementManager.get_all_definitions()
	_summary_lbl.text = "%d / %d UNLOCKED  •  %s" % [AchievementManager.get_unlocked_count(), defs.size(), _cat_filter.to_upper()]

	for d in defs:
		var cat := str(d.get("category", "Progression"))
		if _cat_filter != "ALL" and cat != _cat_filter:
			continue
		var aid := str(d["id"])
		var unlocked := AchievementManager.is_unlocked(aid)
		var cur := AchievementManager.get_progress(aid)
		var target := maxi(1, int(d["target"]))
		var udate := AchievementManager.get_unlock_date(aid)

		var row := PanelContainer.new()
		var border := UITheme.DASH_GOLD if unlocked else UITheme.DASH_BORDER
		var bg := Color("#16233B") if unlocked else UITheme.DASH_CARD
		row.add_theme_stylebox_override("panel", UITheme.make_dash_card(bg, border, 14, 1, 12, 10))
		_list_box.add_child(row)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		row.add_child(hb)

		var icon_bg := Panel.new()
		icon_bg.custom_minimum_size = Vector2(36, 36)
		icon_bg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_bg.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_SEC, border, 10, 1, 0, 0))
		hb.add_child(icon_bg)
		var icc := CenterContainer.new()
		icc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon_bg.add_child(icc)
		icc.add_child(DashboardIcon.create("trophy", 18, UITheme.DASH_GOLD if unlocked else Color("#52637F"), 1.8))

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 3)
		hb.add_child(vb)

		var top := HBoxContainer.new()
		vb.add_child(top)
		var nm := Label.new()
		nm.text = str(d["title"])
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.add_theme_font_size_override("font_size", 13)
		nm.add_theme_color_override("font_color", UITheme.DASH_GOLD if unlocked else UITheme.DASH_TEXT)
		top.add_child(nm)

		var badge := Label.new()
		badge.text = ("UNLOCKED" if udate.is_empty() else udate) if unlocked else ("+%dc +%dXP" % [int(d["reward"]), int(d.get("xp", 50))])
		badge.add_theme_font_size_override("font_size", 10)
		badge.add_theme_color_override("font_color", UITheme.DASH_GREEN if unlocked else UITheme.DASH_GOLD)
		top.add_child(badge)

		var ds := Label.new()
		ds.text = "%s  •  %s" % [cat, str(d["desc"])]
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.add_theme_font_size_override("font_size", 11)
		ds.add_theme_color_override("font_color", UITheme.DASH_MUTED)
		vb.add_child(ds)

		if not unlocked and target > 1:
			var pb_row := HBoxContainer.new()
			pb_row.add_theme_constant_override("separation", 8)
			vb.add_child(pb_row)
			var track := ColorRect.new()
			track.custom_minimum_size = Vector2(0, 6)
			track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			track.color = Color("#1B2A48")
			pb_row.add_child(track)
			var fill := ColorRect.new()
			fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
			fill.anchor_right = clampf(float(cur) / float(target), 0.0, 1.0)
			fill.color = UITheme.DASH_CYAN
			track.add_child(fill)
			var pl := Label.new()
			pl.text = "%d/%d" % [cur, target]
			pl.add_theme_font_size_override("font_size", 10)
			pl.add_theme_color_override("font_color", UITheme.DASH_CYAN)
			pb_row.add_child(pl)
