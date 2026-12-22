class_name LevelCompleteMenu
extends CanvasLayer

## Level completion overlay with animated 3-star showcase, transparent star criteria,
## coins earned, completion time, Replay, and Next Level actions.

signal replay_requested
signal next_level_requested
signal menu_requested
signal main_menu_requested

var _card: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _stars: Array[StarIcon] = []
var _criteria_labels: Array[Label] = []
var _coins_lbl: Label
var _time_lbl: Label
var _next_btn: Button
var _main_menu_btn: Button

func _ready() -> void:
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.11, 0.78)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(430, 560)
	var style := UITheme.make_panel_style(Color(0.055, 0.088, 0.23, 0.97), Color(0.0, 0.9, 1.0, 0.65), 28, 2, 0.65)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 28
	style.content_margin_bottom = 26
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	_title_lbl = Label.new()
	_title_lbl.text = "LEVEL COMPLETE"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 28)
	_title_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.text = "LEVEL 01 — FIRST LIGHT"
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.add_theme_font_size_override("font_size", 14)
	_sub_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	v.add_child(_sub_lbl)

	# 3-star showcase row
	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 14)
	star_row.custom_minimum_size = Vector2(0, 74)
	v.add_child(star_row)

	for i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(62 if i == 1 else 52, 62 if i == 1 else 52)
		si.filled = false
		star_row.add_child(si)
		_stars.append(si)

	# Transparent criteria box so players always understand how to earn all 3 stars
	var crit_panel := PanelContainer.new()
	var cs := UITheme.make_panel_style(Color(0.035, 0.055, 0.16, 0.9), Color(0.55, 0.68, 1.0, 0.25), 16, 1, 0.2)
	cs.content_margin_left = 16
	cs.content_margin_right = 16
	cs.content_margin_top = 12
	cs.content_margin_bottom = 12
	crit_panel.add_theme_stylebox_override("panel", cs)
	v.add_child(crit_panel)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	crit_panel.add_child(cv)

	for i in range(3):
		var cl := Label.new()
		cl.text = ""
		cl.add_theme_font_size_override("font_size", 14)
		cl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
		cv.add_child(cl)
		_criteria_labels.append(cl)

	# Stats strip: coins + time
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	v.add_child(stats)

	var c_box := PanelContainer.new()
	c_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var st_style := UITheme.make_panel_style(Color(0.08, 0.11, 0.28, 0.9), Color(1.0, 0.82, 0.30, 0.38), 14, 1, 0.15)
	st_style.content_margin_left = 12
	st_style.content_margin_right = 12
	st_style.content_margin_top = 10
	st_style.content_margin_bottom = 10
	c_box.add_theme_stylebox_override("panel", st_style)
	stats.add_child(c_box)

	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_theme_constant_override("separation", 6)
	c_box.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(24, 24)
	crow.add_child(ci)
	_coins_lbl = Label.new()
	_coins_lbl.text = "+0"
	_coins_lbl.add_theme_font_size_override("font_size", 20)
	_coins_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	crow.add_child(_coins_lbl)

	var t_box := PanelContainer.new()
	t_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var t_style := st_style.duplicate() as StyleBoxFlat
	t_style.border_color = Color(0.0, 0.88, 1.0, 0.38)
	t_box.add_theme_stylebox_override("panel", t_style)
	stats.add_child(t_box)

	_time_lbl = Label.new()
	_time_lbl.text = "0.0s"
	_time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_time_lbl.add_theme_font_size_override("font_size", 20)
	_time_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	t_box.add_child(_time_lbl)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 4)
	v.add_child(sp)

	_next_btn = Button.new()
	_next_btn.text = "NEXT LEVEL"
	_next_btn.custom_minimum_size = Vector2(0, 58)
	_next_btn.add_theme_font_size_override("font_size", 21)
	UITheme.apply_hero_play_button(_next_btn)
	_next_btn.pressed.connect(func(): next_level_requested.emit())
	v.add_child(_next_btn)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	v.add_child(btn_row)

	var replay_btn := Button.new()
	replay_btn.text = "REPLAY"
	replay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay_btn.custom_minimum_size = Vector2(0, 48)
	replay_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_primary_button(replay_btn, UITheme.PURPLE)
	replay_btn.pressed.connect(func(): replay_requested.emit())
	btn_row.add_child(replay_btn)

	var levels_btn := Button.new()
	levels_btn.text = "LEVELS"
	levels_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_btn.custom_minimum_size = Vector2(0, 48)
	levels_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_secondary_button(levels_btn, UITheme.CYAN)
	levels_btn.pressed.connect(func(): menu_requested.emit())
	btn_row.add_child(levels_btn)

	var menu_btn := Button.new()
	menu_btn.text = "MENU"
	menu_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_btn.custom_minimum_size = Vector2(0, 48)
	menu_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_secondary_button(menu_btn)
	menu_btn.pressed.connect(func(): main_menu_requested.emit())
	btn_row.add_child(menu_btn)
	_main_menu_btn = menu_btn

