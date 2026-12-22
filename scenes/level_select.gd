extends Control

## GRAVITY FLIP 4.0 — Professional World & Level Selection (Android Portrait Responsive).
## Unified with the dark-navy / cyan Dashboard design system while honoring each of the
## 20 worlds' unique accent identities, difficulties, completion percentages, and rewards.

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
var _overview_card: PanelContainer
var _overview_style: StyleBoxFlat
var _ov_world_tag: Label
var _ov_title: Label
var _ov_desc: Label
var _ov_diff: Label
var _ov_stats: Label
var _ov_reward: Label
var _ov_bar_fill: ColorRect
var _levels_grid: GridContainer

func _ready() -> void:
	var unlocked_lvl := int(SaveManager.data["unlocked_level"])
	_selected_world = WorldThemes.get_world_id(unlocked_lvl)
	_page = int((_selected_world - 1) / 4)
	_build_ui()
	_refresh()
	get_viewport().size_changed.connect(_apply_safe_margins)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = UITheme.DASH_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var grid_bg := _SubtleGrid.new()
	grid_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grid_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grid_bg)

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
	_back_btn.custom_minimum_size = Vector2(46, 46)
	_back_btn.add_theme_font_size_override("font_size", 20)
	UITheme.style_dash_button(_back_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 12, UITheme.DASH_TEXT)
	_back_btn.pressed.connect(_on_back_pressed)
	top.add_child(_back_btn)

	_header_lbl = Label.new()
	_header_lbl.text = "WORLD SELECT"
	_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_header_lbl.add_theme_font_size_override("font_size", 20 + UITheme.get_ui_scale_delta())
	_header_lbl.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	top.add_child(_header_lbl)

	var sp := PanelContainer.new()
	sp.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_CARD, Color(0.90, 0.72, 0.29, 0.45), 14, 1, 10, 6))
	sp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(sp)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 5)
	sp.add_child(srow)
	var si := StarIcon.new()
	si.custom_minimum_size = Vector2(18, 18)
	si.filled = true
	srow.add_child(si)
	_star_summary = Label.new()
	_star_summary.text = "%d/600" % SaveManager.get_total_stars()
	_star_summary.add_theme_font_size_override("font_size", 13)
	_star_summary.add_theme_color_override("font_color", UITheme.DASH_GOLD)
	srow.add_child(_star_summary)

	# --- WORLDS OVERVIEW MODE ---
	_worlds_scroll = ScrollContainer.new()
	_worlds_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_worlds_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(_worlds_scroll)

	_worlds_list = VBoxContainer.new()
	_worlds_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_worlds_list.add_theme_constant_override("separation", 12)
	_worlds_scroll.add_child(_worlds_list)

	_page_bar = HBoxContainer.new()
	_page_bar.add_theme_constant_override("separation", 10)
	root.add_child(_page_bar)

	_prev_page_btn = Button.new()
	_prev_page_btn.text = "< PREV"
	_prev_page_btn.custom_minimum_size = Vector2(104, 44)
	_prev_page_btn.add_theme_font_size_override("font_size", 13)
	UITheme.style_dash_button(_prev_page_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 12, UITheme.DASH_CYAN)
	_prev_page_btn.pressed.connect(func():
		if _page > 0:
			_page -= 1
			_refresh()
	)
	_page_bar.add_child(_prev_page_btn)

	_page_lbl = Label.new()
	_page_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page_lbl.add_theme_font_size_override("font_size", 12)
	_page_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	_page_bar.add_child(_page_lbl)

	_next_page_btn = Button.new()
	_next_page_btn.text = "NEXT >"
	_next_page_btn.custom_minimum_size = Vector2(104, 44)
	_next_page_btn.add_theme_font_size_override("font_size", 13)
	UITheme.style_dash_button(_next_page_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 12, UITheme.DASH_CYAN)
	_next_page_btn.pressed.connect(func():
		if _page < 4:
			_page += 1
			_refresh()
	)
	_page_bar.add_child(_next_page_btn)

	# --- DEDICATED WORLD OVERVIEW + 10-LEVEL GRID MODE ---
	_levels_view = VBoxContainer.new()
	_levels_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_levels_view.add_theme_constant_override("separation", 12)
	root.add_child(_levels_view)

	_overview_card = PanelContainer.new()
	_overview_style = UITheme.make_dash_card(UITheme.DASH_SEC, UITheme.DASH_CYAN, 18, 1, 16, 14)
	_overview_card.add_theme_stylebox_override("panel", _overview_style)
	_levels_view.add_child(_overview_card)

	var ov_vb := VBoxContainer.new()
	ov_vb.add_theme_constant_override("separation", 5)
	_overview_card.add_child(ov_vb)

	var ov_top := HBoxContainer.new()
	ov_vb.add_child(ov_top)
	_ov_world_tag = Label.new()
	_ov_world_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ov_world_tag.add_theme_font_size_override("font_size", 11)
	ov_top.add_child(_ov_world_tag)
	_ov_diff = Label.new()
	_ov_diff.add_theme_font_size_override("font_size", 11)
	ov_top.add_child(_ov_diff)

	_ov_title = Label.new()
	_ov_title.add_theme_font_size_override("font_size", 22 + UITheme.get_ui_scale_delta())
	_ov_title.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	ov_vb.add_child(_ov_title)

	_ov_desc = Label.new()
	_ov_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ov_desc.add_theme_font_size_override("font_size", 12)
	_ov_desc.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	ov_vb.add_child(_ov_desc)

	var ov_track := ColorRect.new()
	ov_track.custom_minimum_size = Vector2(0, 6)
	ov_track.color = Color("#1B2A48")
	ov_vb.add_child(ov_track)
	_ov_bar_fill = ColorRect.new()
	_ov_bar_fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_ov_bar_fill.anchor_right = 0.0
	ov_track.add_child(_ov_bar_fill)

	var ov_bot := HBoxContainer.new()
	ov_vb.add_child(ov_bot)
	_ov_stats = Label.new()
	_ov_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ov_stats.add_theme_font_size_override("font_size", 11)
	_ov_stats.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	ov_bot.add_child(_ov_stats)
	_ov_reward = Label.new()
	_ov_reward.add_theme_font_size_override("font_size", 11)
	_ov_reward.add_theme_color_override("font_color", UITheme.DASH_GOLD)
	ov_bot.add_child(_ov_reward)

	var lv_scroll := ScrollContainer.new()
	lv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_levels_view.add_child(lv_scroll)

	_levels_grid = GridContainer.new()
	_levels_grid.columns = 2
	_levels_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_levels_grid.add_theme_constant_override("h_separation", 10)
	_levels_grid.add_theme_constant_override("v_separation", 10)
	lv_scroll.add_child(_levels_grid)

