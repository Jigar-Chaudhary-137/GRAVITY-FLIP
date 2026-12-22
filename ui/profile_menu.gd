class_name ProfileMenu
extends CanvasLayer

## GRAVITY FLIP — Simple, Cute Kid-Friendly Player Profile!

signal closed
signal weekly_requested

var _card: PanelContainer
var _avatar_box: Panel
var _avatar_robot: RobotVisual
var _name_input: LineEdit
var _badge_lbl: Label
var _bg_ctrl: FunBackdrop
var _level_lbl: Label
var _xp_lbl: Label
var _xp_fill: ColorRect
var _grid: GridContainer

func _ready() -> void:
	layer = 82
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	add_child(bg)
	_bg_ctrl = bg

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", int(maxf(20.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(20.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	var cc := CenterContainer.new()
	margin.add_child(cc)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(340, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 28, 3, 7, 20, 20))
	cc.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	var hdr := Label.new()
	hdr.text = "MY PROFILE"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(hdr, 26, UITheme.FUN_NAVY, true)
	v.add_child(hdr)

	var av_cc := CenterContainer.new()
	v.add_child(av_cc)
	var av_box := Panel.new()
	av_box.custom_minimum_size = Vector2(104, 104)
	av_box.clip_contents = true
	var av_st := StyleBoxFlat.new()
	av_st.bg_color = Color("#1B2A6B")
	av_st.border_color = UITheme.FUN_CYAN
	av_st.set_border_width_all(4)
	av_st.set_corner_radius_all(52)
	av_box.add_theme_stylebox_override("panel", av_st)
	av_cc.add_child(av_box)
	_avatar_box = av_box
	var av_c := Control.new()
	av_c.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	av_c.position = Vector2(0, -4)
	av_box.add_child(av_c)
	_avatar_robot = RobotVisual.new()
	_avatar_robot.scale = Vector2(1.12, 1.12)
	_avatar_robot.set_skin(SaveManager.get_selected_skin())
	_avatar_robot.set_state(RobotVisual.AnimState.VICTORY)
	av_c.add_child(_avatar_robot)

	_name_input = LineEdit.new()
	_name_input.max_length = 14
	_name_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_input.add_theme_font_override("font", UITheme.get_fun_font(true))
	_name_input.add_theme_font_size_override("font_size", 20)
	_name_input.add_theme_color_override("font_color", UITheme.FUN_NAVY)
	_name_input.add_theme_stylebox_override("normal", UITheme.make_toy_card(Color("#F0F6FF"), UITheme.FUN_BLUE, 14, 2, 4, 10, 6))
	_name_input.text_submitted.connect(func(txt: String): SaveManager.set_player_name(txt))
	_name_input.focus_exited.connect(func(): SaveManager.set_player_name(_name_input.text))
	v.add_child(_name_input)

	_level_lbl = Label.new()
	_level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_level_lbl, 19, UITheme.FUN_BLUE_DARK, true)
	v.add_child(_level_lbl)

	_badge_lbl = Label.new()
	_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(_badge_lbl, 12, UITheme.FUN_ORANGE_DARK)
	v.add_child(_badge_lbl)

	var track := ColorRect.new()
	track.custom_minimum_size = Vector2(0, 14)
	track.color = Color("#DCE7F8")
	v.add_child(track)
	_xp_fill = ColorRect.new()
	_xp_fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_xp_fill.anchor_right = 0.0
	_xp_fill.color = UITheme.FUN_GREEN
	track.add_child(_xp_fill)

	_xp_lbl = Label.new()
	_xp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_xp_lbl, 13, UITheme.FUN_TEXT_SOFT, false)
	v.add_child(_xp_lbl)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	v.add_child(_grid)

	var wk_btn := Button.new()
	wk_btn.text = "WEEKLY FUN!"
	wk_btn.custom_minimum_size = Vector2(0, 50)
	wk_btn.add_theme_font_size_override("font_size", 19)
	UITheme.style_toy_button(wk_btn, UITheme.FUN_PURPLE, UITheme.FUN_PURPLE_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
	wk_btn.pressed.connect(func():
		hide()
		weekly_requested.emit()
	)
	v.add_child(wk_btn)

	var close_btn := Button.new()
	close_btn.text = "DONE"
	close_btn.custom_minimum_size = Vector2(0, 48)
	close_btn.add_theme_font_size_override("font_size", 19)
	UITheme.style_toy_button(close_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
	close_btn.pressed.connect(func():
		SaveManager.set_player_name(_name_input.text)
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		SaveManager.set_player_name(_name_input.text)
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_refresh()
	show()

func _refresh() -> void:
	var lv_info := SaveManager.get_player_level_info()
	_name_input.text = SaveManager.get_player_name()
	_level_lbl.text = "LEVEL %d PILOT!" % int(lv_info["level"])
	_xp_fill.anchor_right = clampf(float(lv_info["ratio"]), 0.04, 1.0)
	_xp_lbl.text = "%d / %d XP to Level %d" % [int(lv_info["xp_in_level"]), int(lv_info["xp_needed"]), int(lv_info["level"]) + 1]
	_avatar_robot.set_skin(SaveManager.get_selected_skin())
	_apply_profile_cosmetics()

func _apply_profile_cosmetics() -> void:
	if CosmeticCatalog == null:
		return
	var fr := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("profile_frame"))
	if _avatar_box != null and not fr.is_empty():
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#1B2A6B")
		st.border_color = fr["primary"]
		st.set_border_width_all(5 if str(fr.get("style", "")) != "default" else 4)
		st.set_corner_radius_all(52)
		_avatar_box.add_theme_stylebox_override("panel", st)
	var np := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("profile_nameplate"))
	if _name_input != null and not np.is_empty():
		_name_input.add_theme_stylebox_override("normal", UITheme.make_toy_card(np["primary"], np["secondary"], 14, 2, 4, 10, 6))
		var is_dark := (np["primary"] as Color).get_luminance() < 0.35
		_name_input.add_theme_color_override("font_color", Color.WHITE if is_dark else UITheme.FUN_NAVY)
	var bd := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("profile_badge"))
	if _badge_lbl != null and not bd.is_empty():
		_badge_lbl.text = "BADGE: %s" % str(bd.get("label", "PILOT"))
		_badge_lbl.add_theme_color_override("font_color", bd["primary"] if (bd["primary"] as Color).get_luminance() < 0.7 else UITheme.FUN_ORANGE_DARK)
	var pbg := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("profile_bg"))
	if _bg_ctrl != null and not pbg.is_empty():
		_bg_ctrl.set_palette(pbg["primary"], pbg.get("mid", pbg["primary"]), pbg["secondary"])

	for c in _grid.get_children():
		c.queue_free()

	var tiles := [
		["COINS", str(SaveManager.get_total_coins()), Color("#FFF6CC"), UITheme.FUN_YELLOW_DARK],
		["STARS", "%d" % SaveManager.get_total_stars(), Color("#FFF6CC"), UITheme.FUN_ORANGE_DARK],
		["WORLDS", "%d / 20" % SaveManager.get_completed_world_count(), Color("#E0F4FF"), UITheme.FUN_BLUE_DARK],
		["LEVELS", "%d / 200" % SaveManager.get_completed_level_count(), Color("#E2FCEB"), UITheme.FUN_GREEN_DARK],
	]
	for t in tiles:
		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.add_theme_stylebox_override("panel", UITheme.make_toy_card(t[2], t[3], 16, 2, 4, 10, 10))
		_grid.add_child(pc)
		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		pc.add_child(vb)
		var vl := Label.new()
		vl.text = str(t[1])
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UITheme.apply_fun_font(vl, 22, UITheme.FUN_NAVY, true)
		vb.add_child(vl)
		var ll := Label.new()
		ll.text = str(t[0])
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UITheme.apply_fun_font(ll, 12, t[3], true)
		vb.add_child(ll)
