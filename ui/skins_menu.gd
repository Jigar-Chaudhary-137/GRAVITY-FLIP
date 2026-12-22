class_name SkinsMenu
extends CanvasLayer

## GRAVITY FLIP — Playful 50-Robot Toy Collection Shop!
## Big friendly preview stage, bright rarity pills, sorting toggle, big BUY / EQUIP buttons,
## and all 50 skins + purchase guards preserved.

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
var _feat_action_btn: Button

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_selected_preview_id = SaveManager.get_selected_skin()
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	bg.set_palette(Color("#FF75B5"), Color("#9B6BFF"), Color("#4B8BFF"))
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", int(maxf(14.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(14.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 26, 3, 7, 14, 14))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	# Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	v.add_child(header)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_box)

	var title := Label.new()
	title.text = "ROBOT SKINS"
	UITheme.apply_fun_font(title, 26, UITheme.FUN_NAVY, true)
	title_box.add_child(title)

	_count_lbl = Label.new()
	UITheme.apply_fun_font(_count_lbl, 14, UITheme.FUN_PINK_DARK, false)
	title_box.add_child(_count_lbl)

	var coin_pill := PanelContainer.new()
	coin_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin_pill.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, 22, 2, 5, 10, 6))
	header.add_child(coin_pill)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 5)
	coin_pill.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(22, 22)
	crow.add_child(ci)
	_coin_lbl = Label.new()
	UITheme.apply_fun_font(_coin_lbl, 18, UITheme.FUN_NAVY, true)
	crow.add_child(_coin_lbl)

	# Big Featured Toy Showcase Box
	var feat := PanelContainer.new()
	feat.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color("#EAF4FF"), UITheme.FUN_BLUE, 22, 3, 5, 12, 10))
	v.add_child(feat)

	var feat_row := HBoxContainer.new()
	feat_row.add_theme_constant_override("separation", 12)
	feat.add_child(feat_row)

	var stage := Panel.new()
	stage.custom_minimum_size = Vector2(126, 118)
	stage.clip_contents = true
	var sst := StyleBoxFlat.new()
	sst.bg_color = Color("#1B2A6B")
	sst.border_color = UITheme.FUN_BLUE_DARK
	sst.set_border_width_all(3)
	sst.set_corner_radius_all(18)
	stage.add_theme_stylebox_override("panel", sst)
	feat_row.add_child(stage)

	var f_holder := Control.new()
	f_holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	f_holder.position = Vector2(0, -4)
	stage.add_child(f_holder)
	_feat_robot = RobotVisual.new()
	_feat_robot.scale = Vector2(1.30, 1.30)
	_feat_robot.set_skin(_selected_preview_id)
	f_holder.add_child(_feat_robot)

	var f_info := VBoxContainer.new()
	f_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f_info.alignment = BoxContainer.ALIGNMENT_CENTER
	f_info.add_theme_constant_override("separation", 4)
	feat_row.add_child(f_info)

	_feat_name = Label.new()
	UITheme.apply_fun_font(_feat_name, 22, UITheme.FUN_NAVY, true)
	f_info.add_child(_feat_name)

	_feat_meta = Label.new()
	UITheme.apply_fun_font(_feat_meta, 14, UITheme.FUN_PURPLE_DARK, true)
	f_info.add_child(_feat_meta)

	_feat_action_btn = Button.new()
	_feat_action_btn.custom_minimum_size = Vector2(0, 46)
	_feat_action_btn.add_theme_font_size_override("font_size", 18)
	UITheme.style_toy_button(_feat_action_btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 16, 0)
	_feat_action_btn.pressed.connect(func(): _on_skin_action(_selected_preview_id))
	f_info.add_child(_feat_action_btn)

	# Rarity Filter Tabs
	var f_scroll := ScrollContainer.new()
	f_scroll.custom_minimum_size = Vector2(0, 40)
	f_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(f_scroll)
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	f_scroll.add_child(filter_row)
	for r_name in ["ALL", "COMMON", "RARE", "EPIC", "LEGENDARY", "MYTHIC"]:
		var btn := Button.new()
		btn.text = "LEG." if r_name == "LEGENDARY" else r_name
		btn.custom_minimum_size = Vector2(74, 34)
		btn.add_theme_font_size_override("font_size", 13)
		btn.pressed.connect(func(target_r: String = r_name):
			_filter_rarity = target_r
			_refresh()
		)
		filter_row.add_child(btn)
		_filter_btns[r_name] = btn

	# Sort row
	var s_row := HBoxContainer.new()
	v.add_child(s_row)
	var s_lbl := Label.new()
	s_lbl.text = "Tap any robot to try!"
	s_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.apply_fun_font(s_lbl, 14, UITheme.FUN_TEXT_SOFT, false)
	s_row.add_child(s_lbl)
	_sort_btn = Button.new()
	_sort_btn.text = "SORT: DEFAULT"
	_sort_btn.custom_minimum_size = Vector2(140, 32)
	_sort_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_toy_button(_sort_btn, Color("#EEF2FF"), Color("#C7D2FE"), UITheme.FUN_NAVY, 12)
	_sort_btn.pressed.connect(func():
		var idx := SORT_MODES.find(_sort_mode)
		_sort_mode = SORT_MODES[(idx + 1) % SORT_MODES.size()]
		_sort_btn.text = "SORT: %s" % _sort_mode
		_apply_sort()
		_refresh()
	)
	s_row.add_child(_sort_btn)

	# 2-Column Scrollable Robot Toy Grid
	var scroll := ScrollContainer.new()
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
	UITheme.apply_fun_font(_msg_lbl, 14, UITheme.FUN_GREEN_DARK, true)
	v.add_child(_msg_lbl)

	var close_btn := Button.new()
	close_btn.text = "DONE"
	close_btn.custom_minimum_size = Vector2(0, 52)
	close_btn.add_theme_font_size_override("font_size", 20)
	UITheme.style_toy_button(close_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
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

		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ps := UITheme.make_toy_card(UITheme.FUN_CREAM, Color("#C7D6F5"), 18, 2, 5, 8, 8)
		pc.add_theme_stylebox_override("panel", ps)
		_grid.add_child(pc)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 5)
		pc.add_child(vb)

		var nm := Label.new()
		nm.text = str(s["name"])
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.clip_text = true
		UITheme.apply_fun_font(nm, 15, UITheme.FUN_NAVY, true)
		vb.add_child(nm)

		var stage_btn := Button.new()
		stage_btn.custom_minimum_size = Vector2(0, 86)
		stage_btn.clip_contents = true
		var sst := StyleBoxFlat.new()
		sst.bg_color = Color("#1B2A6B")
		sst.border_color = r_col
		sst.set_border_width_all(2)
		sst.set_corner_radius_all(14)
		stage_btn.add_theme_stylebox_override("normal", sst)
		stage_btn.add_theme_stylebox_override("hover", sst)
		stage_btn.add_theme_stylebox_override("pressed", sst)
		stage_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		stage_btn.pressed.connect(func(target_id: String = sid):
			_selected_preview_id = target_id
			_refresh()
		)
		vb.add_child(stage_btn)

		var holder := Control.new()
		holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		holder.position = Vector2(0, -2)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_btn.add_child(holder)

		var rv := RobotVisual.new()
		rv.scale = Vector2(0.92, 0.92)
		rv.set_skin(sid)
		rv.set_state(RobotVisual.AnimState.IDLE)
		holder.add_child(rv)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 38)
		btn.add_theme_font_size_override("font_size", 14)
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
			"button": btn,
			"robot": rv,
			"r_col": r_col,
			"price": int(s["price"]),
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
		_grid.move_child(sorted[i]["panel"], i)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_msg_lbl.text = ""
	_selected_preview_id = SaveManager.get_selected_skin()
	_refresh()
	show()