func _apply_safe_margins() -> void:
	if _safe_margin == null:
		return
	_safe_margin.add_theme_constant_override("margin_left", 16)
	_safe_margin.add_theme_constant_override("margin_right", 16)
	_safe_margin.add_theme_constant_override("margin_top", int(maxf(14.0, UITheme.get_safe_top_offset() * 0.6)))
	_safe_margin.add_theme_constant_override("margin_bottom", int(maxf(14.0, UITheme.get_safe_bottom_offset() * 0.6)))

func _world_difficulty_label(world_id: int) -> String:
	if world_id <= 2: return "BEGINNER"
	if world_id <= 5: return "EASY"
	if world_id <= 9: return "MEDIUM"
	if world_id <= 13: return "HARD"
	if world_id <= 16: return "EXPERT"
	if world_id <= 19: return "MASTER"
	return "ULTIMATE"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()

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
	if not bool(SaveManager.data.get("reduced_motion", false)):
		_levels_view.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_levels_view, "modulate:a", 1.0, 0.18)

func _refresh() -> void:
	_star_summary.text = "%d/600" % SaveManager.get_total_stars()
	var showing_worlds := (_mode == ViewMode.WORLDS)
	_worlds_scroll.visible = showing_worlds
	_page_bar.visible = showing_worlds
	_levels_view.visible = not showing_worlds

	if showing_worlds:
		_header_lbl.text = "WORLD SELECT"
		var first_w := _page * 4 + 1
		_page_lbl.text = "PAGE %d / 5  •  W%02d–W%02d" % [_page + 1, first_w, first_w + 3]
		_prev_page_btn.disabled = (_page <= 0)
		_next_page_btn.disabled = (_page >= 4)
		for c in _worlds_list.get_children():
			c.queue_free()
		for w in range(first_w, first_w + 4):
			_worlds_list.add_child(_build_world_card(w))
	else:
		var wm := WorldThemes.get_world_meta(_selected_world)
		var p_col: Color = wm["primary"]
		var cleared := SaveManager.get_world_completed_count(_selected_world)
		var stars := SaveManager.get_world_stars(_selected_world)
		_header_lbl.text = "WORLD %02d" % _selected_world
		_overview_style.border_color = Color(p_col.r, p_col.g, p_col.b, 0.65)
		_ov_world_tag.text = "WORLD %02d  •  LEVELS %s" % [_selected_world, str(wm["range"])]
		_ov_world_tag.add_theme_color_override("font_color", p_col.lightened(0.2))
		_ov_diff.text = _world_difficulty_label(_selected_world)
		_ov_diff.add_theme_color_override("font_color", UITheme.DASH_GOLD)
		_ov_title.text = str(wm["name"])
		_ov_desc.text = str(wm["tagline"])
		_ov_stats.text = "%d/10 Cleared  •  %d/30 Stars  •  %d%%" % [cleared, stars, cleared * 10]
		_ov_reward.text = "Reward: +250 XP" if _selected_world < 20 else "Final: OMEGA-CORE"
		_ov_bar_fill.color = p_col
		_ov_bar_fill.anchor_right = clampf(float(cleared) / 10.0, 0.02 if cleared > 0 else 0.0, 1.0)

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

