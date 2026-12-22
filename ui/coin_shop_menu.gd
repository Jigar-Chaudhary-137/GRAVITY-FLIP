class_name CoinShopMenu
extends CanvasLayer

## GRAVITY FLIP — Professional Mobile-Friendly Coin Shop (NextBuildX).
## Supports all 7 cosmetic categories with live item preview, purchase confirmation,
## duplicate-purchase guard, insufficient coins message, OWNED/EQUIPPED/LOCKED labels,
## and zero real-money purchases or ads.

signal closed
signal cosmetic_changed
signal environments_requested
signal skins_requested

var _card: PanelContainer
var _coin_lbl: Label
var _msg_lbl: Label
var _cat_btns: Dictionary = {}
var _active_cat: String = "accessory"
var _sub_filter: String = "ALL"
var _sub_row: HBoxContainer
var _sub_scroll: ScrollContainer
var _preview_id: String = ""

var _preview_stage: Panel
var _preview_robot: RobotVisual
var _preview_fx: _ShopPreviewFX
var _preview_name: Label
var _preview_tier: Label
var _preview_desc: Label
var _preview_status: Label
var _preview_btn: Button
var _grid: GridContainer
var _grid_scroll: ScrollContainer

var _confirm_overlay: ColorRect
var _confirm_text: Label
var _pending_buy_item: Dictionary = {}

