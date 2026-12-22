class_name EnvironmentsMenu
extends CanvasLayer

## Separate Environment Collection screen for GRAVITY FLIP (NextBuildX).
## Lets players unlock and equip 10 visual environments OR keep "Campaign Default"
## so campaign world identities remain recognizable. Strictly cosmetic!

signal closed
signal environment_changed

var _card: PanelContainer
var _coin_lbl: Label
var _msg_lbl: Label
var _count_lbl: Label
var _preview_bg: NeonBackground
var _preview_name: Label
var _preview_meta: Label
var _preview_btn: Button
var _grid: GridContainer
var _selected_id: String = "campaign_default"

var _confirm_overlay: ColorRect
var _confirm_text: Label
var _pending_env: Dictionary = {}

func _ready() -> void:
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	_selected_id = SaveManager.get_selected_environment()
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	bg.respect_menu_theme = true
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", int(maxf(14.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(14.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 26, 3, 7, 12, 12))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_card.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)
	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(tvb)
	var t := Label.new()
	t.text = "ENVIRONMENTS"
	UITheme.apply_extrabold_font(t, 24, UITheme.FUN_NAVY)
	tvb.add_child(t)
	_count_lbl = Label.new()
	UITheme.apply_fun_font(_count_lbl, 12, UITheme.FUN_CYAN_DARK, true)
	tvb.add_child(_count_lbl)

	var coin_pill := PanelContainer.new()
	coin_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin_pill.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, 20, 2, 4, 10, 6))
	hdr.add_child(coin_pill)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 5)
	coin_pill.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(20, 20)
	crow.add_child(ci)
	_coin_lbl = Label.new()
	UITheme.apply_extrabold_font(_coin_lbl, 17, UITheme.FUN_NAVY)
	crow.add_child(_coin_lbl)

	# Note clarifying cosmetic-only behavior
	var note := Label.new()
	note.text = "Visual only • Does not alter obstacle collisions or difficulty"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(note, 11, UITheme.FUN_TEXT_SOFT, false)
	v.add_child(note)

	# Live Mini Parallax Preview
	var prev_frame := Panel.new()
	prev_frame.custom_minimum_size = Vector2(0, 148)
	prev_frame.clip_contents = true
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color("#070d1f")
	pst.border_color = UITheme.FUN_NAVY
	pst.set_border_width_all(3)
	pst.set_corner_radius_all(18)
	prev_frame.add_theme_stylebox_override("panel", pst)
	v.add_child(prev_frame)

	_preview_bg = NeonBackground.new()
	_preview_bg.auto_scroll_speed = 42.0
	_preview_bg.scale = Vector2(0.92, 0.34)
	_preview_bg.position = Vector2(0, -40)
	prev_frame.add_child(_preview_bg)

	var p_overlay := PanelContainer.new()
	p_overlay.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	p_overlay.offset_top = -54
	p_overlay.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.03, 0.05, 0.14, 0.80), Color.TRANSPARENT, 0, 0, 0.0))
	prev_frame.add_child(p_overlay)

	var p_row := HBoxContainer.new()
	p_row.add_theme_constant_override("separation", 8)
	p_overlay.add_child(p_row)
	var pvb := VBoxContainer.new()
	pvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_row.add_child(pvb)
	_preview_name = Label.new()
	UITheme.apply_extrabold_font(_preview_name, 16, Color.WHITE)
	pvb.add_child(_preview_name)
	_preview_meta = Label.new()
	UITheme.apply_fun_font(_preview_meta, 11, Color("#99F6E4"), false)
	pvb.add_child(_preview_meta)
	_preview_btn = Button.new()
	_preview_btn.custom_minimum_size = Vector2(128, 38)
	_preview_btn.add_theme_font_size_override("font_size", 13)
	_preview_btn.pressed.connect(_on_preview_action)
	p_row.add_child(_preview_btn)

	_msg_lbl = Label.new()
	_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_msg_lbl, 12, UITheme.FUN_RED_DARK, true)
	v.add_child(_msg_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_grid)

	var done_btn := Button.new()
	done_btn.text = "DONE"
	done_btn.custom_minimum_size = Vector2(0, 48)
	done_btn.add_theme_font_size_override("font_size", 19)
	UITheme.style_toy_button(done_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
	done_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(done_btn)

	_build_confirm_dialog()

func _build_confirm_dialog() -> void:
	_confirm_overlay = ColorRect.new()
	_confirm_overlay.color = Color(0.05, 0.08, 0.22, 0.72)
	_confirm_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.visible = false
	add_child(_confirm_overlay)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.add_child(cc)
	var box := PanelContainer.new()
	box.custom_minimum_size = Vector2(320, 0)
	box.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 24, 3, 7, 20, 18))
	cc.add_child(box)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	box.add_child(vb)
	var t := Label.new()
	t.text = "UNLOCK ENVIRONMENT"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(t, 20, UITheme.FUN_NAVY)
	vb.add_child(t)
	_confirm_text = Label.new()
	_confirm_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.apply_fun_font(_confirm_text, 15, UITheme.FUN_TEXT_SOFT, true)
	vb.add_child(_confirm_text)
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 10)
	vb.add_child(brow)
	var cancel := Button.new()
	cancel.text = "CANCEL"
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel.custom_minimum_size = Vector2(0, 46)
	UITheme.style_toy_button(cancel, Color("#E2E8F0"), Color("#94A3B8"), UITheme.FUN_NAVY, 14)
	cancel.pressed.connect(func():
		_pending_env = {}
		_confirm_overlay.visible = false
	)
	brow.add_child(cancel)
	var ok := Button.new()
	ok.text = "BUY NOW"
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok.custom_minimum_size = Vector2(0, 46)
	UITheme.style_toy_button(ok, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 14)
	ok.pressed.connect(_confirm_buy)
	brow.add_child(ok)

