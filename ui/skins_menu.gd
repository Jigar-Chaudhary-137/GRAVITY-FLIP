class_name SkinsMenu
extends CanvasLayer

## GRAVITY FLIP 4.0 — Premium 50-Skin Collection Shop.
## Unified Dashboard palette with a large featured animated preview stage, Legendary/Mythic
## halo animation, live trail swatch, Rarity filter tabs, AND Sorting (Default/Price/Rarity/Owned).

signal closed
signal skin_changed(skin_id: String)

const RARITY_ORDER := {"COMMON": 0, "RARE": 1, "EPIC": 2, "LEGENDARY": 3, "MYTHIC": 4}
const SORT_MODES := ["DEFAULT", "PRICE", "RARITY", "OWNED"]

var _card: PanelContainer
var _coin_lbl: Label
var _msg_lbl: Label
var _count_lbl: Label
var _grid: GridContainer
var _card_refs: Array[Dictionary] = []
var _filter_rarity: String = "ALL"
var _sort_mode: String = "DEFAULT"
var _sort_btn: Button
var _filter_btns: Dictionary = {}
var _selected_preview_id: String = "default"
var _feat_robot: RobotVisual
var _feat_name: Label
var _feat_meta: Label
var _feat_desc: Label
var _feat_trail: ColorRect
var _feat_action_btn: Button
var _feat_halo: _RarityHalo

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_selected_preview_id = SaveManager.get_selected_skin()
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.09, 0.90)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", int(maxf(14.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(14.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_BG, UITheme.DASH_BORDER, 22, 1, 14, 14))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	_card.add_child(v)

	# Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	v.add_child(header)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 1)
	header.add_child(title_box)

	var title := Label.new()
	title.text = "SKIN COLLECTION"
	title.add_theme_font_size_override("font_size", 21 + UITheme.get_ui_scale_delta())
	title.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	title_box.add_child(title)

	_count_lbl = Label.new()
	_count_lbl.text = "1 / 50 OWNED"
	_count_lbl.add_theme_font_size_override("font_size", 11)
	_count_lbl.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	title_box.add_child(_count_lbl)

	var coin_pill := PanelContainer.new()
	coin_pill.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_CARD, Color(0.90, 0.72, 0.29, 0.45), 14, 1, 10, 6))
	coin_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(coin_pill)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 5)
	coin_pill.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(18, 18)
	crow.add_child(ci)
	_coin_lbl = Label.new()
	_coin_lbl.text = "0"
	_coin_lbl.add_theme_font_size_override("font_size", 14)
	_coin_lbl.add_theme_color_override("font_color", UITheme.DASH_GOLD)
	crow.add_child(_coin_lbl)

	# Large Featured Live Preview Pane
	var feat_card := PanelContainer.new()
	feat_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_SEC, UITheme.DASH_BORDER, 16, 1, 12, 10))
	v.add_child(feat_card)

	var feat_row := HBoxContainer.new()
	feat_row.add_theme_constant_override("separation", 12)
	feat_card.add_child(feat_row)

	var stage := Panel.new()
	stage.custom_minimum_size = Vector2(138, 118)
	stage.clip_contents = true
	var sst := StyleBoxFlat.new()
	sst.bg_color = UITheme.DASH_BG
	sst.border_color = UITheme.DASH_BORDER
	sst.set_border_width_all(1)
	sst.set_corner_radius_all(14)
	stage.add_theme_stylebox_override("panel", sst)
	feat_row.add_child(stage)

	_feat_halo = _RarityHalo.new()
	_feat_halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_feat_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_feat_halo)

	_feat_trail = ColorRect.new()
	_feat_trail.position = Vector2(18, 106)
	_feat_trail.size = Vector2(102, 4)
	stage.add_child(_feat_trail)

	var f_holder := Control.new()
	f_holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	f_holder.position = Vector2(2, -4)
	stage.add_child(f_holder)
	_feat_robot = RobotVisual.new()
	_feat_robot.scale = Vector2(1.26, 1.26)
	_feat_robot.set_skin(_selected_preview_id)
	f_holder.add_child(_feat_robot)

	var f_info := VBoxContainer.new()
	f_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f_info.alignment = BoxContainer.ALIGNMENT_CENTER
	f_info.add_theme_constant_override("separation", 4)
	feat_row.add_child(f_info)

	_feat_name = Label.new()
	_feat_name.add_theme_font_size_override("font_size", 18)
	_feat_name.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	f_info.add_child(_feat_name)

	_feat_meta = Label.new()
	_feat_meta.add_theme_font_size_override("font_size", 11)
	_feat_meta.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	f_info.add_child(_feat_meta)

	_feat_desc = Label.new()
	_feat_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feat_desc.add_theme_font_size_override("font_size", 11)
	_feat_desc.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	f_info.add_child(_feat_desc)

	_feat_action_btn = Button.new()
	_feat_action_btn.custom_minimum_size = Vector2(0, 36)
	_feat_action_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_dash_primary_button(_feat_action_btn)
	_feat_action_btn.pressed.connect(func(): _on_skin_action(_selected_preview_id))
	f_info.add_child(_feat_action_btn)

	# Rarity Filter Tabs + Sort Button
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 4)
	v.add_child(filter_row)
	for r_name in ["ALL", "COMMON", "RARE", "EPIC", "LEGENDARY", "MYTHIC"]:
		var btn := Button.new()
		btn.text = "LEG." if r_name == "LEGENDARY" else r_name
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 30)
		btn.add_theme_font_size_override("font_size", 9)
		btn.pressed.connect(func(target_r: String = r_name):
			_filter_rarity = target_r
			_refresh()
		)
		filter_row.add_child(btn)
		_filter_btns[r_name] = btn

	var sort_row := HBoxContainer.new()
	sort_row.add_theme_constant_override("separation", 8)
	v.add_child(sort_row)
	var sort_lbl := Label.new()
	sort_lbl.text = "Tap any card to preview  •  Sort:"
	sort_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sort_lbl.add_theme_font_size_override("font_size", 10)
	sort_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	sort_row.add_child(sort_lbl)

	_sort_btn = Button.new()
	_sort_btn.text = "DEFAULT"
	_sort_btn.custom_minimum_size = Vector2(106, 28)
	_sort_btn.add_theme_font_size_override("font_size", 10)
	UITheme.style_dash_button(_sort_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 8, UITheme.DASH_CYAN)
	_sort_btn.pressed.connect(func():
		var idx := SORT_MODES.find(_sort_mode)
		_sort_mode = SORT_MODES[(idx + 1) % SORT_MODES.size()]
		_sort_btn.text = _sort_mode
		_apply_sort()
		_refresh()
	)
	sort_row.add_child(_sort_btn)

	# Scrollable 2-column grid of all 50 skins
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

	_build_skin_cards()

	_msg_lbl = Label.new()
	_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg_lbl.custom_minimum_size = Vector2(0, 18)
	_msg_lbl.add_theme_font_size_override("font_size", 12)
	_msg_lbl.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	v.add_child(_msg_lbl)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(0, 44)
	close_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_dash_button(close_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 12, UITheme.DASH_TEXT)
	close_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