func show_results(
	level_info: Dictionary,
	completion_time: float,
	stars_collected_count: int,
	criteria_flags: Array,
	total_coins_earned: int,
	bonus_coins: int,
	is_new_best: bool,
	has_next: bool
) -> void:
	var num := int(level_info["num"])
	var th := WorldThemes.get_theme(num)
	var p_col: Color = th["primary"]
	var cs := _card.get_theme_stylebox("panel")
	if cs is StyleBoxFlat:
		(cs as StyleBoxFlat).border_color = Color(p_col.r, p_col.g, p_col.b, 0.72)
	var par := float(level_info["par_time"])
	if num == 200:
		_title_lbl.text = "ALL 200 CONQUERED!"
		_sub_lbl.text = "20/20 WORLDS  •  %d/600 STARS  •  OMEGA CHAMPION" % SaveManager.get_total_stars()
	elif num % 10 == 0:
		_title_lbl.text = "WORLD %02d CLEARED!" % int(num / 10)
		_sub_lbl.text = "LVL %03d  •  %s" % [num, str(level_info["name"])]
	else:
		_title_lbl.text = "LEVEL COMPLETE!"
		_sub_lbl.text = "LVL %03d  •  %s" % [num, str(level_info["name"])]
	_title_lbl.add_theme_color_override("font_color", p_col.lightened(0.2))
	var collected := maxi(0, total_coins_earned - bonus_coins)
	_coins_lbl.text = "+%d (+%d)" % [collected, bonus_coins] if bonus_coins > 0 else "+%d" % total_coins_earned
	_time_lbl.text = ("%.1fs  NEW!" % completion_time) if is_new_best else ("%.1fs" % completion_time)
	_next_btn.text = "NEXT LEVEL" if has_next else "MAIN MENU"
	if _main_menu_btn != null:
		_main_menu_btn.visible = has_next

	var lines := [
		["[✓] Clear the level" if bool(criteria_flags[0]) else "[ ] Clear the level", bool(criteria_flags[0])],
		["[✓] Collect 3/3 Energy Stars" if bool(criteria_flags[1]) else "[ ] Collect 3/3 Energy Stars (%d/3)" % stars_collected_count, bool(criteria_flags[1])],
		["[✓] Beat %.1fs target time" % par if bool(criteria_flags[2]) else "[ ] Beat %.1fs target (got %.1fs)" % [par, completion_time], bool(criteria_flags[2])],
	]
	for i in range(3):
		_criteria_labels[i].text = str(lines[i][0])
		_criteria_labels[i].add_theme_color_override("font_color", UITheme.GOLD_BRIGHT if bool(lines[i][1]) else UITheme.TEXT_MUTED)

	for si in _stars:
		si.filled = false

	show()
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.86, 0.86)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.18)

	# Staggered satisfying star reveal
	for i in range(3):
		if bool(criteria_flags[i]):
			var delay := 0.28 + float(i) * 0.22
			var stw := create_tween()
			stw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			stw.tween_interval(delay)
			stw.tween_callback(func(idx: int = i):
				_stars[idx].pop_fill()
				AudioManager.play_sfx("coin", 0.0, 0.55 + float(idx) * 0.12)
			)