func _build_world_card(w_id: int) -> Button:
	var wm := WorldThemes.get_world_meta(w_id)
	var p_col: Color = wm["primary"]
	var unlocked := SaveManager.is_world_unlocked(w_id)
	var cleared := SaveManager.get_world_completed_count(w_id)
	var stars := SaveManager.get_world_stars(w_id)
	var pct := cleared * 10

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 152)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var border_col := Color(p_col.r, p_col.g, p_col.b, 0.55) if unlocked else UITheme.DASH_BORDER
	var bg_col := UITheme.DASH_CARD if unlocked else Color("#0B1324")
	UITheme.style_dash_button(btn, bg_col, UITheme.DASH_CARD_HOV, border_col, 16)

	var stripe := ColorRect.new()
	stripe.color = Color(p_col.r, p_col.g, p_col.b, 0.90 if unlocked else 0.25)
	stripe.position = Vector2(6, 16)
	stripe.size = Vector2(5, 120)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(stripe)

	var pad := VBoxContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.offset_left = 22
	pad.offset_right = -16
	pad.offset_top = 14
	pad.offset_bottom = -12
	pad.add_theme_constant_override("separation", 5)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(top)
	var wtag := Label.new()
	wtag.text = "WORLD %02d  •  LVL %s  •  %s" % [w_id, str(wm["range"]), _world_difficulty_label(w_id)]
	wtag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wtag.add_theme_font_size_override("font_size", 10)
	wtag.add_theme_color_override("font_color", p_col.lightened(0.22) if unlocked else UITheme.DASH_MUTED)
	top.add_child(wtag)

	var st_lbl := Label.new()
	st_lbl.text = "LOCKED" if not unlocked else ("%d%%" % pct)
	st_lbl.add_theme_font_size_override("font_size", 12)
	st_lbl.add_theme_color_override("font_color", Color("#64748B") if not unlocked else (UITheme.DASH_GREEN if cleared >= 10 else UITheme.DASH_CYAN))
	top.add_child(st_lbl)

	var title := Label.new()
	title.text = str(wm["name"])
	title.add_theme_font_size_override("font_size", 21 + UITheme.get_ui_scale_delta())
	title.add_theme_color_override("font_color", UITheme.DASH_TEXT if unlocked else Color("#6B7C99"))
	pad.add_child(title)

	var tag := Label.new()
	tag.text = str(wm["tagline"]) if unlocked else ("Clear Level %03d to unlock" % ((w_id - 1) * 10))
	tag.add_theme_font_size_override("font_size", 12)
	tag.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	pad.add_child(tag)

	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 16)
	srow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(srow)
	var lc := Label.new()
	lc.text = "%d / 10 Levels" % cleared
	lc.add_theme_font_size_override("font_size", 11)
	lc.add_theme_color_override("font_color", UITheme.DASH_TEXT if unlocked else Color("#64748B"))
	srow.add_child(lc)
	var sc := Label.new()
	sc.text = "%d / 30 Stars" % stars
	sc.add_theme_font_size_override("font_size", 11)
	sc.add_theme_color_override("font_color", UITheme.DASH_GOLD if unlocked else Color("#64748B"))
	srow.add_child(sc)

	var track := ColorRect.new()
	track.custom_minimum_size = Vector2(0, 6)
	track.color = Color("#1B2A48")
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(track)
	var fill := ColorRect.new()
	fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	fill.anchor_right = float(cleared) / 10.0
	fill.color = p_col if unlocked else Color("#334155")
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(fill)

	if unlocked:
		btn.pressed.connect(func(tw: int = w_id): open_world_levels(tw))
	else:
		btn.pressed.connect(func():
			AudioManager.play_sfx("locked", 0.0, 0.75)
			if not bool(SaveManager.data.get("reduced_motion", false)):
				var tw := btn.create_tween()
				tw.tween_property(btn, "position:x", btn.position.x - 4.0, 0.04)
				tw.tween_property(btn, "position:x", btn.position.x + 4.0, 0.05)
				tw.tween_property(btn, "position:x", btn.position.x, 0.04)
		)
	return btn