func _ready() -> void:
	layer = 84
	process_mode = Node.PROCESS_MODE_ALWAYS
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

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	v.add_child(hdr)

	var title_vb := VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 0)
	hdr.add_child(title_vb)

	var title := Label.new()
	title.text = "COIN SHOP"
	UITheme.apply_extrabold_font(title, 25, UITheme.FUN_NAVY)
	title_vb.add_child(title)

	var sub_title := Label.new()
	sub_title.text = "Customize your robot & game!"
	UITheme.apply_fun_font(sub_title, 12, UITheme.FUN_TEXT_SOFT, false)
	title_vb.add_child(sub_title)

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

	# Quick shortcut bar: Skins (50) & Environments (10)
	var shortcuts := HBoxContainer.new()
	shortcuts.add_theme_constant_override("separation", 8)
	v.add_child(shortcuts)

	var skins_btn := Button.new()
	skins_btn.text = "50 SKINS"
	skins_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skins_btn.custom_minimum_size = Vector2(0, 34)
	skins_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_toy_button(skins_btn, UITheme.FUN_PINK, UITheme.FUN_PINK_DARK, UITheme.FUN_TEXT_DARK, 12)
	skins_btn.pressed.connect(func():
		hide()
		skins_requested.emit()
	)
	shortcuts.add_child(skins_btn)

	var env_btn := Button.new()
	env_btn.text = "10 ENVIRONMENTS"
	env_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	env_btn.custom_minimum_size = Vector2(0, 34)
	env_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_toy_button(env_btn, UITheme.FUN_CYAN, UITheme.FUN_CYAN_DARK, UITheme.FUN_TEXT_DARK, 12)
	env_btn.pressed.connect(func():
		hide()
		environments_requested.emit()
	)
	shortcuts.add_child(env_btn)

	# Live Preview Stage
	var feat := PanelContainer.new()
	feat.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color("#EEF5FF"), UITheme.FUN_BLUE, 20, 2, 5, 10, 10))
	v.add_child(feat)

	var feat_row := HBoxContainer.new()
	feat_row.add_theme_constant_override("separation", 12)
	feat.add_child(feat_row)

	_preview_stage = Panel.new()
	_preview_stage.custom_minimum_size = Vector2(128, 120)
	_preview_stage.clip_contents = true
	var sst := StyleBoxFlat.new()
	sst.bg_color = Color("#132054")
	sst.border_color = UITheme.FUN_BLUE_DARK
	sst.set_border_width_all(3)
	sst.set_corner_radius_all(18)
	_preview_stage.add_theme_stylebox_override("panel", sst)
	feat_row.add_child(_preview_stage)

	_preview_fx = _ShopPreviewFX.new()
	_preview_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preview_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_stage.add_child(_preview_fx)

	var rh := Control.new()
	rh.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rh.position = Vector2(0, 4)
	rh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_stage.add_child(rh)

	_preview_robot = RobotVisual.new()
	_preview_robot.scale = Vector2(1.18, 1.18)
	_preview_robot.set_skin(SaveManager.get_selected_skin())
	_preview_robot.set_state(RobotVisual.AnimState.IDLE)
	rh.add_child(_preview_robot)

	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	info_vb.add_theme_constant_override("separation", 3)
	feat_row.add_child(info_vb)

	var top_info := HBoxContainer.new()
	top_info.add_theme_constant_override("separation", 6)
	info_vb.add_child(top_info)

	_preview_tier = Label.new()
	UITheme.apply_extrabold_font(_preview_tier, 10, UITheme.FUN_BLUE_DARK)
	top_info.add_child(_preview_tier)

	_preview_status = Label.new()
	_preview_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UITheme.apply_extrabold_font(_preview_status, 10, UITheme.FUN_GREEN_DARK)
	top_info.add_child(_preview_status)

	_preview_name = Label.new()
	UITheme.apply_extrabold_font(_preview_name, 19, UITheme.FUN_NAVY)
	info_vb.add_child(_preview_name)

	_preview_desc = Label.new()
	_preview_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.apply_fun_font(_preview_desc, 12, UITheme.FUN_TEXT_SOFT, false)
	info_vb.add_child(_preview_desc)

	_preview_btn = Button.new()
	_preview_btn.custom_minimum_size = Vector2(0, 40)
	_preview_btn.add_theme_font_size_override("font_size", 15)
	_preview_btn.pressed.connect(_on_preview_action_pressed)
	info_vb.add_child(_preview_btn)

	# Category Navigation Tabs (7 Categories)
	var cat_scroll := ScrollContainer.new()
	cat_scroll.custom_minimum_size = Vector2(0, 42)
	cat_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(cat_scroll)

	var cat_row := HBoxContainer.new()
	cat_row.add_theme_constant_override("separation", 6)
	cat_scroll.add_child(cat_row)

	for cat in CosmeticCatalog.get_categories():
		var cid := str(cat["id"])
		var b := Button.new()
		b.text = str(cat["short"])
		b.custom_minimum_size = Vector2(76, 36)
		b.add_theme_font_size_override("font_size", 12)
		b.pressed.connect(func(tc: String = cid):
			_active_cat = tc
			_sub_filter = "ALL"
			_select_first_in_category()
			_rebuild_view()
		)
		cat_row.add_child(b)
		_cat_btns[cid] = b

	# Optional Sub-slot Tabs (Accessories / Profile)
	_sub_scroll = ScrollContainer.new()
	_sub_scroll.custom_minimum_size = Vector2(0, 34)
	_sub_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_sub_scroll)

	_sub_row = HBoxContainer.new()
	_sub_row.add_theme_constant_override("separation", 6)
	_sub_scroll.add_child(_sub_row)

	# Feedback message line
	_msg_lbl = Label.new()
	_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_msg_lbl, 13, UITheme.FUN_RED_DARK, true)
	v.add_child(_msg_lbl)

	# Scrollable Item Grid (2 Columns, Mobile-Friendly)
	_grid_scroll = ScrollContainer.new()
	_grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_grid_scroll)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid_scroll.add_child(_grid)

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

	# Purchase Confirmation Overlay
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
	t.text = "CONFIRM PURCHASE"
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

	var cancel_btn := Button.new()
	cancel_btn.text = "CANCEL"
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.custom_minimum_size = Vector2(0, 46)
	UITheme.style_toy_button(cancel_btn, Color("#E2E8F0"), Color("#94A3B8"), UITheme.FUN_NAVY, 14)
	cancel_btn.pressed.connect(func():
		_pending_buy_item = {}
		_confirm_overlay.visible = false
	)
	brow.add_child(cancel_btn)

	var buy_btn := Button.new()
	buy_btn.text = "BUY NOW"
	buy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buy_btn.custom_minimum_size = Vector2(0, 46)
	UITheme.style_toy_button(buy_btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 14)
	buy_btn.pressed.connect(_confirm_purchase)
	brow.add_child(buy_btn)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause"):
		if _confirm_overlay.visible:
			_confirm_overlay.visible = false
		else:
			hide()
			closed.emit()
		get_viewport().set_input_as_handled()

func open_menu(start_category: String = "accessory") -> void:
	_active_cat = start_category
	_sub_filter = "ALL"
	_msg_lbl.text = ""
	_confirm_overlay.visible = false
	_select_first_in_category()
	_rebuild_view()
	show()

func _select_first_in_category() -> void:
	var list := CosmeticCatalog.get_items_by_category(_active_cat, _sub_filter)
	if not list.is_empty():
		_preview_id = str(list[0]["id"])

