class_name ProfileMenu
extends CanvasLayer

## GRAVITY FLIP 4.0 — Player Profile & Progression Modal.
## Shows avatar (equipped skin), editable player callsign, level & XP bar,
## lifetime progress bars, equipped skin badge, and quick jump to Weekly Challenges.

signal closed
signal weekly_requested

var _card: PanelContainer
var _avatar_robot: RobotVisual
var _name_input: LineEdit
var _level_lbl: Label
var _xp_lbl: Label
var _xp_fill: ColorRect
var _skin_lbl: Label
var _grid: GridContainer
var _weekly_btn: Button

func _ready() -> void:
	layer = 82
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
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", int(maxf(20.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(20.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	var cc := CenterContainer.new()
	margin.add_child(cc)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(360, 0)
	_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_BG, UITheme.DASH_BORDER, 22, 1, 18, 18))
	cc.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	var hdr := Label.new()
	hdr.text = "PLAYER PROFILE"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 22 + UITheme.get_ui_scale_delta())
	hdr.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	v.add_child(hdr)

	# Hero Identity Card
	var id_card := PanelContainer.new()
	id_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_SEC, UITheme.DASH_BORDER, 16, 1, 14, 14))
	v.add_child(id_card)

	var id_row := HBoxContainer.new()
	id_row.add_theme_constant_override("separation", 12)
	id_card.add_child(id_row)

	var av_box := Panel.new()
	av_box.custom_minimum_size = Vector2(68, 68)
	av_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	av_box.clip_contents = true
	var av_st := StyleBoxFlat.new()
	av_st.bg_color = UITheme.DASH_BG
	av_st.border_color = UITheme.DASH_CYAN
	av_st.set_border_width_all(2)
	av_st.set_corner_radius_all(34)
	av_box.add_theme_stylebox_override("panel", av_st)
	id_row.add_child(av_box)

	var av_c := Control.new()
	av_c.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	av_c.position = Vector2(0, -3)
	av_box.add_child(av_c)
	_avatar_robot = RobotVisual.new()
	_avatar_robot.scale = Vector2(0.72, 0.72)
	_avatar_robot.set_skin(SaveManager.get_selected_skin())
	av_c.add_child(_avatar_robot)

	var id_vb := VBoxContainer.new()
	id_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	id_vb.add_theme_constant_override("separation", 4)
	id_row.add_child(id_vb)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 6)
	id_vb.add_child(name_row)

	_name_input = LineEdit.new()
	_name_input.max_length = 14
	_name_input.placeholder_text = "PILOT"
	_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_input.add_theme_font_size_override("font_size", 15)
	_name_input.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	_name_input.add_theme_stylebox_override("normal", UITheme.make_dash_card(UITheme.DASH_BG, UITheme.DASH_BORDER, 8, 1, 8, 4))
	_name_input.text_submitted.connect(func(txt: String): SaveManager.set_player_name(txt))
	_name_input.focus_exited.connect(func(): SaveManager.set_player_name(_name_input.text))
	name_row.add_child(_name_input)

	_level_lbl = Label.new()
	_level_lbl.text = "LVL 1"
	_level_lbl.add_theme_font_size_override("font_size", 12)
	_level_lbl.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	id_vb.add_child(_level_lbl)

	var xp_track := ColorRect.new()
	xp_track.custom_minimum_size = Vector2(0, 8)
	xp_track.color = Color("#1B2A48")
	id_vb.add_child(xp_track)
	_xp_fill = ColorRect.new()
	_xp_fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_xp_fill.anchor_right = 0.0
	_xp_fill.color = UITheme.DASH_CYAN
	xp_track.add_child(_xp_fill)

	_xp_lbl = Label.new()
	_xp_lbl.add_theme_font_size_override("font_size", 10)
	_xp_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	id_vb.add_child(_xp_lbl)

	_skin_lbl = Label.new()
	_skin_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skin_lbl.add_theme_font_size_override("font_size", 11)
	_skin_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	v.add_child(_skin_lbl)

	# 2x3 Compact Overview Grid
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	v.add_child(_grid)

	_weekly_btn = Button.new()
	_weekly_btn.text = "WEEKLY CHALLENGES"
	_weekly_btn.custom_minimum_size = Vector2(0, 44)
	_weekly_btn.add_theme_font_size_override("font_size", 13)
	UITheme.apply_dash_primary_button(_weekly_btn)
	_weekly_btn.pressed.connect(func():
		hide()
		weekly_requested.emit()
	)
	v.add_child(_weekly_btn)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(0, 42)
	close_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_dash_button(close_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 12, UITheme.DASH_TEXT)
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
	if not bool(SaveManager.data.get("reduced_motion", false)):
		_card.modulate.a = 0.0
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _refresh() -> void:
	var lv_info := SaveManager.get_player_level_info()
	_name_input.text = SaveManager.get_player_name()
	_level_lbl.text = "PILOT LEVEL %d  •  TOTAL %d XP" % [int(lv_info["level"]), int(lv_info["total_xp"])]
	_xp_fill.anchor_right = clampf(float(lv_info["ratio"]), 0.02, 1.0)
	_xp_lbl.text = "%d / %d XP to Level %d  (+50c on level-up)" % [int(lv_info["xp_in_level"]), int(lv_info["xp_needed"]), int(lv_info["level"]) + 1]

	var sid := SaveManager.get_selected_skin()
	var sd := GameManager.get_skin_data(sid)
	_avatar_robot.set_skin(sid)
	_skin_lbl.text = "Equipped Skin: %s  (%s)" % [str(sd["name"]), str(sd.get("rarity", "COMMON"))]

	for c in _grid.get_children():
		c.queue_free()

	var tiles := [
		["COINS", str(SaveManager.get_total_coins()), UITheme.DASH_GOLD],
		["STARS", "%d / 600" % SaveManager.get_total_stars(), UITheme.DASH_GOLD],
		["WORLDS", "%d / 20" % SaveManager.get_completed_world_count(), UITheme.DASH_CYAN],
		["LEVELS", "%d / 200" % SaveManager.get_completed_level_count(), UITheme.DASH_GREEN],
		["SKINS", "%d / 50" % SaveManager.get_owned_skin_count(), Color("#C084FC")],
		["ACHIEVEMENTS", "%d / %d" % [AchievementManager.get_unlocked_count(), AchievementManager.get_all_definitions().size()], UITheme.DASH_CYAN],
	]
	for t in tiles:
		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_CARD, UITheme.DASH_BORDER, 14, 1, 10, 10))
		_grid.add_child(pc)
		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		pc.add_child(vb)
		var vl := Label.new()
		vl.text = str(t[1])
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vl.add_theme_font_size_override("font_size", 18)
		vl.add_theme_color_override("font_color", t[2])
		vb.add_child(vl)
		var ll := Label.new()
		ll.text = str(t[0])
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ll.add_theme_font_size_override("font_size", 10)
		ll.add_theme_color_override("font_color", UITheme.DASH_MUTED)
		vb.add_child(ll)

	var wk_st := WeeklyManager.get_status()
	var ccnt := int(wk_st["claimable_count"])
	_weekly_btn.text = "WEEKLY CHALLENGES (%d READY!)" % ccnt if ccnt > 0 else "WEEKLY CHALLENGES"