func _refresh() -> void:
	_coin_lbl.text = str(SaveManager.get_total_coins())
	var owned_count := 0
	var equipped_id := SaveManager.get_selected_skin()

	for r_key in _filter_btns.keys():
		var fb: Button = _filter_btns[r_key]
		var rk_s := str(r_key)
		var active: bool = (rk_s == _filter_rarity)
		var fill := UITheme.FUN_PINK if active else Color("#EEF2FF")
		var btm := UITheme.FUN_PINK_DARK if active else Color("#CBD5E1")
		UITheme.style_toy_button(fb, fill, btm, UITheme.FUN_TEXT_DARK, 14)

	for ref in _card_refs:
		var sid: String = ref["id"]
		var rarity: String = ref["rarity"]
		var is_owned := SaveManager.has_skin(sid)
		var is_eq := (sid == equipped_id)
		var price: int = ref["price"]
		var ps: StyleBoxFlat = ref["style"]
		var btn: Button = ref["button"]
		var rv: RobotVisual = ref["robot"]
		var pc: PanelContainer = ref["panel"]

		if is_owned:
			owned_count += 1
		pc.visible = (_filter_rarity == "ALL" or rarity == _filter_rarity)

		if is_eq:
			ps.border_color = UITheme.FUN_GREEN_DARK
			ps.bg_color = Color("#E7FFF0")
			btn.text = "EQUIPPED"
			btn.disabled = true
			UITheme.style_toy_button(btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 14)
			rv.set_state(RobotVisual.AnimState.VICTORY)
		elif is_owned:
			ps.border_color = UITheme.FUN_BLUE
			ps.bg_color = UITheme.FUN_CREAM
			btn.text = "EQUIP"
			btn.disabled = false
			UITheme.style_toy_button(btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 14)
			rv.set_state(RobotVisual.AnimState.IDLE)
		else:
			ps.border_color = Color("#CBD5E1")
			ps.bg_color = UITheme.FUN_WHITE
			if price == 0 and sid != "default":
				btn.text = "REWARD"
				btn.disabled = true
			else:
				btn.text = "BUY %d" % price
				btn.disabled = false
				UITheme.style_toy_button(btn, UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, UITheme.FUN_NAVY, 14)
			rv.set_state(RobotVisual.AnimState.IDLE)

	_count_lbl.text = "%d / %d Collected!" % [owned_count, _card_refs.size()]

	# Update featured box
	var fs := GameManager.get_skin_data(_selected_preview_id)
	var frarity := str(fs.get("rarity", "COMMON"))
	_feat_robot.set_skin(_selected_preview_id)
	_feat_robot.set_state(RobotVisual.AnimState.VICTORY)
	_feat_name.text = str(fs["name"])
	_feat_meta.text = frarity
	var feq := (_selected_preview_id == equipped_id)
	var fown := SaveManager.has_skin(_selected_preview_id)
	var fprice := int(fs["price"])
	if feq:
		_feat_action_btn.text = "WEARING NOW!"
		_feat_action_btn.disabled = true
	elif fown:
		_feat_action_btn.text = "EQUIP!"
		_feat_action_btn.disabled = false
		UITheme.style_toy_button(_feat_action_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 16, 0)
	elif fprice == 0 and _selected_preview_id != "default":
		_feat_action_btn.text = "BADGE REWARD"
		_feat_action_btn.disabled = true
	else:
		_feat_action_btn.text = "BUY • %d COINS" % fprice
		_feat_action_btn.disabled = false
		UITheme.style_toy_button(_feat_action_btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 16, 0)