func _rebuild_view() -> void:
	_coin_lbl.text = str(SaveManager.get_total_coins())
	_preview_robot.set_skin(SaveManager.get_selected_skin())

	# Update main category pills
	for cat in CosmeticCatalog.get_categories():
		var cid := str(cat["id"])
		var b: Button = _cat_btns[cid]
		var active := (cid == _active_cat)
		var col: Color = cat["accent"]
		UITheme.style_toy_button(
			b,
			col if active else Color("#EEF2FF"),
			col.darkened(0.28) if active else Color("#CBD5E1"),
			UITheme.FUN_TEXT_DARK,
			14
		)

	# Build optional sub-slot filter pills
	for c in _sub_row.get_children():
		c.queue_free()
	var sub_options: Array = []
	if _active_cat == "accessory":
		sub_options = [["ALL", "ALL"], ["hat", "HATS"], ["glasses", "GLASSES"], ["antenna", "ANTENNA"], ["face", "FACE"], ["shoulder", "SHOULDER"], ["ornament", "ORNAMENT"]]
	elif _active_cat == "profile":
		sub_options = [["ALL", "ALL"], ["profile_frame", "FRAMES"], ["profile_nameplate", "PLATES"], ["profile_badge", "BADGES"], ["profile_bg", "BACKGROUNDS"]]
	_sub_scroll.visible = not sub_options.is_empty()
	for opt in sub_options:
		var oid := str(opt[0])
		var sb := Button.new()
		sb.text = str(opt[1])
		sb.custom_minimum_size = Vector2(72 if oid != "ALL" else 52, 28)
		sb.add_theme_font_size_override("font_size", 10)
		var act := (oid == _sub_filter)
		UITheme.style_toy_button(sb, UITheme.FUN_BLUE if act else Color("#F1F5F9"), UITheme.FUN_BLUE_DARK if act else Color("#CBD5E1"), UITheme.FUN_TEXT_DARK, 10)
		sb.pressed.connect(func(to: String = oid):
			_sub_filter = to
			_select_first_in_category()
			_rebuild_view()
		)
		_sub_row.add_child(sb)

	_refresh_preview()

	# Rebuild item grid
	for c in _grid.get_children():
		c.queue_free()
	var items := CosmeticCatalog.get_items_by_category(_active_cat, _sub_filter)
	for item in items:
		_grid.add_child(_make_item_card(item))

func _make_item_card(item: Dictionary) -> PanelContainer:
	var iid := str(item["id"])
	var slot := str(item["slot"])
	var price := int(item["price"])
	var tier := str(item["tier"])
	var owned := SaveManager.has_cosmetic(iid)
	var equipped := (SaveManager.get_equipped_cosmetic(slot) == iid)
	var selected := (_preview_id == iid)
	var tcol := CosmeticCatalog.get_tier_color(tier)

	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bg_c := Color("#E2FCEB") if equipped else (Color("#E0F2FE") if selected else UITheme.FUN_CREAM)
	var bd_c := UITheme.FUN_GREEN_DARK if equipped else (UITheme.FUN_BLUE if selected else tcol)
	pc.add_theme_stylebox_override("panel", UITheme.make_toy_card(bg_c, bd_c, 16, 3 if selected else 2, 5, 10, 8))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	pc.add_child(vb)

	# Mini color swatch + tier tag
	var top := HBoxContainer.new()
	vb.add_child(top)
	var sw := ColorRect.new()
	sw.custom_minimum_size = Vector2(20, 20)
	sw.color = item["primary"]
	top.add_child(sw)
	var sw2 := ColorRect.new()
	sw2.custom_minimum_size = Vector2(10, 20)
	sw2.color = item["secondary"]
	top.add_child(sw2)
	var tl := Label.new()
	tl.text = tier
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UITheme.apply_extrabold_font(tl, 9, tcol)
	top.add_child(tl)

	var nm := Label.new()
	nm.text = str(item["name"])
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.apply_extrabold_font(nm, 13, UITheme.FUN_NAVY)
	vb.add_child(nm)

	var status_txt := "EQUIPPED" if equipped else ("OWNED" if owned else ("LOCKED • %dc" % price))
	var st_col := UITheme.FUN_GREEN_DARK if equipped else (UITheme.FUN_BLUE_DARK if owned else UITheme.FUN_ORANGE_DARK)
	var sl := Label.new()
	sl.text = status_txt
	UITheme.apply_extrabold_font(sl, 11, st_col)
	vb.add_child(sl)

	var tap := Button.new()
	tap.text = "PREVIEW" if not selected else ("UNEQUIP" if (equipped and _active_cat == "accessory") else ("EQUIPPED" if equipped else ("EQUIP" if owned else "BUY %dc" % price)))
	tap.custom_minimum_size = Vector2(0, 32)
	tap.add_theme_font_size_override("font_size", 11)
	if equipped and not (_active_cat == "accessory" and selected):
		UITheme.style_toy_button(tap, Color("#D1FAE5"), UITheme.FUN_GREEN_DARK, UITheme.FUN_GREEN_DARK, 10)
	elif selected and not owned:
		UITheme.style_toy_button(tap, UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, UITheme.FUN_NAVY, 10)
	elif selected and owned:
		UITheme.style_toy_button(tap, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 10)
	else:
		UITheme.style_toy_button(tap, Color.WHITE, Color("#CBD5E1"), UITheme.FUN_NAVY, 10)
	tap.pressed.connect(func(target_id: String = iid, was_sel: bool = selected):
		_msg_lbl.text = ""
		if was_sel:
			_preview_id = target_id
			_on_preview_action_pressed()
		else:
			_preview_id = target_id
			_rebuild_view()
	)
	vb.add_child(tap)
	return pc

