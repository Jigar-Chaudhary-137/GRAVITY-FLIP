extends Control

## 5-World, 50-Level Selection Screen for GRAVITY FLIP (Next BuildX).
## Organizes all 50 levels cleanly into 5 themed world tabs (10 levels per screen)
## with Prev/Next world arrows, world stats, locked/unlocked badges, and completion progress.

var _selected_world: int = 1
var _bg: NeonBackground
var _star_summary: Label
var _world_panel_style: StyleBoxFlat
var _world_title_lbl: Label
var _world_meta_lbl: Label
var _prev_btn: Button
var _next_btn: Button
var _tab_btns: Array[Button] = []
var _grid: GridContainer

func _ready() -> void:
	# Default to the player's highest unlocked world!
	var unlocked_lvl := int(SaveManager.data["unlocked_level"])
	_selected_world = WorldThemes.get_world_id(unlocked_lvl)
	_build_ui()
	_refresh_world()

func _build_ui() -> void:
	_bg = NeonBackground.new()
	_bg.auto_scroll_speed = 26.0
	add_child(_bg)

	var tint := ColorRect.new()
	tint.color = Color(0.025, 0.04, 0.12, 0.50)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tint)

	var safe_y := UITheme.get_safe_top_offset() * 0.5
	var back_btn := Button.new()
	back_btn.text = "<"
	back_btn.position = Vector2(20, 20 + safe_y)
	back_btn.size = Vector2(46, 46)
	back_btn.add_theme_font_size_override("font_size", 22)
	UITheme.apply_icon_button(back_btn, UITheme.CYAN)
	back_btn.pressed.connect(func(): GameManager.go_to_main_menu())
	add_child(back_btn)

	var header := Label.new()
	header.text = "SELECT WORLD"
	header.position = Vector2(0, 22 + safe_y)
	header.size = Vector2(540, 42)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 23)
	header.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	add_child(header)

	# Total stars summary (X/150)
	var sp := PanelContainer.new()
	sp.position = Vector2(408, 24 + safe_y)
	sp.size = Vector2(112, 38)
	var sps := UITheme.make_panel_style(Color(0.05, 0.08, 0.22, 0.90), Color(1.0, 0.84, 0.30, 0.52), 19, 2, 0.2)
	sps.content_margin_left = 10
	sps.content_margin_right = 12
	sps.content_margin_top = 4
	sps.content_margin_bottom = 4
	sp.add_theme_stylebox_override("panel", sps)
	add_child(sp)
	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 5)
	sp.add_child(srow)
	var sicon := StarIcon.new()
	sicon.custom_minimum_size = Vector2(18, 18)
	sicon.filled = true
	srow.add_child(sicon)
	_star_summary = Label.new()
	_star_summary.text = "%d/150" % SaveManager.get_total_stars()
	_star_summary.add_theme_font_size_override("font_size", 14)
	_star_summary.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	srow.add_child(_star_summary)

	# 5 World Selector Tabs (W1..W5)
	var tab_row := HBoxContainer.new()
	tab_row.position = Vector2(20, 76 + safe_y)
	tab_row.size = Vector2(500, 38)
	tab_row.add_theme_constant_override("separation", 8)
	add_child(tab_row)
	for w in range(1, 6):
		var wm := WorldThemes.get_world_meta(w)
		var tb := Button.new()
		tb.text = "W%d" % w
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.add_theme_font_size_override("font_size", 13)
		UITheme.apply_secondary_button(tb, wm["primary"])
		tb.pressed.connect(func(target_w: int = w):
			_selected_world = target_w
			_refresh_world()
		)
		tab_row.add_child(tb)
		_tab_btns.append(tb)

	# Active World Hero Banner with Prev/Next arrows
	var world_panel := PanelContainer.new()
	world_panel.position = Vector2(20, 122 + safe_y)
	world_panel.size = Vector2(500, 68)
	_world_panel_style = UITheme.make_panel_style(Color(0.06, 0.095, 0.26, 0.94), UITheme.CYAN, 18, 2, 0.35)
	_world_panel_style.content_margin_left = 10
	_world_panel_style.content_margin_right = 10
	_world_panel_style.content_margin_top = 6
	_world_panel_style.content_margin_bottom = 6
	world_panel.add_theme_stylebox_override("panel", _world_panel_style)
	add_child(world_panel)

	var wrow := HBoxContainer.new()
	wrow.alignment = BoxContainer.ALIGNMENT_CENTER
	world_panel.add_child(wrow)

	_prev_btn = Button.new()
	_prev_btn.text = "<"
	_prev_btn.custom_minimum_size = Vector2(40, 40)
	_prev_btn.add_theme_font_size_override("font_size", 18)
	UITheme.apply_icon_button(_prev_btn, UITheme.CYAN)
	_prev_btn.pressed.connect(func():
		if _selected_world > 1:
			_selected_world -= 1
			_refresh_world()
	)
	wrow.add_child(_prev_btn)

	var winfo := VBoxContainer.new()
	winfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	winfo.alignment = BoxContainer.ALIGNMENT_CENTER
	winfo.add_theme_constant_override("separation", 1)
	wrow.add_child(winfo)

	_world_title_lbl = Label.new()
	_world_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_world_title_lbl.add_theme_font_size_override("font_size", 17)
	winfo.add_child(_world_title_lbl)

	_world_meta_lbl = Label.new()
	_world_meta_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_world_meta_lbl.add_theme_font_size_override("font_size", 11)
	_world_meta_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	winfo.add_child(_world_meta_lbl)

	_next_btn = Button.new()
	_next_btn.text = ">"
	_next_btn.custom_minimum_size = Vector2(40, 40)
	_next_btn.add_theme_font_size_override("font_size", 18)
	UITheme.apply_icon_button(_next_btn, UITheme.CYAN)
	_next_btn.pressed.connect(func():
		if _selected_world < 5:
			_selected_world += 1
			_refresh_world()
	)
	wrow.add_child(_next_btn)

	# 2x5 Grid for the active world's 10 levels
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.position = Vector2(22, 204 + safe_y)
	_grid.size = Vector2(496, 728)
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	add_child(_grid)