func open_menu() -> void:
	_msg_lbl.text = ""
	_selected_id = SaveManager.get_selected_environment()
	_rebuild()
	show()

func _rebuild() -> void:
	_coin_lbl.text = str(SaveManager.get_total_coins())
	_count_lbl.text = "%d / %d Unlocked" % [SaveManager.get_owned_environment_count(), EnvironmentCatalog.get_environment_count()]
	_refresh_preview()

	for c in _grid.get_children():
		c.queue_free()

	# Campaign Default option (keeps every world's original identity)
	_grid.add_child(_make_env_card({
		"id": "campaign_default",
		"name": "World Default",
		"tagline": "Original World Look",
		"price": 0,
		"tier": "CAMPAIGN",
		"primary": Color("#00E5FF"),
		"secondary": Color("#A855F7"),
		"card_bg": Color("#0D1538"),
	}))

	for env in EnvironmentCatalog.get_all_environments():
		_grid.add_child(_make_env_card(env))

func _make_env_card(env: Dictionary) -> PanelContainer:
	var eid := str(env["id"])
	var owned := SaveManager.has_environment(eid)
	var equipped := (SaveManager.get_selected_environment() == eid)
	var selected := (_selected_id == eid)
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bd_c := UITheme.FUN_GREEN_DARK if equipped else (UITheme.FUN_BLUE if selected else Color("#CBD5E1"))
	var bg_c := Color("#E2FCEB") if equipped else (Color("#E0F2FE") if selected else UITheme.FUN_CREAM)
	pc.add_theme_stylebox_override("panel", UITheme.make_toy_card(bg_c, bd_c, 16, 3 if selected else 2, 5, 10, 8))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	pc.add_child(vb)

	var sw := ColorRect.new()
	sw.custom_minimum_size = Vector2(0, 22)
	sw.color = env["card_bg"]
	vb.add_child(sw)
	var accent_bar := ColorRect.new()
	accent_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	accent_bar.offset_top = -5
	accent_bar.color = env["primary"]
	sw.add_child(accent_bar)

	var nm := Label.new()
	nm.text = str(env["name"])
	UITheme.apply_extrabold_font(nm, 13, UITheme.FUN_NAVY)
	vb.add_child(nm)

	var st_lbl := Label.new()
	st_lbl.text = "EQUIPPED" if equipped else ("OWNED" if owned else ("LOCKED • %dc" % int(env["price"])))
	UITheme.apply_extrabold_font(st_lbl, 11, UITheme.FUN_GREEN_DARK if equipped else (UITheme.FUN_BLUE_DARK if owned else UITheme.FUN_ORANGE_DARK))
	vb.add_child(st_lbl)

	var btn := Button.new()
	btn.text = "PREVIEW" if not selected else ("EQUIPPED" if equipped else ("EQUIP" if owned else "BUY %dc" % int(env["price"])))
	btn.custom_minimum_size = Vector2(0, 32)
	btn.add_theme_font_size_override("font_size", 11)
	UITheme.style_toy_button(
		btn,
		Color("#D1FAE5") if equipped else (UITheme.FUN_YELLOW if (selected and not owned) else (UITheme.FUN_BLUE if selected else Color.WHITE)),
		UITheme.FUN_GREEN_DARK if equipped else (UITheme.FUN_YELLOW_DARK if (selected and not owned) else (UITheme.FUN_BLUE_DARK if selected else Color("#CBD5E1"))),
		UITheme.FUN_NAVY,
		10
	)
	btn.pressed.connect(func(tid: String = eid, was_sel: bool = selected):
		_msg_lbl.text = ""
		if was_sel:
			_on_preview_action()
		else:
			_selected_id = tid
			_rebuild()
	)
	vb.add_child(btn)
	return pc