func _refresh_preview() -> void:
	var item := CosmeticCatalog.get_item(_preview_id)
	if item.is_empty():
		return
	var iid := str(item["id"])
	var slot := str(item["slot"])
	var tier := str(item["tier"])
	var price := int(item["price"])
	var owned := SaveManager.has_cosmetic(iid)
	var equipped := (SaveManager.get_equipped_cosmetic(slot) == iid)

	_preview_name.text = str(item["name"])
	_preview_tier.text = "%s • %s" % [tier, slot.replace("_", " ").to_upper()]
	_preview_tier.add_theme_color_override("font_color", CosmeticCatalog.get_tier_color(tier))
	_preview_desc.text = str(item["desc"])

	if equipped:
		_preview_status.text = "EQUIPPED"
		_preview_status.add_theme_color_override("font_color", UITheme.FUN_GREEN_DARK)
	elif owned:
		_preview_status.text = "OWNED"
		_preview_status.add_theme_color_override("font_color", UITheme.FUN_BLUE_DARK)
	else:
		_preview_status.text = "LOCKED"
		_preview_status.add_theme_color_override("font_color", UITheme.FUN_ORANGE_DARK)

	# Drive live visual preview!
	_preview_robot.clear_cosmetic_preview()
	_preview_robot.visible = _active_cat in ["accessory", "trail", "flip", "victory"]
	_preview_fx.configure(_active_cat, item)
	if _active_cat == "accessory":
		_preview_robot.set_cosmetic_preview({slot: iid})
		_preview_robot.set_state(RobotVisual.AnimState.IDLE)
	elif _active_cat == "victory":
		_preview_robot.set_state(RobotVisual.AnimState.VICTORY)

	if equipped:
		if _active_cat == "accessory":
			_preview_btn.text = "UNEQUIP"
			_preview_btn.disabled = false
			UITheme.style_toy_button(_preview_btn, Color("#E2E8F0"), Color("#94A3B8"), UITheme.FUN_NAVY, 12)
		else:
			_preview_btn.text = "EQUIPPED"
			_preview_btn.disabled = true
			UITheme.style_toy_button(_preview_btn, Color("#D1FAE5"), UITheme.FUN_GREEN_DARK, UITheme.FUN_GREEN_DARK, 12)
	elif owned:
		_preview_btn.text = "EQUIP"
		_preview_btn.disabled = false
		UITheme.style_toy_button(_preview_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 12)
	else:
		_preview_btn.text = "BUY • %d COINS" % price
		_preview_btn.disabled = false
		UITheme.style_toy_button(_preview_btn, UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, UITheme.FUN_NAVY, 12)

func _on_preview_action_pressed() -> void:
	var item := CosmeticCatalog.get_item(_preview_id)
	if item.is_empty():
		return
	var iid := str(item["id"])
	var slot := str(item["slot"])
	var price := int(item["price"])
	var owned := SaveManager.has_cosmetic(iid)
	var equipped := (SaveManager.get_equipped_cosmetic(slot) == iid)

	if equipped and _active_cat == "accessory":
		SaveManager.unequip_cosmetic(slot)
		_msg_lbl.text = "Unequipped %s." % str(item["name"])
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_BLUE_DARK)
		cosmetic_changed.emit()
		_rebuild_view()
		return
	if owned:
		SaveManager.equip_cosmetic(slot, iid)
		AudioManager.play_sfx("click", 0.04, 0.85)
		_msg_lbl.text = "Equipped %s!" % str(item["name"])
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_GREEN_DARK)
		cosmetic_changed.emit()
		_rebuild_view()
		return

	# Check coins before opening confirmation dialog
	var bal := SaveManager.get_total_coins()
	if bal < price:
		AudioManager.play_sfx("crash", 0.06, 0.25)
		_msg_lbl.text = "Not enough coins! Need %d more." % (price - bal)
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_RED_DARK)
		return

	_pending_buy_item = item
	_confirm_text.text = "Buy \"%s\" for %d coins?\nBalance after: %d coins" % [str(item["name"]), price, bal - price]
	_confirm_overlay.visible = true

