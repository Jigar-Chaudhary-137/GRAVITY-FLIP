class_name DailyAdventureMenu
extends CanvasLayer

## Dedicated Daily Adventure Dashboard (DAY 001..DAY 365).
## Completely separate from the 200-level campaign.
## Shows today's level number, name, live environment preview, difficulty,
## reward breakdown, stars, PLAY button, completion status, current/longest streak,
## next daily countdown, and previous daily completion records.

signal closed
signal play_daily_requested(day_num: int)

var _preview_bg: NeonBackground
var _day_lbl: Label
var _name_lbl: Label
var _diff_lbl: Label
var _env_lbl: Label
var _status_lbl: Label
var _streak_lbl: Label
var _best_streak_lbl: Label
var _next_lbl: Label
var _stars_row: HBoxContainer
var _reward_lbl: Label
var _play_btn: Button
var _history_box: VBoxContainer
var _today_day: int = 1

func _ready() -> void:
	layer = 83
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	bg.respect_menu_theme = true
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", int(maxf(14.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(14.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 26, 3, 7, 14, 14))
	margin.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)

	# Header
	var hdr := HBoxContainer.new()
	v.add_child(hdr)
	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(tvb)
	var title := Label.new()
	title.text = "DAILY ADVENTURE"
	UITheme.apply_extrabold_font(title, 25, UITheme.FUN_NAVY)
	tvb.add_child(title)
	var sub := Label.new()
	sub.text = "365 Unique Daily Levels • Offline-Ready"
	UITheme.apply_fun_font(sub, 12, UITheme.FUN_TEXT_SOFT, false)
	tvb.add_child(sub)

	var next_pill := PanelContainer.new()
	next_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	next_pill.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color("#EEF2FF"), UITheme.FUN_PURPLE, 14, 2, 4, 10, 6))
	hdr.add_child(next_pill)
	_next_lbl = Label.new()
	UITheme.apply_extrabold_font(_next_lbl, 11, UITheme.FUN_PURPLE_DARK)
	next_pill.add_child(_next_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 10)
	scroll.add_child(inner)

	# Hero Daily Level Card with Live Environment Preview
	var prev_panel := Panel.new()
	prev_panel.custom_minimum_size = Vector2(0, 180)
	prev_panel.clip_contents = true
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color("#080e24")
	pst.border_color = UITheme.FUN_NAVY
	pst.set_border_width_all(3)
	pst.set_corner_radius_all(20)
	prev_panel.add_theme_stylebox_override("panel", pst)
	inner.add_child(prev_panel)

	_preview_bg = NeonBackground.new()
	_preview_bg.auto_scroll_speed = 38.0
	_preview_bg.scale = Vector2(0.92, 0.36)
	_preview_bg.position = Vector2(0, -34)
	prev_panel.add_child(_preview_bg)

	var ov := VBoxContainer.new()
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.offset_left = 14
	ov.offset_right = -14
	ov.offset_top = 12
	ov.offset_bottom = -12
	ov.add_theme_constant_override("separation", 4)
	prev_panel.add_child(ov)

	var top_badges := HBoxContainer.new()
	ov.add_child(top_badges)
	_day_lbl = Label.new()
	UITheme.apply_extrabold_font(_day_lbl, 16, Color("#FFE04D"), Color("#091024"), 2)
	top_badges.add_child(_day_lbl)
	_diff_lbl = Label.new()
	_diff_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_diff_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UITheme.apply_extrabold_font(_diff_lbl, 13, Color("#7CE8FF"), Color("#091024"), 2)
	top_badges.add_child(_diff_lbl)

	_name_lbl = Label.new()
	UITheme.apply_extrabold_font(_name_lbl, 26, Color.WHITE, Color("#091024"), 3)
	ov.add_child(_name_lbl)

	_env_lbl = Label.new()
	UITheme.apply_fun_font(_env_lbl, 13, Color("#E0F2FE"), true)
	ov.add_child(_env_lbl)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ov.add_child(sp)

	var bot_row := HBoxContainer.new()
	ov.add_child(bot_row)
	_stars_row = HBoxContainer.new()
	_stars_row.add_theme_constant_override("separation", 4)
	bot_row.add_child(_stars_row)
	for _i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(28, 28)
		_stars_row.add_child(si)

	_status_lbl = Label.new()
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UITheme.apply_extrabold_font(_status_lbl, 14, Color("#4ADE80"), Color("#091024"), 2)
	bot_row.add_child(_status_lbl)

	# Reward Preview Box
	var rbox := PanelContainer.new()
	rbox.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color("#FFF8DC"), UITheme.FUN_YELLOW_DARK, 18, 2, 4, 12, 10))
	inner.add_child(rbox)
	_reward_lbl = Label.new()
	_reward_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.apply_extrabold_font(_reward_lbl, 13, UITheme.FUN_NAVY)
	rbox.add_child(_reward_lbl)

	# Big PLAY button
	_play_btn = Button.new()
	_play_btn.text = "PLAY TODAY'S ADVENTURE!"
	_play_btn.custom_minimum_size = Vector2(0, 62)
	_play_btn.add_theme_font_size_override("font_size", 21)
	UITheme.style_toy_button(_play_btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 20, 0)
	_play_btn.pressed.connect(func():
		hide()
		play_daily_requested.emit(_today_day)
	)
	inner.add_child(_play_btn)

	# Streak Trio
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	inner.add_child(srow)
	_streak_lbl = _make_stat_tile(srow, "STREAK", "0d", Color("#E2FCEB"), UITheme.FUN_GREEN_DARK)
	_best_streak_lbl = _make_stat_tile(srow, "BEST STREAK", "0d", Color("#E0F2FE"), UITheme.FUN_BLUE_DARK)

	# Recent History
	var hl := Label.new()
	hl.text = "RECENT DAILY RECORDS"
	UITheme.apply_extrabold_font(hl, 15, UITheme.FUN_NAVY)
	inner.add_child(hl)

	_history_box = VBoxContainer.new()
	_history_box.add_theme_constant_override("separation", 6)
	inner.add_child(_history_box)

	var close_btn := Button.new()
	close_btn.text = "BACK"
	close_btn.custom_minimum_size = Vector2(0, 48)
	close_btn.add_theme_font_size_override("font_size", 19)
	UITheme.style_toy_button(close_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
	close_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

func _make_stat_tile(parent: HBoxContainer, label_t: String, val_t: String, bg_c: Color, bd_c: Color) -> Label:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", UITheme.make_toy_card(bg_c, bd_c, 16, 2, 4, 8, 8))
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pc.add_child(vb)
	var vl := Label.new()
	vl.text = val_t
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(vl, 20, UITheme.FUN_NAVY)
	vb.add_child(vl)
	var ll := Label.new()
	ll.text = label_t
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(ll, 10, bd_c)
	vb.add_child(ll)
	return vl

func open_menu() -> void:
	_refresh()
	show()

func _refresh() -> void:
	var st := DailyAdventureManager.get_today_status()
	var meta: Dictionary = st["meta"]
	_today_day = int(st["day"])
	var env_id := str(meta["env_id"])
	var theme := EnvironmentCatalog.build_theme_override(env_id, WorldThemes.get_theme(1))
	_preview_bg.set_custom_theme(theme)

	_day_lbl.text = str(meta["code"])
	_name_lbl.text = str(meta["name"])
	_diff_lbl.text = str(meta["difficulty"])
	_env_lbl.text = "%s  •  %s" % [str(meta["env_name"]), str(meta["special_feature"])]
	_next_lbl.text = "NEXT: %s" % str(st["next_in_text"])

	var done := bool(st["completed"])
	var stars := int(st["stars"])
	for i in range(3):
		var si: StarIcon = _stars_row.get_child(i)
		si.filled = (i < stars)

	if done:
		_status_lbl.text = "COMPLETED! • BEST %d" % int(st["best_score"])
		_play_btn.text = "REPLAY %s" % str(meta["code"])
	else:
		_status_lbl.text = "READY TO PLAY!"
		_play_btn.text = "PLAY %s!" % str(meta["code"])

	_reward_lbl.text = "Clear: +100c  •  3 Stars: +75c  •  Bonus (%dc): +50c  •  Perfect: +25c" % int(meta["bonus_coin_target"])
	_streak_lbl.text = "%d days" % int(st["current_streak"])
	_best_streak_lbl.text = "%d days" % int(st["longest_streak"])

	for c in _history_box.get_children():
		c.queue_free()
	var hist := DailyAdventureManager.get_recent_history(10)
	if hist.is_empty():
		var empty := Label.new()
		empty.text = "No daily adventures completed yet. Start Day %03d today!" % _today_day
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UITheme.apply_fun_font(empty, 13, UITheme.FUN_TEXT_SOFT, false)
		_history_box.add_child(empty)
	else:
		for rec in hist:
			var row := PanelContainer.new()
			row.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_CREAM, Color("#CBD5E1"), 14, 2, 3, 10, 7))
			_history_box.add_child(row)
			var hb := HBoxContainer.new()
			row.add_child(hb)
			var l1 := Label.new()
			l1.text = "DAY %03d • %s" % [int(rec["day"]), str(rec["name"])]
			l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.apply_extrabold_font(l1, 12, UITheme.FUN_NAVY)
			hb.add_child(l1)
			var l2 := Label.new()
			l2.text = "%d★  %.1fs" % [int(rec["stars"]), float(rec["best_time"])]
			UITheme.apply_extrabold_font(l2, 12, UITheme.FUN_GREEN_DARK)
			hb.add_child(l2)