func _on_skin_action(skin_id: String) -> void:
	var s := GameManager.get_skin_data(skin_id)
	var s_name := str(s["name"])
	if SaveManager.has_skin(skin_id):
		if SaveManager.get_selected_skin() == skin_id:
			return
		SaveManager.select_skin(skin_id)
		_msg_lbl.text = "%s equipped!" % s_name
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_GREEN_DARK)
		AudioManager.play_sfx("unlock", 0.0, 0.72)
		skin_changed.emit(skin_id)
		_refresh()
		return
	var price := int(s["price"])
	if price == 0 and skin_id != "default":
		_msg_lbl.text = "Win badge to unlock!"
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_ORANGE_DARK)
		AudioManager.play_sfx("locked", 0.0, 0.78)
		return
	if SaveManager.purchase_skin(skin_id, price):
		_msg_lbl.text = "Yay! You got %s!" % s_name
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_GREEN_DARK)
		AudioManager.play_sfx("complete", 0.0, 0.72)
		skin_changed.emit(skin_id)
		_refresh()
	else:
		_msg_lbl.text = "Need %d more coins!" % (price - SaveManager.get_total_coins())
		_msg_lbl.add_theme_color_override("font_color", UITheme.FUN_RED_DARK)
		AudioManager.play_sfx("locked", 0.0, 0.78)
