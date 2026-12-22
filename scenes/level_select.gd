extends Control

## GRAVITY FLIP — Playful Kid-Friendly World & Level Select (NextBuildX).
## Big colorful adventure world cards with illustrated stripes & big PLAY buttons,
## plus 10 big chunky level buttons per world with clear star badges!

enum ViewMode { WORLDS, LEVELS }

var _mode: ViewMode = ViewMode.WORLDS
var _page: int = 0
var _selected_world: int = 1
var _safe_margin: MarginContainer
var _back_btn: Button
var _header_lbl: Label
var _star_summary: Label
var _worlds_scroll: ScrollContainer
var _worlds_list: VBoxContainer
var _page_bar: HBoxContainer
var _prev_page_btn: Button
var _next_page_btn: Button
var _page_lbl: Label
var _levels_view: VBoxContainer
var _ov_title: Label
var _ov_sub: Label
var _levels_grid: GridContainer
var _ov_card_style: StyleBoxFlat

func _ready() -> void:
	var unlocked_lvl := int(SaveManager.data["unlocked_level"])
	_selected_world = WorldThemes.get_world_id(unlocked_lvl)
	_page = int((_selected_world - 1) / 4)
	_build_ui()
	_refresh()
	get_viewport().size_changed.connect(_apply_safe_margins)

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	add_child(bg)

	_safe_margin = MarginContainer.new()
	_safe_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_safe_margin)
	_apply_safe_margins()

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	_safe_margin.add_child(root)

	# Top Bar
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	root.add_child(top)

	_back_btn = Button.new()
	_back_btn.text = "<"
	_back_btn.custom_minimum_size = Vector2(54, 54)
	_back_btn.add_theme_font_size_override("font_size", 26)
	UITheme.style_toy_button(_back_btn, UITheme.FUN_WHITE, Color("#CBD8F5"), UITheme.FUN_NAVY, 18)
	_back_btn.pressed.connect(_on_back_pressed)
	top.add_child(_back_btn)

	_header_lbl = Label.new()
	_header_lbl.text = "WORLDS!"
	_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_header_lbl, 28, UITheme.FUN_WHITE, true, UITheme.FUN_NAVY, 7)
	top.add_child(_header_lbl)

	var sp := PanelContainer.new()
	sp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sp.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, 22, 2, 5, 12, 6))
	top.add_child(sp)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 5)
	sp.add_child(srow)
	var si := StarIcon.new()
	si.custom_minimum_size = Vector2(22, 22)
	si.filled = true
	srow.add_child(si)
	_star_summary = Label.new()
	UITheme.apply_fun_font(_star_summary, 16, UITheme.FUN_NAVY, true)
	srow.add_child(_star_summary)

	# --- WORLDS LIST ---
	_worlds_scroll = ScrollContainer.new()
	_worlds_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_worlds_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(_worlds_scroll)

	_worlds_list = VBoxContainer.new()
	_worlds_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_worlds_list.add_theme_constant_override("separation", 14)
	_worlds_scroll.add_child(_worlds_list)

	_page_bar = HBoxContainer.new()
	_page_bar.add_theme_constant_override("separation", 10)
	root.add_child(_page_bar)

	_prev_page_btn = Button.new()
	_prev_page_btn.text = "< PREV"
	_prev_page_btn.custom_minimum_size = Vector2(114, 52)
	_prev_page_btn.add_theme_font_size_override("font_size", 18)
	UITheme.style_toy_button(_prev_page_btn, UITheme.FUN_WHITE, Color("#CBD8F5"), UITheme.FUN_NAVY, 18)
	_prev_page_btn.pressed.connect(func():
		if _page > 0:
			_page -= 1
			_refresh()
	)
	_page_bar.add_child(_prev_page_btn)

	_page_lbl = Label.new()
	_page_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_page_lbl, 17, UITheme.FUN_WHITE, true, UITheme.FUN_NAVY, 4)
	_page_bar.add_child(_page_lbl)

	_next_page_btn = Button.new()
	_next_page_btn.text = "NEXT >"
	_next_page_btn.custom_minimum_size = Vector2(114, 52)
	_next_page_btn.add_theme_font_size_override("font_size", 18)
	UITheme.style_toy_button(_next_page_btn, UITheme.FUN_WHITE, Color("#CBD8F5"), UITheme.FUN_NAVY, 18)
	_next_page_btn.pressed.connect(func():
		if _page < 4:
			_page += 1
			_refresh()
	)
	_page_bar.add_child(_next_page_btn)

	# --- 10 BIG LEVEL BUTTONS PER WORLD ---
	_levels_view = VBoxContainer.new()
	_levels_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_levels_view.add_theme_constant_override("separation", 12)
	root.add_child(_levels_view)

	var ov := PanelContainer.new()
	_ov_card_style = UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 24, 3, 6, 18, 12)
	ov.add_theme_stylebox_override("panel", _ov_card_style)
	_levels_view.add_child(ov)
	var ov_vb := VBoxContainer.new()
	ov_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	ov.add_child(ov_vb)
	_ov_title = Label.new()
	_ov_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_ov_title, 24, UITheme.FUN_NAVY, true)
	ov_vb.add_child(_ov_title)
	_ov_sub = Label.new()
	_ov_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_ov_sub, 15, UITheme.FUN_TEXT_SOFT, false)
	ov_vb.add_child(_ov_sub)

	var lv_scroll := ScrollContainer.new()
	lv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_levels_view.add_child(lv_scroll)

	_levels_grid = GridContainer.new()
	_levels_grid.columns = 2
	_levels_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_levels_grid.add_theme_constant_override("h_separation", 12)
	_levels_grid.add_theme_constant_override("v_separation", 12)
	lv_scroll.add_child(_levels_grid)