func _refresh_preview() -> void:
	if _selected_id == "campaign_default":
		_preview_bg.set_theme_id(1)
		_preview_name.text = "World Default"
		_preview_meta.text = "Preserves each campaign world's original theme"
	else:
		var env := EnvironmentCatalog.get_environment(_selected_id)
		if env.is_empty():
			return
		var t := EnvironmentCatalog.build_theme_override(_selected_id, WorldThemes.get_theme(1))
		_preview_bg.set_custom_theme(t)
		_preview_name.text = str(env["name"])
		_preview_meta.text = "%s • %s" % [str(env["tier"]), str(env["tagline"])]

	var owned := SaveManager.has_environment(_selected_id)
	var equipped := (SaveManager.get_selected_environment() == _selected_id)
	if equipped:
		_preview_btn.text = "EQUIPPED"
		_preview_btn.disabled = true
		UITheme.style_toy_button(_preview_btn, Color("#D1FAE5"), UITheme.FUN_GREEN_DARK, UITheme.FUN_GREEN_DARK, 12)
	elif owned:
		_preview_btn.text = "EQUIP"
		_preview_btn.disabled = false
		UITheme.style_toy_button(_preview_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 12)
	else:
		var env := EnvironmentCatalog.get_environment(_selected_id)
		_preview_btn.text = "BUY %dc" % int(env["price"])
		_preview_btn.disabled = false
		UITheme.style_toy_button(_preview_btn, UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, UITheme.FUN_NAVY, 12)

func _on_preview_action() -> void:
	if SaveManager.has_environment(_selected_id):
		SaveManager.select_environment(_selected_id)
		_msg_lbl.text = "Environment equipped!"
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_GREEN_DARK)
		environment_changed.emit()
		_rebuild()
		return
	var env := EnvironmentCatalog.get_environment(_selected_id)
	if env.is_empty():
		return
	var price := int(env["price"])
	var bal := SaveManager.get_total_coins()
	if bal < price:
		_msg_lbl.text = "Not enough coins! Need %d more." % (price - bal)
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_RED_DARK)
		return
	_pending_env = env
	_confirm_text.text = "Unlock \"%s\" for %d coins?\nBalance after: %d coins" % [str(env["name"]), price, bal - price]
	_confirm_overlay.visible = true

func _confirm_buy() -> void:
	_confirm_overlay.visible = false
	if _pending_env.is_empty():
		return
	var env := _pending_env
	_pending_env = {}
	if SaveManager.purchase_environment(str(env["id"]), int(env["price"])):
		AudioManager.play_sfx("unlock", 0.02, 0.85)
		_msg_lbl.text = "Unlocked %s!" % str(env["name"])
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_GREEN_DARK)
		if AchievementManager != null:
			AchievementManager.evaluate_all()
		environment_changed.emit()
	_rebuild()
