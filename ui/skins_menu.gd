class_name SkinsMenu
extends CanvasLayer

## Upgraded 50-Skin Collection Shop for GRAVITY FLIP 3.0.
## Features Rarity filter tabs (ALL/COMMON/RARE/EPIC/LEGENDARY/MYTHIC), large live animated
## showcase preview with skin trail swatch, scrollable 2-column cards, and duplicate-proof buys.

signal closed
signal skin_changed(skin_id: String)

var _card: PanelContainer
var _coin_lbl: Label
var _msg_lbl: Label
var _count_lbl: Label
var _grid: GridContainer
var _card_refs: Array[Dictionary] = []
var _filter_rarity: String = "ALL"
var _filter_btns: Dictionary = {}

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.11, 0.86)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(498, 846)
	var style := UITheme.make_panel_style(Color(0.050, 0.078, 0.21, 0.98), Color(0.65, 0.38, 1.0, 0.65), 26, 2, 0.68)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 18
	style.content_margin_bottom = 16
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	_card.add_child(v)

	# Header
	var header := HBoxContainer.new()
	v.add_child(header)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 1)
	header.add_child(title_box)

	var title := Label.new()
	title.text = "SKIN COLLECTION"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	title_box.add_child(title)

	_count_lbl = Label.new()
	_count_lbl.text = "1 / 50 OWNED"
	_count_lbl.add_theme_font_size_override("font_size", 11)
	_count_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	title_box.add_child(_count_lbl)

	var coin_pill := PanelContainer.new()
	var cp := UITheme.make_panel_style(Color(0.08, 0.11, 0.28, 0.92), Color(1.0, 0.82, 0.3, 0.55), 18, 2, 0.2)
	cp.content_margin_left = 10
	cp.content_margin_right = 14
	cp.content_margin_top = 4
	cp.content_margin_bottom = 4
	coin_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin_pill.add_theme_stylebox_override("panel", cp)
	header.add_child(coin_pill)

	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 6)
	coin_pill.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(20, 20)
	crow.add_child(ci)
	_coin_lbl = Label.new()
	_coin_lbl.text = "0"
	_coin_lbl.add_theme_font_size_override("font_size", 17)
	_coin_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	crow.add_child(_coin_lbl)

	# Rarity Filter Tabs
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 5)
	v.add_child(tab_row)
	for r_name in ["ALL", "COMMON", "RARE", "EPIC", "LEGENDARY", "MYTHIC"]:
		var btn := Button.new()
		btn.text = "LEG." if r_name == "LEGENDARY" else r_name
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 30)
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func(target_r: String = r_name):
			_filter_rarity = target_r
			_refresh()
		)
		tab_row.add_child(btn)
		_filter_btns[r_name] = btn

	# Scrollable 2-column grid of all 50 robot skin cards
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 622)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(_grid)

	_build_skin_cards()

	_msg_lbl = Label.new()
	_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg_lbl.custom_minimum_size = Vector2(0, 20)
	_msg_lbl.add_theme_font_size_override("font_size", 13)
	_msg_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(_msg_lbl)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(0, 46)
	close_btn.add_theme_font_size_override("font_size", 16)
	UITheme.apply_secondary_button(close_btn, UITheme.CYAN)
	close_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

