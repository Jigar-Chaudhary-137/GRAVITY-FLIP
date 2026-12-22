extends Control

## 20-World, 200-Level Paginated Selector for GRAVITY FLIP 3.0 (Next BuildX).
## Two crisp modes:
##   1) WORLDS OVERVIEW: 4 large rich world cards per page (5 pages = 20 worlds)
##   2) WORLD LEVELS: 10 clean level cards inside the chosen world (2x5 grid)

enum ViewMode { WORLDS, LEVELS }

var _mode: ViewMode = ViewMode.WORLDS
var _page: int = 0 # 0..4 (4 worlds per page)
var _selected_world: int = 1
var _bg: NeonBackground
var _star_summary: Label
var _header_lbl: Label
var _back_btn: Button
var _page_bar: HBoxContainer
var _page_lbl: Label
var _prev_page_btn: Button
var _next_page_btn: Button
var _worlds_grid: GridContainer
var _levels_header: PanelContainer
var _levels_header_style: StyleBoxFlat
var _levels_title_lbl: Label
var _levels_meta_lbl: Label
var _levels_grid: GridContainer

func _ready() -> void:
	var unlocked_lvl := int(SaveManager.data["unlocked_level"])
	_selected_world = WorldThemes.get_world_id(unlocked_lvl)
	_page = int((_selected_world - 1) / 4)
	_build_ui()
	_refresh()

func _build_ui() -> void:
	_bg = NeonBackground.new()
	_bg.auto_scroll_speed = 24.0
	add_child(_bg)

	var tint := ColorRect.new()
	tint.color = Color(0.025, 0.04, 0.12, 0.54)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tint)

	var safe_y := UITheme.get_safe_top_offset() * 0.5
	_back_btn = Button.new()
	_back_btn.text = "<"
	_back_btn.position = Vector2(20, 20 + safe_y)
	_back_btn.size = Vector2(46, 46)
	_back_btn.add_theme_font_size_override("font_size", 22)
	UITheme.apply_icon_button(_back_btn, UITheme.CYAN)
	_back_btn.pressed.connect(_on_back_pressed)
	add_child(_back_btn)

	_header_lbl = Label.new()
	_header_lbl.text = "WORLD SELECT"
	_header_lbl.position = Vector2(0, 22 + safe_y)
	_header_lbl.size = Vector2(540, 42)
	_header_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_header_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_header_lbl.add_theme_font_size_override("font_size", 22)
	_header_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	add_child(_header_lbl)

	var sp := PanelContainer.new()
	sp.position = Vector2(398, 24 + safe_y)
	sp.size = Vector2(122, 38)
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
	_star_summary.text = "%d/600" % SaveManager.get_total_stars()
	_star_summary.add_theme_font_size_override("font_size", 14)
	_star_summary.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	srow.add_child(_star_summary)

	# --- WORLDS OVERVIEW MODE ---
	_worlds_grid = GridContainer.new()
	_worlds_grid.columns = 1
	_worlds_grid.position = Vector2(22, 86 + safe_y)
	_worlds_grid.size = Vector2(496, 740)
	_worlds_grid.add_theme_constant_override("v_separation", 14)
	add_child(_worlds_grid)

	_page_bar = HBoxContainer.new()
	_page_bar.position = Vector2(48, 846 + safe_y)
	_page_bar.size = Vector2(444, 52)
	_page_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_page_bar.add_theme_constant_override("separation", 16)
	add_child(_page_bar)

	_prev_page_btn = Button.new()
	_prev_page_btn.text = "< PREV"
	_prev_page_btn.custom_minimum_size = Vector2(118, 46)
	_prev_page_btn.add_theme_font_size_override("font_size", 14)
	UITheme.apply_secondary_button(_prev_page_btn, UITheme.CYAN)
	_prev_page_btn.pressed.connect(func():
		if _page > 0:
			_page -= 1
			_refresh()
	)
	_page_bar.add_child(_prev_page_btn)

	_page_lbl = Label.new()
	_page_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page_lbl.add_theme_font_size_override("font_size", 15)
	_page_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	_page_bar.add_child(_page_lbl)

	_next_page_btn = Button.new()
	_next_page_btn.text = "NEXT >"
	_next_page_btn.custom_minimum_size = Vector2(118, 46)
	_next_page_btn.add_theme_font_size_override("font_size", 14)
	UITheme.apply_secondary_button(_next_page_btn, UITheme.CYAN)
	_next_page_btn.pressed.connect(func():
		if _page < 4:
			_page += 1
			_refresh()
	)
	_page_bar.add_child(_next_page_btn)

	# --- SINGLE WORLD LEVELS MODE ---
	_levels_header = PanelContainer.new()
	_levels_header.position = Vector2(22, 84 + safe_y)
	_levels_header.size = Vector2(496, 66)
	_levels_header_style = UITheme.make_panel_style(Color(0.06, 0.095, 0.26, 0.94), UITheme.CYAN, 18, 2, 0.35)
	_levels_header_style.content_margin_left = 18
	_levels_header_style.content_margin_right = 18
	_levels_header_style.content_margin_top = 8
	_levels_header_style.content_margin_bottom = 8
	_levels_header.add_theme_stylebox_override("panel", _levels_header_style)
	add_child(_levels_header)

	var lv_info := VBoxContainer.new()
	lv_info.alignment = BoxContainer.ALIGNMENT_CENTER
	_levels_header.add_child(lv_info)
	_levels_title_lbl = Label.new()
	_levels_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_levels_title_lbl.add_theme_font_size_override("font_size", 18)
	lv_info.add_child(_levels_title_lbl)
	_levels_meta_lbl = Label.new()
	_levels_meta_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_levels_meta_lbl.add_theme_font_size_override("font_size", 11)
	_levels_meta_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	lv_info.add_child(_levels_meta_lbl)

	_levels_grid = GridContainer.new()
	_levels_grid.columns = 2
	_levels_grid.position = Vector2(22, 168 + safe_y)
	_levels_grid.size = Vector2(496, 742)
	_levels_grid.add_theme_constant_override("h_separation", 12)
	_levels_grid.add_theme_constant_override("v_separation", 12)
	add_child(_levels_grid)

