extends Control

## World 01: NEON CITY Level Selection screen.
## Displays all 10 handcrafted levels, lock/unlock states, stars earned, completion badge,
## and highlights the next available level. Ready for future worlds via world navigation header.

var _world_label: Label
var _star_summary: Label

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var bg := NeonBackground.new()
	bg.auto_scroll_speed = 28.0
	add_child(bg)

	# Dark subtle vignette panel so level cards pop with crystal clarity
	var tint := ColorRect.new()
	tint.color = Color(0.025, 0.04, 0.12, 0.48)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tint)

	# Header bar
	var safe_y := UITheme.get_safe_top_offset() * 0.5
	var back_btn := Button.new()
	back_btn.text = "<"
	back_btn.position = Vector2(20, 24 + safe_y)
	back_btn.size = Vector2(48, 48)
	back_btn.add_theme_font_size_override("font_size", 22)
	UITheme.apply_icon_button(back_btn, UITheme.CYAN)
	back_btn.pressed.connect(func(): GameManager.go_to_main_menu())
	add_child(back_btn)

	var header := Label.new()
	header.text = "SELECT LEVEL"
	header.position = Vector2(0, 26 + safe_y)
	header.size = Vector2(540, 44)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 24)
	header.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	add_child(header)

	# Total stars badge (right)
	var sp := PanelContainer.new()
	sp.position = Vector2(422, 28)
	sp.size = Vector2(98, 38)
	var sps := UITheme.make_panel_style(Color(0.05, 0.08, 0.22, 0.88), Color(1.0, 0.84, 0.30, 0.48), 19, 2, 0.2)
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
	sicon.custom_minimum_size = Vector2(20, 20)
	sicon.filled = true
	srow.add_child(sicon)
	_star_summary = Label.new()
	_star_summary.text = "%d/30" % SaveManager.get_total_stars()
	_star_summary.add_theme_font_size_override("font_size", 15)
	_star_summary.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	srow.add_child(_star_summary)

	# World navigation banner (structured for future World 02+)
	var world_panel := PanelContainer.new()
	world_panel.position = Vector2(24, 92)
	world_panel.size = Vector2(492, 66)
	var wps := UITheme.make_panel_style(Color(0.06, 0.095, 0.26, 0.92), Color(0.0, 0.88, 1.0, 0.42), 18, 2, 0.35)
	wps.content_margin_left = 18
	wps.content_margin_right = 18
	wps.content_margin_top = 8
	wps.content_margin_bottom = 8
	world_panel.add_theme_stylebox_override("panel", wps)
	add_child(world_panel)

	var wrow := HBoxContainer.new()
	wrow.alignment = BoxContainer.ALIGNMENT_CENTER
	world_panel.add_child(wrow)

	var prev_w := Label.new()
	prev_w.text = "<"
	prev_w.add_theme_font_size_override("font_size", 20)
	prev_w.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	wrow.add_child(prev_w)

	var winfo := VBoxContainer.new()
	winfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	winfo.alignment = BoxContainer.ALIGNMENT_CENTER
	wrow.add_child(winfo)

	_world_label = Label.new()
	_world_label.text = "10 DISTINCT WORLDS"
	_world_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_world_label.add_theme_font_size_override("font_size", 18)
	_world_label.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	winfo.add_child(_world_label)

	var wsub := Label.new()
	wsub.text = "TAP AN UNLOCKED WORLD TO PLAY"
	wsub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wsub.add_theme_font_size_override("font_size", 11)
	wsub.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	winfo.add_child(wsub)

	var next_w := Label.new()
	next_w.text = ">"
	next_w.add_theme_font_size_override("font_size", 20)
	next_w.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	wrow.add_child(next_w)

	# 2x5 Level Cards Grid
	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(24, 178)
	grid.size = Vector2(492, 740)
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	add_child(grid)

	var unlocked_top := int(SaveManager.data["unlocked_level"])
	for i in range(1, LevelManager.get_level_count() + 1):
		var info := LevelManager.get_level_info(i)
		var is_unlocked := SaveManager.is_level_unlocked(i)
		var is_completed := SaveManager.is_level_completed(i)
		var is_current := (i == unlocked_top and not is_completed)
		var stars := SaveManager.get_level_stars(i)
		var card := _build_level_card(info, is_unlocked, is_completed, is_current, stars)
		grid.add_child(card)