func _refresh_world() -> void:
	var wm := WorldThemes.get_world_meta(_selected_world)
	var w_col: Color = wm["primary"]
	var w_unlocked := SaveManager.is_world_unlocked(_selected_world)
	var w_cleared := SaveManager.get_world_completed_count(_selected_world)
	var w_stars := SaveManager.get_world_stars(_selected_world)

	_bg.set_theme_id(1 if _selected_world == 1 else (3 if _selected_world == 2 else (8 if _selected_world == 3 else (4 if _selected_world == 4 else 9))))
	_world_panel_style.border_color = w_col if w_unlocked else Color(0.45, 0.50, 0.65, 0.45)
	_world_panel_style.bg_color = Color(wm["bg"], 0.94)
	_world_title_lbl.text = "WORLD %02d  •  %s" % [_selected_world, str(wm["name"])]
	_world_title_lbl.add_theme_color_override("font_color", w_col.lightened(0.22) if w_unlocked else UITheme.TEXT_MUTED)
	if w_unlocked:
		_world_meta_lbl.text = "LVL %s  •  %d/10 CLEARED  •  %d/30 STARS" % [str(wm["range"]), w_cleared, w_stars]
	else:
		_world_meta_lbl.text = "LOCKED  •  CLEAR LEVEL %02d TO UNLOCK" % ((_selected_world - 1) * 10)

	_prev_btn.disabled = (_selected_world <= 1)
	_next_btn.disabled = (_selected_world >= 5)
	_star_summary.text = "%d/150" % SaveManager.get_total_stars()

	for i in range(_tab_btns.size()):
		var tw_id := i + 1
		var tb := _tab_btns[i]
		var twm := WorldThemes.get_world_meta(tw_id)
		var tc: Color = twm["primary"]
		var is_sel := (tw_id == _selected_world)
		var t_open := SaveManager.is_world_unlocked(tw_id)
		tb.text = ("W%d" % tw_id) if t_open else ("W%d*" % tw_id)
		var sb := UITheme.make_button_style(tc.darkened(0.55) if is_sel else Color(0.06, 0.08, 0.20, 0.90), tc if is_sel else Color(tc.r, tc.g, tc.b, 0.42 if t_open else 0.20), 12, 2 if is_sel else 1, Color(tc.r, tc.g, tc.b, 0.28 if is_sel else 0.0), 8 if is_sel else 0)
		tb.add_theme_stylebox_override("normal", sb)
		tb.add_theme_stylebox_override("hover", sb)

	for child in _grid.get_children():
		child.queue_free()

	var unlocked_top := int(SaveManager.data["unlocked_level"])
	var start_l := (_selected_world - 1) * 10 + 1
	for i in range(start_l, start_l + 10):
		var info := LevelManager.get_level_info(i)
		var is_unlocked := SaveManager.is_level_unlocked(i)
		var is_completed := SaveManager.is_level_completed(i)
		var is_current := (i == unlocked_top and not is_completed)
		var stars := SaveManager.get_level_stars(i)
		_grid.add_child(_build_level_card(info, is_unlocked, is_completed, is_current, stars))