func _on_back_pressed() -> void:
	if _mode == ViewMode.LEVELS:
		_mode = ViewMode.WORLDS
		_refresh()
	else:
		GameManager.go_to_main_menu()

func open_world_levels(world_id: int) -> void:
	_selected_world = clampi(world_id, 1, 20)
	_page = int((_selected_world - 1) / 4)
	_mode = ViewMode.LEVELS
	_refresh()

func _refresh() -> void:
	_star_summary.text = "%d/600" % SaveManager.get_total_stars()
	var showing_worlds := (_mode == ViewMode.WORLDS)
	_worlds_grid.visible = showing_worlds
	_page_bar.visible = showing_worlds
	_levels_header.visible = not showing_worlds
	_levels_grid.visible = not showing_worlds

	if showing_worlds:
		_header_lbl.text = "WORLD SELECT (20)"
		var first_w := _page * 4 + 1
		_bg.set_theme_id(int(WorldThemes.get_world_meta(first_w)["bg_style"]))
		_page_lbl.text = "PAGE %d / 5  (W%02d–W%02d)" % [_page + 1, first_w, first_w + 3]
		_prev_page_btn.disabled = (_page <= 0)
		_next_page_btn.disabled = (_page >= 4)

		for c in _worlds_grid.get_children():
			c.queue_free()
		for w in range(first_w, first_w + 4):
			_worlds_grid.add_child(_build_world_card(w))
	else:
		var wm := WorldThemes.get_world_meta(_selected_world)
		var w_col: Color = wm["primary"]
		_header_lbl.text = "WORLD %02d" % _selected_world
		_bg.set_theme_id(int(wm["bg_style"]))
		_levels_header_style.border_color = w_col
		_levels_header_style.bg_color = Color(wm["bg"], 0.94)
		_levels_title_lbl.text = str(wm["name"])
		_levels_title_lbl.add_theme_color_override("font_color", w_col.lightened(0.22))
		_levels_meta_lbl.text = "LEVELS %s  •  %d/10 CLEARED  •  %d/30 STARS" % [
			str(wm["range"]),
			SaveManager.get_world_completed_count(_selected_world),
			SaveManager.get_world_stars(_selected_world),
		]
		for c in _levels_grid.get_children():
			c.queue_free()
		var unlocked_top := int(SaveManager.data["unlocked_level"])
		var start_l := (_selected_world - 1) * 10 + 1
		for i in range(start_l, start_l + 10):
			var info := LevelManager.get_level_info(i)
			var is_u := SaveManager.is_level_unlocked(i)
			var is_c := SaveManager.is_level_completed(i)
			var is_cur := (i == unlocked_top and not is_c)
			_levels_grid.add_child(_build_level_card(info, is_u, is_c, is_cur, SaveManager.get_level_stars(i)))