func _confirm_purchase() -> void:
	_confirm_overlay.visible = false
	if _pending_buy_item.is_empty():
		return
	var item := _pending_buy_item
	_pending_buy_item = {}
	var iid := str(item["id"])
	var slot := str(item["slot"])
	var price := int(item["price"])
	if SaveManager.purchase_cosmetic(iid, price, slot):
		AudioManager.play_sfx("unlock", 0.02, 0.82)
		_msg_lbl.text = "Purchased & equipped %s!" % str(item["name"])
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_GREEN_DARK)
		if AchievementManager != null:
			AchievementManager.evaluate_all()
		cosmetic_changed.emit()
	else:
		_msg_lbl.text = "Purchase blocked (already owned or low coins)."
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_RED_DARK)
	_rebuild_view()

class _ShopPreviewFX extends Control:
	var _cat: String = "accessory"
	var _item: Dictionary = {}
	var _t: float = 0.0
	func configure(cat: String, item: Dictionary) -> void:
		_cat = cat
		_item = item
		queue_redraw()
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		if _item.is_empty():
			return
		var c := size * 0.5
		var p: Color = _item.get("primary", Color("#00E5FF"))
		var s: Color = _item.get("secondary", Color.WHITE)
		match _cat:
			"trail":
				var pts := 12
				var st := str(_item.get("style", "default"))
				for i in range(pts):
					var u := float(i) / float(pts - 1)
					var x := lerpf(14.0, size.x * 0.52, u)
					var y := c.y + sin(u * 6.0 - _t * 4.5) * 14.0
					var col := Color.from_hsv(fposmod(_t * 0.7 + u, 1.0), 0.9, 1.0) if st == "rainbow" else p
					if st == "pixel":
						draw_rect(Rect2(x - 5, y - 5, 10, 10), Color(col.r, col.g, col.b, u))
					else:
						draw_circle(Vector2(x, y), lerpf(2.0, 9.0, u), Color(col.r, col.g, col.b, 0.85 * u))
			"flip":
				var u := fposmod(_t * 0.9, 1.0)
				draw_arc(c, lerpf(14.0, 52.0, u), 0.0, TAU, 24, Color(p.r, p.g, p.b, 1.0 - u), 3.2, true)
				draw_arc(c, lerpf(8.0, 36.0, u), 0.0, TAU, 18, Color(s.r, s.g, s.b, (1.0 - u) * 0.9), 2.2, true)
			"portal":
				for i in range(4):
					var a := _t * (1.8 if i % 2 == 0 else -2.2) + float(i) * (PI * 0.5)
					draw_arc(c, 42.0, a, a + 1.1, 20, p, 4.0, true)
				for i in range(3):
					var a := -_t * 2.5 + float(i) * (TAU / 3.0)
					draw_arc(c, 28.0, a, a + 1.3, 18, s, 3.0, true)
				draw_circle(c, 12.0, Color(1, 1, 1, 0.9))
			"victory":
				for k in range(10):
					var u := fposmod(_t * 0.8 + float(k) * 0.1, 1.0)
					var a := float(k) * (TAU / 10.0)
					var pos := c + Vector2(cos(a), sin(a)) * (18.0 + u * 36.0)
					draw_circle(pos, 3.8 * (1.0 - u * 0.5), p if k % 2 == 0 else s)
			"profile":
				draw_rect(Rect2(12, 12, size.x - 24, size.y - 24), p)
				draw_rect(Rect2(18, 18, size.x - 36, size.y - 36), s, false, 4.0)
				draw_circle(c, 18.0, Color(1, 1, 1, 0.35))
			"menu_theme":
				var top_c: Color = _item.get("top", p)
				var bot_c: Color = _item.get("bot", s)
				draw_rect(Rect2(0, 0, size.x, size.y * 0.5), top_c)
				draw_rect(Rect2(0, size.y * 0.5, size.x, size.y * 0.5), bot_c)
				draw_circle(c + Vector2(-22, -16), 14.0, Color(1, 1, 1, 0.25))
				draw_circle(c + Vector2(24, 10), 10.0, Color(1, 1, 1, 0.20))