func _build_level_card(info: Dictionary, unlocked: bool, completed: bool, is_current: bool, stars: int) -> Button:
	var num := int(info["num"])
	var th := WorldThemes.get_theme(num)
	var p_col: Color = th["primary"]
	var s_col: Color = th["secondary"]
	var base_bg: Color = th["card_bg"]

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(242, 132)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var border_col := p_col if (unlocked and not completed) else (Color(p_col.r, p_col.g, p_col.b, 0.85) if completed else Color(p_col.r * 0.45, p_col.g * 0.45, p_col.b * 0.45, 0.40))
	var bg_col := base_bg.lightened(0.12) if is_current else (base_bg if unlocked else base_bg.darkened(0.45))
	bg_col.a = 0.96 if unlocked else 0.72
	var normal := UITheme.make_button_style(bg_col, border_col, 17, 3 if is_current else 2, Color(p_col.r, p_col.g, p_col.b, 0.34 if is_current else (0.14 if unlocked else 0.05)), 12 if is_current else 5)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg_col.lightened(0.12)
	hover.border_color = p_col.lightened(0.25)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", normal)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW

	var ribbon := ColorRect.new()
	ribbon.color = Color(p_col.r, p_col.g, p_col.b, 0.85 if unlocked else 0.25)
	ribbon.position = Vector2(18, 3)
	ribbon.size = Vector2(206, 4)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(ribbon)

	var pad := VBoxContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.offset_left = 14
	pad.offset_right = -14
	pad.offset_top = 12
	pad.offset_bottom = -9
	pad.add_theme_constant_override("separation", 3)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(top)

	var num_lbl := Label.new()
	num_lbl.text = "%02d" % num
	num_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	num_lbl.add_theme_font_size_override("font_size", 26)
	num_lbl.add_theme_color_override("font_color", p_col.lightened(0.2) if unlocked else UITheme.TEXT_DIM)
	top.add_child(num_lbl)

	var badge := Label.new()
	badge.text = "LOCKED" if not unlocked else ("CLEARED" if completed else ("PLAY NEXT" if is_current else str(info["difficulty"])))
	badge.add_theme_font_size_override("font_size", 10)
	badge.add_theme_color_override("font_color", UITheme.TEXT_DIM if not unlocked else (UITheme.SUCCESS if completed else (p_col.lightened(0.2) if is_current else s_col)))
	top.add_child(badge)

	var name_lbl := Label.new()
	name_lbl.text = str(info["name"])
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE if unlocked else Color(0.55, 0.62, 0.78, 0.72))
	pad.add_child(name_lbl)

	var sub_lbl := Label.new()
	var best_t := SaveManager.get_level_best_time(num)
	if not unlocked:
		sub_lbl.text = "Clear Level %02d to unlock" % (num - 1)
	elif best_t > 0.0:
		sub_lbl.text = "Best %.1fs  •  Target %.1fs" % [best_t, float(info["par_time"])]
	else:
		sub_lbl.text = "%s  •  %.1fs" % [str(info["subtitle"]), float(info["par_time"])]
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED if unlocked else UITheme.TEXT_DIM)
	pad.add_child(sub_lbl)

	var star_row := HBoxContainer.new()
	star_row.add_theme_constant_override("separation", 4)
	star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(star_row)

	for s_i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(22, 22)
		si.filled = (unlocked and s_i < stars)
		star_row.add_child(si)

	if unlocked:
		UITheme.attach_button_juice(btn)
		btn.pressed.connect(func(n: int = num): GameManager.start_level(n))
	else:
		btn.pressed.connect(func():
			AudioManager.play_sfx("locked", 0.0, 0.75)
			btn.pivot_offset = btn.size * 0.5
			var tw := btn.create_tween()
			tw.tween_property(btn, "position:x", btn.position.x - 5.0, 0.04)
			tw.tween_property(btn, "position:x", btn.position.x + 5.0, 0.06)
			tw.tween_property(btn, "position:x", btn.position.x, 0.04)
		)
	return btn