func _build_level_card(info: Dictionary, unlocked: bool, completed: bool, is_current: bool, stars: int) -> Button:
	var num := int(info["num"])
	var th := WorldThemes.get_theme(num)
	var p_col: Color = th["primary"]
	var s_col: Color = th["secondary"]
	var base_bg: Color = th["card_bg"]

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(239, 134)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var border_col := p_col if (unlocked and not completed) else (Color(p_col.r, p_col.g, p_col.b, 0.85) if completed else Color(p_col.r * 0.45, p_col.g * 0.45, p_col.b * 0.45, 0.42))
	var bg_col := base_bg.lightened(0.12) if is_current else (base_bg if unlocked else base_bg.darkened(0.45))
	bg_col.a = 0.96 if unlocked else 0.72
	var normal := UITheme.make_button_style(bg_col, border_col, 18, 3 if is_current else 2, Color(p_col.r, p_col.g, p_col.b, 0.34 if is_current else (0.16 if unlocked else 0.06)), 14 if is_current else 6)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg_col.lightened(0.12)
	hover.border_color = p_col.lightened(0.25)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", normal)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW

	# Signature mini themed top color ribbon
	var ribbon := ColorRect.new()
	ribbon.color = Color(p_col.r, p_col.g, p_col.b, 0.85 if unlocked else 0.25)
	ribbon.position = Vector2(18, 3)
	ribbon.size = Vector2(203, 4)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(ribbon)

	var pad := VBoxContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.offset_left = 14
	pad.offset_right = -14
	pad.offset_top = 13
	pad.offset_bottom = -10
	pad.add_theme_constant_override("separation", 3)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)

	# Top row: number + status pill
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(top)

	var num_lbl := Label.new()
	num_lbl.text = "%02d" % num
	num_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	num_lbl.add_theme_font_size_override("font_size", 27)
	num_lbl.add_theme_color_override("font_color", p_col.lightened(0.2) if unlocked else UITheme.TEXT_DIM)
	top.add_child(num_lbl)

	var badge := Label.new()
	badge.text = "LOCKED" if not unlocked else ("CLEARED" if completed else ("PLAY NEXT" if is_current else str(info["difficulty"])))
	badge.add_theme_font_size_override("font_size", 10)
	badge.add_theme_color_override("font_color", UITheme.TEXT_DIM if not unlocked else (UITheme.SUCCESS if completed else (p_col.lightened(0.2) if is_current else s_col)))
	top.add_child(badge)

	# World theme name
	var name_lbl := Label.new()
	name_lbl.text = str(th["title"])
	name_lbl.add_theme_font_size_override("font_size", 14)
	name_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE if unlocked else Color(0.55, 0.62, 0.78, 0.72))
	pad.add_child(name_lbl)

	# Par time / subtitle
	var sub_lbl := Label.new()
	var best_t := SaveManager.get_level_best_time(num)
	if not unlocked:
		sub_lbl.text = "Clear Level %02d to unlock" % (num - 1)
	elif best_t > 0.0:
		sub_lbl.text = "Best %.1fs  •  Target %.1fs" % [best_t, float(info["par_time"])]
	else:
		sub_lbl.text = "%s  •  %.1fs" % [str(th["tagline"]), float(info["par_time"])]
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED if unlocked else UITheme.TEXT_DIM)
	pad.add_child(sub_lbl)

	# Stars row
	var star_row := HBoxContainer.new()
	star_row.add_theme_constant_override("separation", 4)
	star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(star_row)

	for s_i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(23, 23)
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