func _build_skin_cards() -> void:
	var order_idx := 0
	for s in GameManager.get_all_skins():
		var sid := str(s["id"])
		var rarity := str(s.get("rarity", "COMMON"))
		var r_col := GameManager.get_rarity_color(rarity)
		var trail_col: Color = s.get("trail_color", s["flame_outer"])

		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.custom_minimum_size = Vector2(0, 168)
		var ps := UITheme.make_dash_card(UITheme.DASH_CARD, UITheme.DASH_BORDER, 14, 1, 8, 8)
		pc.add_theme_stylebox_override("panel", ps)
		_grid.add_child(pc)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		pc.add_child(vb)

		var top_row := HBoxContainer.new()
		vb.add_child(top_row)
		var nm := Label.new()
		nm.text = str(s["name"])
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.clip_text = true
		nm.add_theme_font_size_override("font_size", 11)
		nm.add_theme_color_override("font_color", UITheme.DASH_TEXT)
		top_row.add_child(nm)

		var status_lbl := Label.new()
		status_lbl.text = "LEG." if rarity == "LEGENDARY" else rarity
		status_lbl.add_theme_font_size_override("font_size", 8)
		status_lbl.add_theme_color_override("font_color", r_col)
		top_row.add_child(status_lbl)

		var stage_btn := Button.new()
		stage_btn.custom_minimum_size = Vector2(0, 78)
		stage_btn.flat = false
		stage_btn.clip_contents = true
		var sst := UITheme.make_dash_card(UITheme.DASH_BG, Color(r_col.r, r_col.g, r_col.b, 0.25), 10, 1, 0, 0)
		stage_btn.add_theme_stylebox_override("normal", sst)
		stage_btn.add_theme_stylebox_override("hover", sst)
		stage_btn.add_theme_stylebox_override("pressed", sst)
		stage_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		stage_btn.pressed.connect(func(target_id: String = sid):
			_selected_preview_id = target_id
			_refresh_featured()
			_refresh()
		)
		vb.add_child(stage_btn)

		var sw := ColorRect.new()
		sw.color = Color(trail_col.r, trail_col.g, trail_col.b, 0.65)
		sw.position = Vector2(10, 38)
		sw.size = Vector2(56, 3)
		sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_btn.add_child(sw)

		var holder := Control.new()
		holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		holder.position = Vector2(0, -2)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_btn.add_child(holder)

		var rv := RobotVisual.new()
		rv.scale = Vector2(0.82, 0.82)
		rv.set_skin(sid)
		rv.set_state(RobotVisual.AnimState.IDLE)
		holder.add_child(rv)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 32)
		btn.add_theme_font_size_override("font_size", 10)
		UITheme.style_dash_button(btn, UITheme.DASH_SEC, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 9, UITheme.DASH_TEXT)
		btn.pressed.connect(func(target_id: String = sid):
			_selected_preview_id = target_id
			_on_skin_action(target_id)
		)
		vb.add_child(btn)

		_card_refs.append({
			"id": sid,
			"order": order_idx,
			"rarity": rarity,
			"r_rank": int(RARITY_ORDER.get(rarity, 0)),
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
		order_idx += 1

func _apply_sort() -> void:
	var sorted := _card_refs.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		match _sort_mode:
			"PRICE":
				if int(a["price"]) != int(b["price"]):
					return int(a["price"]) < int(b["price"])
			"RARITY":
				if int(a["r_rank"]) != int(b["r_rank"]):
					return int(a["r_rank"]) > int(b["r_rank"])
			"OWNED":
				var oa := SaveManager.has_skin(str(a["id"]))
				var ob := SaveManager.has_skin(str(b["id"]))
				if oa != ob:
					return oa
		return int(a["order"]) < int(b["order"])
	)
	for i in range(sorted.size()):
		var pc: PanelContainer = sorted[i]["panel"]
		_grid.move_child(pc, i)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_msg_lbl.text = ""
	_selected_preview_id = SaveManager.get_selected_skin()
	_refresh_featured()
	_refresh()
	show()
	if not bool(SaveManager.data.get("reduced_motion", false)):
		_card.modulate.a = 0.0
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _refresh_featured() -> void:
	var s := GameManager.get_skin_data(_selected_preview_id)
	var rarity := str(s.get("rarity", "COMMON"))
	var r_col := GameManager.get_rarity_color(rarity)
	var is_owned := SaveManager.has_skin(_selected_preview_id)
	var is_eq := (_selected_preview_id == SaveManager.get_selected_skin())
	var price := int(s["price"])
	var t_col: Color = s.get("trail_color", s["flame_outer"])

	_feat_robot.set_skin(_selected_preview_id)
	_feat_robot.set_state(RobotVisual.AnimState.VICTORY if rarity in ["LEGENDARY", "MYTHIC"] else RobotVisual.AnimState.IDLE)
	_feat_trail.color = Color(t_col.r, t_col.g, t_col.b, 0.85)
	_feat_halo.set_rarity(rarity, r_col)
	_feat_name.text = str(s["name"])
	var fam := str(s.get("family", "CLASSIC"))
	_feat_meta.text = rarity if fam == rarity else "%s  •  %s" % [rarity, fam]
	_feat_meta.add_theme_color_override("font_color", r_col)
	_feat_desc.text = str(s["tagline"])

	if is_eq:
		_feat_action_btn.text = "EQUIPPED"
		_feat_action_btn.disabled = true
	elif is_owned:
		_feat_action_btn.text = "EQUIP SKIN"
		_feat_action_btn.disabled = false
	elif price == 0 and _selected_preview_id != "default":
		_feat_action_btn.text = "UNLOCK VIA ACHIEVEMENT"
		_feat_action_btn.disabled = true
	else:
		_feat_action_btn.text = "BUY  •  %d COINS" % price
		_feat_action_btn.disabled = false

func _refresh() -> void:
	_coin_lbl.text = str(SaveManager.get_total_coins())
	var owned_count := 0
	var equipped_id := SaveManager.get_selected_skin()

	for r_key in _filter_btns.keys():
		var fb: Button = _filter_btns[r_key]
		var rk_s := str(r_key)
		var active: bool = (rk_s == _filter_rarity)
		var c: Color = UITheme.DASH_CYAN if rk_s == "ALL" else GameManager.get_rarity_color(rk_s)
		var sb := UITheme.make_dash_card(c.darkened(0.62) if active else UITheme.DASH_CARD, c if active else UITheme.DASH_BORDER, 8, 1, 2, 4)
		fb.add_theme_stylebox_override("normal", sb)
		fb.add_theme_stylebox_override("hover", sb)
		fb.add_theme_color_override("font_color", c.lightened(0.25) if active else UITheme.DASH_MUTED)

	for ref in _card_refs:
		var sid: String = ref["id"]
		var rarity: String = ref["rarity"]
		var is_owned := SaveManager.has_skin(sid)
		var is_eq := (sid == equipped_id)
		var is_sel := (sid == _selected_preview_id)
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
			ps.border_color = UITheme.DASH_GREEN
			ps.set_border_width_all(2)
			ps.bg_color = Color("#12263F")
			st_lbl.text = "ACTIVE"
			st_lbl.add_theme_color_override("font_color", UITheme.DASH_GREEN)
			btn.text = "EQUIPPED"
			btn.disabled = true
			rv.set_state(RobotVisual.AnimState.VICTORY)
		elif is_owned:
			ps.border_color = UITheme.DASH_CYAN if is_sel else Color(r_col.r, r_col.g, r_col.b, 0.55)
			ps.set_border_width_all(2 if is_sel else 1)
			ps.bg_color = UITheme.DASH_CARD
			st_lbl.text = "OWNED"
			st_lbl.add_theme_color_override("font_color", UITheme.DASH_CYAN)
			btn.text = "EQUIP"
			btn.disabled = false
			rv.set_state(RobotVisual.AnimState.IDLE)
		else:
			ps.border_color = UITheme.DASH_CYAN if is_sel else UITheme.DASH_BORDER
			ps.set_border_width_all(2 if is_sel else 1)
			ps.bg_color = Color("#0D172B")
			st_lbl.text = "LEG." if rarity == "LEGENDARY" else rarity
			st_lbl.add_theme_color_override("font_color", r_col)
			if price == 0 and sid != "default":
				btn.text = "REWARD"
				btn.disabled = true
			else:
				btn.text = "BUY • %d" % price
				btn.disabled = false
			rv.set_state(RobotVisual.AnimState.IDLE)

	_count_lbl.text = "%d / %d OWNED" % [owned_count, _card_refs.size()]
	_refresh_featured()

func _on_skin_action(skin_id: String) -> void:
	var s := GameManager.get_skin_data(skin_id)
	var s_name := str(s["name"])
	if SaveManager.has_skin(skin_id):
		if SaveManager.get_selected_skin() == skin_id:
			return
		SaveManager.select_skin(skin_id)
		_msg_lbl.text = "%s equipped!" % s_name
		_msg_lbl.add_theme_color_override("font_color", UITheme.DASH_GREEN)
		AudioManager.play_sfx("unlock", 0.0, 0.72)
		skin_changed.emit(skin_id)
		_refresh()
		return
	var price := int(s["price"])
	if price == 0 and skin_id != "default":
		_msg_lbl.text = "Unlock via achievement: %s" % str(s["tagline"])
		_msg_lbl.add_theme_color_override("font_color", UITheme.DASH_GOLD)
		AudioManager.play_sfx("locked", 0.0, 0.78)
		return
	if SaveManager.purchase_skin(skin_id, price):
		_msg_lbl.text = "Unlocked & equipped %s!" % s_name
		_msg_lbl.add_theme_color_override("font_color", UITheme.DASH_GOLD)
		AudioManager.play_sfx("complete", 0.0, 0.70)
		skin_changed.emit(skin_id)
		_refresh()
	else:
		var need := price - SaveManager.get_total_coins()
		_msg_lbl.text = "Need %d more coins for %s!" % [need, s_name]
		_msg_lbl.add_theme_color_override("font_color", UITheme.DASH_RED)
		AudioManager.play_sfx("locked", 0.0, 0.78)

class _RarityHalo extends Control:
	var _rarity: String = "COMMON"
	var _col: Color = Color("#00BCEB")
	var _t: float = 0.0
	func set_rarity(r: String, c: Color) -> void:
		_rarity = r
		_col = c
		queue_redraw()
	func _process(delta: float) -> void:
		if _rarity in ["LEGENDARY", "MYTHIC"] and not bool(SaveManager.data.get("reduced_motion", false)):
			_t += delta
			queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		if _rarity in ["LEGENDARY", "MYTHIC"]:
			var pulse := 0.14 + sin(_t * 3.0) * 0.06
			draw_circle(c, 50.0, Color(_col.r, _col.g, _col.b, pulse))
			draw_arc(c, 48.0, _t * 1.1, _t * 1.1 + 1.8, 22, Color(_col.r, _col.g, _col.b, 0.72), 2.0, true)
			draw_arc(c, 48.0, _t * 1.1 + PI, _t * 1.1 + PI + 1.4, 18, Color(1, 1, 1, 0.35), 1.4, true)
		else:
			draw_circle(c, 44.0, Color(_col.r, _col.g, _col.b, 0.07))
			draw_arc(c, 42.0, 0.0, TAU, 36, Color(_col.r, _col.g, _col.b, 0.25), 1.0, true)