func _apply_safe_margins() -> void:
	if _safe_margin == null:
		return
	_safe_margin.add_theme_constant_override("margin_left", 16)
	_safe_margin.add_theme_constant_override("margin_right", 16)
	_safe_margin.add_theme_constant_override("margin_top", int(maxf(14.0, UITheme.get_safe_top_offset() * 0.6)))
	_safe_margin.add_theme_constant_override("margin_bottom", int(maxf(14.0, UITheme.get_safe_bottom_offset() * 0.6)))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_back_pressed()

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
	_star_summary.text = "%d" % SaveManager.get_total_stars()
	var showing_worlds := (_mode == ViewMode.WORLDS)
	_worlds_scroll.visible = showing_worlds
	_page_bar.visible = showing_worlds
	_levels_view.visible = not showing_worlds

	if showing_worlds:
		_header_lbl.text = "WORLDS"
		var first_w := _page * 4 + 1
		_page_lbl.text = "PAGE %d / 5" % (_page + 1)
		_prev_page_btn.disabled = (_page <= 0)
		_next_page_btn.disabled = (_page >= 4)
		for c in _worlds_list.get_children():
			c.queue_free()
		for w in range(first_w, first_w + 4):
			_worlds_list.add_child(_build_world_card(w))
	else:
		var wm := WorldThemes.get_world_meta(_selected_world)
		var p_col: Color = wm["primary"]
		_header_lbl.text = "WORLD %d" % _selected_world
		_ov_card_style.border_color = p_col.darkened(0.2)
		_ov_title.text = str(wm["name"])
		_ov_sub.text = "%d / 10 Levels Done  •  %d / 30 Stars" % [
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
			_levels_grid.add_child(_build_level_card(info, is_u, is_c, is_cur, SaveManager.get_level_stars(i), p_col))

func _build_world_card(w_id: int) -> PanelContainer:
	var wm := WorldThemes.get_world_meta(w_id)
	var p_col: Color = wm["primary"]
	var unlocked := SaveManager.is_world_unlocked(w_id)
	var cleared := SaveManager.get_world_completed_count(w_id)
	var stars := SaveManager.get_world_stars(w_id)

	var pc := PanelContainer.new()
	var card_bg := UITheme.FUN_WHITE if unlocked else Color("#DCE7F8")
	var border_col := p_col.darkened(0.18) if unlocked else Color("#9BB0D4")
	pc.add_theme_stylebox_override("panel", UITheme.make_toy_card(card_bg, border_col, 24, 3, 7, 16, 14))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	pc.add_child(row)

	# Colorful World Artwork Medallion
	var art := Panel.new()
	art.custom_minimum_size = Vector2(74, 74)
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ast := StyleBoxFlat.new()
	ast.bg_color = p_col if unlocked else Color("#94A3B8")
	ast.border_color = p_col.darkened(0.28) if unlocked else Color("#64748B")
	ast.set_border_width_all(3)
	ast.set_corner_radius_all(22)
	art.add_theme_stylebox_override("panel", ast)
	row.add_child(art)
	var acc := CenterContainer.new()
	acc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.add_child(acc)
	var num_l := Label.new()
	num_l.text = "W%d" % w_id
	UITheme.apply_extrabold_font(num_l, 26, UITheme.FUN_TEXT_DARK if unlocked else Color.WHITE)
	acc.add_child(num_l)

	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.add_theme_constant_override("separation", 4)
	row.add_child(mid)

	var name_lbl := Label.new()
	name_lbl.text = str(wm["name"])
	UITheme.apply_fun_font(name_lbl, 20, UITheme.FUN_NAVY if unlocked else Color("#64748B"), true)
	mid.add_child(name_lbl)

	var prog_lbl := Label.new()
	prog_lbl.text = ("%d / 10 Levels  •  %d Stars" % [cleared, stars]) if unlocked else ("Clear Level %d!" % ((w_id - 1) * 10))
	UITheme.apply_fun_font(prog_lbl, 14, UITheme.FUN_TEXT_SOFT, false)
	mid.add_child(prog_lbl)

	var track := ColorRect.new()
	track.custom_minimum_size = Vector2(0, 10)
	track.color = Color("#E2E8F0")
	mid.add_child(track)
	var fill := ColorRect.new()
	fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	fill.anchor_right = float(cleared) / 10.0
	fill.color = UITheme.FUN_GREEN if cleared >= 10 else (p_col if unlocked else Color("#94A3B8"))
	track.add_child(fill)

	var play_b := Button.new()
	play_b.text = "PLAY" if unlocked else "LOCK"
	play_b.custom_minimum_size = Vector2(88, 56)
	play_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	play_b.add_theme_font_size_override("font_size", 18)
	if unlocked:
		UITheme.style_toy_button(play_b, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
		play_b.pressed.connect(func(tw: int = w_id): open_world_levels(tw))
	else:
		UITheme.style_toy_button(play_b, Color("#CBD5E1"), Color("#94A3B8"), Color("#334155"), 18, 0)
		play_b.pressed.connect(func(): AudioManager.play_sfx("locked", 0.0, 0.75))
	row.add_child(play_b)
	return pc

func _build_level_card(info: Dictionary, unlocked: bool, completed: bool, is_current: bool, stars: int, w_col: Color) -> Button:
	var num := int(info["num"])
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 118)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var fill := UITheme.FUN_YELLOW if is_current else (UITheme.FUN_GREEN if completed else (w_col.lightened(0.12) if unlocked else Color("#CBD5E1")))
	var dark := UITheme.FUN_YELLOW_DARK if is_current else (UITheme.FUN_GREEN_DARK if completed else (w_col.darkened(0.28) if unlocked else Color("#94A3B8")))
	var tcol := UITheme.FUN_TEXT_DARK
	UITheme.style_toy_button(btn, fill, dark, tcol, 24)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 10
	vb.offset_right = -10
	vb.offset_top = 8
	vb.offset_bottom = -12
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var nl := Label.new()
	nl.text = str(num) if unlocked else "🔒"
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(nl, 36, tcol)
	vb.add_child(nl)

	var sr := HBoxContainer.new()
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	sr.add_theme_constant_override("separation", 4)
	sr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(sr)
	for s_i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(24, 24)
		si.filled = (unlocked and s_i < stars)
		sr.add_child(si)

	if unlocked:
		btn.pressed.connect(func(n: int = num): GameManager.start_level(n))
	else:
		btn.pressed.connect(func(): AudioManager.play_sfx("locked", 0.0, 0.75))
	return btn