func _build_world_card(w_id: int) -> Button:
	var wm := WorldThemes.get_world_meta(w_id)
	var p_col: Color = wm["primary"]
	var s_col: Color = wm["secondary"]
	var unlocked := SaveManager.is_world_unlocked(w_id)
	var cleared := SaveManager.get_world_completed_count(w_id)
	var stars := SaveManager.get_world_stars(w_id)
	var pct := int(round(float(cleared) * 10.0))

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(496, 170)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var bg_col: Color = wm["bg"] if unlocked else (wm["bg"] as Color).darkened(0.48)
	var border_col := p_col if unlocked else Color(p_col.r * 0.4, p_col.g * 0.4, p_col.b * 0.4, 0.40)
	var sb := UITheme.make_button_style(Color(bg_col, 0.95 if unlocked else 0.72), border_col, 20, 2, Color(p_col.r, p_col.g, p_col.b, 0.22 if unlocked else 0.05), 10)
	var hb := sb.duplicate() as StyleBoxFlat
	hb.bg_color = bg_col.lightened(0.10)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", hb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	# Side neon artwork accent bar
	var stripe := ColorRect.new()
	stripe.color = Color(p_col.r, p_col.g, p_col.b, 0.9 if unlocked else 0.25)
	stripe.position = Vector2(6, 18)
	stripe.size = Vector2(7, 134)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(stripe)

	var pad := VBoxContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.offset_left = 26
	pad.offset_right = -20
	pad.offset_top = 16
	pad.offset_bottom = -14
	pad.add_theme_constant_override("separation", 6)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(top)
	var wnum := Label.new()
	wnum.text = "WORLD %02d  •  LVL %s" % [w_id, str(wm["range"])]
	wnum.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wnum.add_theme_font_size_override("font_size", 12)
	wnum.add_theme_color_override("font_color", p_col.lightened(0.22) if unlocked else UITheme.TEXT_DIM)
	top.add_child(wnum)
	var st_lbl := Label.new()
	st_lbl.text = "LOCKED" if not unlocked else ("%d%%" % pct)
	st_lbl.add_theme_font_size_override("font_size", 13)
	st_lbl.add_theme_color_override("font_color", UITheme.TEXT_DIM if not unlocked else (UITheme.SUCCESS if cleared >= 10 else UITheme.GOLD_BRIGHT))
	top.add_child(st_lbl)

	var name_lbl := Label.new()
	name_lbl.text = str(wm["name"])
	name_lbl.add_theme_font_size_override("font_size", 24)
	name_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE if unlocked else Color(0.55, 0.62, 0.78, 0.72))
	pad.add_child(name_lbl)

	var tag := Label.new()
	tag.text = str(wm["tagline"]) if unlocked else ("Clear Level %03d to unlock" % ((w_id - 1) * 10))
	tag.add_theme_font_size_override("font_size", 12)
	tag.add_theme_color_override("font_color", s_col.lightened(0.25) if unlocked else UITheme.TEXT_DIM)
	pad.add_child(tag)

	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 18)
	stats_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(stats_row)

	var prog := Label.new()
	prog.text = "LEVELS: %d / 10" % cleared
	prog.add_theme_font_size_override("font_size", 12)
	prog.add_theme_color_override("font_color", UITheme.TEXT_WHITE if unlocked else UITheme.TEXT_DIM)
	stats_row.add_child(prog)

	var star_l := Label.new()
	star_l.text = "STARS: %d / 30" % stars
	star_l.add_theme_font_size_override("font_size", 12)
	star_l.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT if unlocked else UITheme.TEXT_DIM)
	stats_row.add_child(star_l)

	# Progress bar
	var track := ColorRect.new()
	track.custom_minimum_size = Vector2(0, 7)
	track.color = Color(0.10, 0.14, 0.28, 0.90)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(track)
	var fill := ColorRect.new()
	fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	fill.anchor_right = float(cleared) / 10.0
	fill.color = p_col if unlocked else Color(0.3, 0.35, 0.45)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(fill)

	if unlocked:
		UITheme.attach_button_juice(btn)
		btn.pressed.connect(func(tw: int = w_id): open_world_levels(tw))
	else:
		btn.pressed.connect(func():
			AudioManager.play_sfx("locked", 0.0, 0.75)
			var tw := btn.create_tween()
			tw.tween_property(btn, "position:x", btn.position.x - 5.0, 0.04)
			tw.tween_property(btn, "position:x", btn.position.x + 5.0, 0.06)
			tw.tween_property(btn, "position:x", btn.position.x, 0.04)
		)
	return btn