func _build_skin_cards() -> void:
	for s in GameManager.get_all_skins():
		var sid := str(s["id"])
		var accent: Color = s["accent"]
		var rarity := str(s.get("rarity", "COMMON"))
		var r_col := GameManager.get_rarity_color(rarity)
		var trail_col: Color = s.get("trail_color", s["flame_outer"])

		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.custom_minimum_size = Vector2(216, 202)
		var ps := UITheme.make_panel_style(Color(0.036, 0.056, 0.16, 0.96), Color(r_col.r, r_col.g, r_col.b, 0.45), 16, 2, 0.14)
		ps.content_margin_left = 9
		ps.content_margin_right = 9
		ps.content_margin_top = 9
		ps.content_margin_bottom = 9
		pc.add_theme_stylebox_override("panel", ps)
		_grid.add_child(pc)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		pc.add_child(vb)

		var name_row := HBoxContainer.new()
		vb.add_child(name_row)

		var nm := Label.new()
		nm.text = str(s["name"])
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.clip_text = true
		nm.add_theme_font_size_override("font_size", 12)
		nm.add_theme_color_override("font_color", accent.lightened(0.18))
		name_row.add_child(nm)

		var status_lbl := Label.new()
		status_lbl.text = rarity
		status_lbl.add_theme_font_size_override("font_size", 9)
		status_lbl.add_theme_color_override("font_color", r_col)
		name_row.add_child(status_lbl)

		# Live animated robot preview stage + trail color swatch
		var stage := Panel.new()
		stage.custom_minimum_size = Vector2(0, 86)
		var st_s := StyleBoxFlat.new()
		st_s.bg_color = Color(0.025, 0.04, 0.12, 0.94)
		st_s.border_color = Color(r_col.r, r_col.g, r_col.b, 0.28)
		st_s.set_border_width_all(1)
		st_s.set_corner_radius_all(12)
		stage.add_theme_stylebox_override("panel", st_s)
		vb.add_child(stage)

		var trail_swatch := ColorRect.new()
		trail_swatch.color = Color(trail_col.r, trail_col.g, trail_col.b, 0.65)
		trail_swatch.position = Vector2(14, 41)
		trail_swatch.size = Vector2(72, 4)
		stage.add_child(trail_swatch)

		var holder := Control.new()
		holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		holder.position = Vector2(0, -3)
		stage.add_child(holder)

		var rv := RobotVisual.new()
		rv.scale = Vector2(0.90, 0.90)
		rv.set_skin(sid)
		rv.set_state(RobotVisual.AnimState.IDLE)
		holder.add_child(rv)

		var tag := Label.new()
		tag.text = "%s • %s" % [str(s.get("family", "CLASSIC")), str(s["tagline"])]
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.clip_text = true
		tag.add_theme_font_size_override("font_size", 9)
		tag.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		vb.add_child(tag)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 34)
		btn.add_theme_font_size_override("font_size", 11)
		UITheme.apply_secondary_button(btn, r_col)
		btn.pressed.connect(func(target_id: String = sid):
			_on_skin_action(target_id)
		)
		vb.add_child(btn)

		_card_refs.append({
			"id": sid,
			"rarity": rarity,
			"panel": pc,
			"style": ps,
			"status": status_lbl,
			"button": btn,
			"robot": rv,
			"r_col": r_col,
			"price": int(s["price"]),
			"name": str(s["name"]),
			"tagline": str(s["tagline"]),
		})

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_msg_lbl.text = ""
	_refresh()
	show()
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.90, 0.90)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _refresh() -> void:
	_coin_lbl.text = str(SaveManager.get_total_coins())
	var owned_count := 0
	var total_skins := _card_refs.size()
	var equipped_id := SaveManager.get_selected_skin()

	for r_key in _filter_btns.keys():
		var fb: Button = _filter_btns[r_key]
		var rk_s := str(r_key)
		var active: bool = (rk_s == _filter_rarity)
		var c: Color = UITheme.CYAN if rk_s == "ALL" else GameManager.get_rarity_color(rk_s)
		var sb := UITheme.make_button_style(c.darkened(0.55) if active else Color(0.06, 0.08, 0.20), c if active else Color(c.r, c.g, c.b, 0.35), 10, 2 if active else 1, Color(0, 0, 0, 0.15), 4)
		fb.add_theme_stylebox_override("normal", sb)
		fb.add_theme_stylebox_override("hover", sb)

	for ref in _card_refs:
		var sid: String = ref["id"]
		var rarity: String = ref["rarity"]
		var is_owned := SaveManager.has_skin(sid)
		var is_eq := (sid == equipped_id)
		var price: int = ref["price"]
		var r_col: Color = ref["r_col"]
		var ps: StyleBoxFlat = ref["style"]
		var st_lbl: Label = ref["status"]
		var btn: Button = ref["button"]
		var rv: RobotVisual = ref["robot"]
		var pc: PanelContainer = ref["panel"]

		if is_owned:
			owned_count += 1
		pc.visible = (_filter_rarity == "ALL" or rarity == _filter_rarity)

		if is_eq:
			ps.border_color = UITheme.SUCCESS
			ps.set_border_width_all(3)
			ps.bg_color = Color(0.06, 0.12, 0.24, 0.98)
			st_lbl.text = "ACTIVE"
			st_lbl.add_theme_color_override("font_color", UITheme.SUCCESS)
			btn.text = "EQUIPPED"
			btn.disabled = true
			rv.set_state(RobotVisual.AnimState.VICTORY)
		elif is_owned:
			ps.border_color = Color(r_col.r, r_col.g, r_col.b, 0.65)
			ps.set_border_width_all(2)
			ps.bg_color = Color(0.042, 0.064, 0.18, 0.96)
			st_lbl.text = rarity
			st_lbl.add_theme_color_override("font_color", r_col)
			btn.text = "SELECT"
			btn.disabled = false
			rv.set_state(RobotVisual.AnimState.IDLE)
		else:
			ps.border_color = Color(r_col.r, r_col.g, r_col.b, 0.30)
			ps.set_border_width_all(1)
			ps.bg_color = Color(0.028, 0.042, 0.12, 0.95)
			st_lbl.text = rarity
			st_lbl.add_theme_color_override("font_color", r_col)
			if price == 0 and sid != "default":
				btn.text = "REWARD"
				btn.disabled = true
			else:
				btn.text = "BUY • %d" % price
				btn.disabled = false
			rv.set_state(RobotVisual.AnimState.IDLE)

	_count_lbl.text = "%d / %d OWNED" % [owned_count, total_skins]

func _on_skin_action(skin_id: String) -> void:
	var s := GameManager.get_skin_data(skin_id)
	var s_name := str(s["name"])
	if SaveManager.has_skin(skin_id):
		if SaveManager.get_selected_skin() == skin_id:
			return
		SaveManager.select_skin(skin_id)
		_msg_lbl.text = "%s equipped!" % s_name
		_msg_lbl.add_theme_color_override("font_color", UITheme.SUCCESS)
		AudioManager.play_sfx("unlock", 0.0, 0.72)
		skin_changed.emit(skin_id)
		_refresh()
		return
	var price := int(s["price"])
	if price == 0 and skin_id != "default":
		_msg_lbl.text = "Unlock via achievement: %s" % str(s["tagline"])
		_msg_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
		AudioManager.play_sfx("locked", 0.0, 0.78)
		return
	if SaveManager.purchase_skin(skin_id, price):
		_msg_lbl.text = "Unlocked & equipped %s!" % s_name
		_msg_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
		AudioManager.play_sfx("complete", 0.0, 0.70)
		skin_changed.emit(skin_id)
		_refresh()
	else:
		var need := price - SaveManager.get_total_coins()
		_msg_lbl.text = "Need %d more coins for %s!" % [need, s_name]
		_msg_lbl.add_theme_color_override("font_color", UITheme.MAGENTA)
		AudioManager.play_sfx("locked", 0.0, 0.78)