func _build_level_card(info: Dictionary, unlocked: bool, completed: bool, is_current: bool, stars: int, w_col: Color) -> Button:
	var num := int(info["num"])
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 128)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var border_col := UITheme.DASH_CYAN if is_current else (Color(w_col.r, w_col.g, w_col.b, 0.55) if completed else (UITheme.DASH_BORDER if unlocked else Color("#19263D")))
	var bg_col := Color("#162847") if is_current else (UITheme.DASH_CARD if unlocked else Color("#0B1324"))
	UITheme.style_dash_button(btn, bg_col, UITheme.DASH_CARD_HOV, border_col, 14)

	var pad := VBoxContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.offset_left = 12
	pad.offset_right = -12
	pad.offset_top = 10
	pad.offset_bottom = -8
	pad.add_theme_constant_override("separation", 3)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(top)
	var num_lbl := Label.new()
	num_lbl.text = "%03d" % num
	num_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	num_lbl.add_theme_font_size_override("font_size", 22)
	num_lbl.add_theme_color_override("font_color", UITheme.DASH_CYAN if is_current else (UITheme.DASH_TEXT if unlocked else Color("#52637F")))
	top.add_child(num_lbl)

	var badge := Label.new()
	badge.text = "LOCKED" if not unlocked else ("DONE" if completed else ("NEXT" if is_current else str(info["difficulty"])))
	badge.add_theme_font_size_override("font_size", 9)
	badge.add_theme_color_override("font_color", Color("#52637F") if not unlocked else (UITheme.DASH_GREEN if completed else (UITheme.DASH_CYAN if is_current else UITheme.DASH_MUTED)))
	top.add_child(badge)

	var name_lbl := Label.new()
	name_lbl.text = str(info["name"])
	name_lbl.clip_text = true
	name_lbl.add_theme_font_size_override("font_size", 11)
	name_lbl.add_theme_color_override("font_color", UITheme.DASH_TEXT if unlocked else Color("#64748B"))
	pad.add_child(name_lbl)

	var sub_lbl := Label.new()
	var best_t := SaveManager.get_level_best_time(num)
	if not unlocked:
		sub_lbl.text = "Clear L%03d" % (num - 1)
	elif best_t > 0.0:
		sub_lbl.text = "Best %.1fs / %.1fs" % [best_t, float(info["par_time"])]
	else:
		sub_lbl.text = "Par %.1fs • +%dc" % [float(info["par_time"]), int(info["bonus_coins"])]
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED if unlocked else Color("#475569"))
	pad.add_child(sub_lbl)

	var star_row := HBoxContainer.new()
	star_row.add_theme_constant_override("separation", 4)
	star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(star_row)
	for s_i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(20, 20)
		si.filled = (unlocked and s_i < stars)
		star_row.add_child(si)

	if unlocked:
		btn.pressed.connect(func(n: int = num): GameManager.start_level(n))
	else:
		btn.pressed.connect(func(): AudioManager.play_sfx("locked", 0.0, 0.75))
	return btn

class _SubtleGrid extends Control:
	func _draw() -> void:
		var w := size.x if size.x > 10.0 else 540.0
		var h := size.y if size.y > 10.0 else 960.0
		var x := 0.0
		while x < w:
			draw_line(Vector2(x, 0), Vector2(x, h), Color(0.15, 0.24, 0.40, 0.12), 1.0)
			x += 56.0
		var y := 0.0
		while y < h:
			draw_line(Vector2(0, y), Vector2(w, y), Color(0.15, 0.24, 0.40, 0.08), 1.0)
			y += 56.0