func _build_level_card(info: Dictionary, unlocked: bool, completed: bool, is_current: bool, stars: int) -> Button:
	var num := int(info["num"])
	var th := WorldThemes.get_theme(num)
	var p_col: Color = th["primary"]
	var s_col: Color = th["secondary"]
	var base_bg: Color = th["card_bg"]

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(242, 136)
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
	num_lbl.text = "%03d" % num
	num_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	num_lbl.add_theme_font_size_override("font_size", 24)
	num_lbl.add_theme_color_override("font_color", p_col.lightened(0.2) if unlocked else UITheme.TEXT_DIM)
	top.add_child(num_lbl)

	var badge := Label.new()
	badge.text = "LOCKED" if not unlocked else ("CLEARED" if completed else ("PLAY NEXT" if is_current else str(info["difficulty"])))
	badge.add_theme_font_size_override("font_size", 10)
	badge.add_theme_color_override("font_color", UITheme.TEXT_DIM if not unlocked else (UITheme.SUCCESS if completed else (p_col.lightened(0.2) if is_current else s_col)))
	top.add_child(badge)

	var name_lbl := Label.new()
	name_lbl.text = str(info["name"])
	name_lbl.clip_text = true
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE if unlocked else Color(0.55, 0.62, 0.78, 0.72))
	pad.add_child(name_lbl)

	var sub_lbl := Label.new()
	var best_t := SaveManager.get_level_best_time(num)
	if not unlocked:
		sub_lbl.text = "Clear Level %03d to unlock" % (num - 1)
	elif best_t > 0.0:
		sub_lbl.text = "Best %.1fs  •  Target %.1fs" % [best_t, float(info["par_time"])]
	else:
		sub_lbl.text = "Target %.1fs  •  +%d coins" % [float(info["par_time"]), int(info["bonus_coins"])]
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
			var tw := btn.create_tween()
			tw.tween_property(btn, "position:x", btn.position.x - 5.0, 0.04)
			tw.tween_property(btn, "position:x", btn.position.x + 5.0, 0.06)
			tw.tween_property(btn, "position:x", btn.position.x, 0.04)
		)
	return btn
