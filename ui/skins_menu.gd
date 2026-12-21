class_name SkinsMenu
extends CanvasLayer

## Interactive Robot Skins Shop with live animated preview for all 4 implemented skins.
## Uses saved Energy Coins for unlocks and persists selection immediately.

signal closed
signal skin_changed(skin_id: String)

var _card: PanelContainer
var _coin_lbl: Label
var _preview_robot: RobotVisual
var _name_lbl: Label
var _tagline_lbl: Label
var _action_btn: Button
var _skin_cards: Array[Button] = []
var _selected_preview_id: String = "default"
var _msg_lbl: Label

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_selected_preview_id = SaveManager.get_selected_skin()
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.11, 0.80)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(468, 690)
	var style := UITheme.make_panel_style(Color(0.055, 0.085, 0.22, 0.98), Color(0.65, 0.38, 1.0, 0.65), 28, 2, 0.7)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	# Header with coin pill
	var header := HBoxContainer.new()
	v.add_child(header)

	var title := Label.new()
	title.text = "ROBOT SKINS"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	header.add_child(title)

	var coin_pill := PanelContainer.new()
	var cp := UITheme.make_panel_style(Color(0.08, 0.11, 0.28, 0.92), Color(1.0, 0.82, 0.3, 0.55), 18, 2, 0.2)
	cp.content_margin_left = 10
	cp.content_margin_right = 14
	cp.content_margin_top = 4
	cp.content_margin_bottom = 4
	coin_pill.add_theme_stylebox_override("panel", cp)
	header.add_child(coin_pill)

	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 6)
	coin_pill.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(22, 22)
	crow.add_child(ci)
	_coin_lbl = Label.new()
	_coin_lbl.text = "0"
	_coin_lbl.add_theme_font_size_override("font_size", 18)
	_coin_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	crow.add_child(_coin_lbl)

	# Live robot showcase stage
	var stage := Panel.new()
	stage.custom_minimum_size = Vector2(0, 178)
	var st_s := UITheme.make_panel_style(Color(0.035, 0.055, 0.16, 0.95), Color(0.0, 0.88, 1.0, 0.32), 20, 2, 0.25)
	stage.add_theme_stylebox_override("panel", st_s)
	v.add_child(stage)

	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	stage.add_child(holder)

	_preview_robot = RobotVisual.new()
	_preview_robot.scale = Vector2(2.05, 2.05)
	_preview_robot.position = Vector2(0, 14)
	_preview_robot.set_state(RobotVisual.AnimState.IDLE)
	holder.add_child(_preview_robot)

	_name_lbl = Label.new()
	_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_lbl.add_theme_font_size_override("font_size", 24)
	_name_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(_name_lbl)

	_tagline_lbl = Label.new()
	_tagline_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tagline_lbl.add_theme_font_size_override("font_size", 13)
	_tagline_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	v.add_child(_tagline_lbl)

	# 2x2 Grid of all 4 skins
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(grid)

	var skins := GameManager.get_all_skins()
	for s in skins:
		var sid := str(s["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 74)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 15)
		btn.set_meta("skin_id", sid)
		btn.pressed.connect(func(target_id: String = sid):
			_selected_preview_id = target_id
			_refresh()
		)
		UITheme.apply_secondary_button(btn, s["accent"])
		grid.add_child(btn)
		_skin_cards.append(btn)

	_msg_lbl = Label.new()
	_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg_lbl.custom_minimum_size = Vector2(0, 20)
	_msg_lbl.add_theme_font_size_override("font_size", 13)
	_msg_lbl.add_theme_color_override("font_color", UITheme.MAGENTA)
	v.add_child(_msg_lbl)

	_action_btn = Button.new()
	_action_btn.custom_minimum_size = Vector2(0, 56)
	_action_btn.add_theme_font_size_override("font_size", 20)
	UITheme.apply_hero_play_button(_action_btn)
	_action_btn.pressed.connect(_on_action_pressed)
	v.add_child(_action_btn)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(0, 48)
	close_btn.add_theme_font_size_override("font_size", 16)
	UITheme.apply_secondary_button(close_btn)
	close_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_selected_preview_id = SaveManager.get_selected_skin()
	_msg_lbl.text = ""
	_refresh()
	show()
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.88, 0.88)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _refresh() -> void:
	_coin_lbl.text = str(SaveManager.get_total_coins())
	var s := GameManager.get_skin_data(_selected_preview_id)
	_preview_robot.set_skin(_selected_preview_id)
	_name_lbl.text = str(s["name"])
	_name_lbl.add_theme_color_override("font_color", s["accent"])
	_tagline_lbl.text = str(s["tagline"])

	var owned := SaveManager.has_skin(_selected_preview_id)
	var equipped := SaveManager.get_selected_skin() == _selected_preview_id
	var price := int(s["price"])

	if equipped:
		_action_btn.text = "EQUIPPED"
		_action_btn.disabled = true
	elif owned:
		_action_btn.text = "EQUIP SKIN"
		_action_btn.disabled = false
	else:
		_action_btn.text = "UNLOCK  •  %d COINS" % price
		_action_btn.disabled = false

	for btn in _skin_cards:
		var sid := str(btn.get_meta("skin_id"))
		var sd := GameManager.get_skin_data(sid)
		var is_owned := SaveManager.has_skin(sid)
		var is_eq := SaveManager.get_selected_skin() == sid
		var status := "EQUIPPED" if is_eq else ("OWNED" if is_owned else "%d COINS" % int(sd["price"]))
		btn.text = "%s\n%s" % [str(sd["name"]), status]
		var col: Color = sd["accent"]
		if sid == _selected_preview_id:
			var sb := UITheme.make_button_style(Color(0.14, 0.22, 0.48), col, 16, 3, Color(col.r, col.g, col.b, 0.35), 12)
			btn.add_theme_stylebox_override("normal", sb)
			btn.add_theme_stylebox_override("hover", sb)
		else:
			btn.add_theme_stylebox_override("normal", UITheme.make_button_style(Color("#10183a"), Color(col.r, col.g, col.b, 0.38), 16, 2, Color(0, 0, 0, 0.25), 6))

func _on_action_pressed() -> void:
	var s := GameManager.get_skin_data(_selected_preview_id)
	if SaveManager.has_skin(_selected_preview_id):
		SaveManager.select_skin(_selected_preview_id)
		_msg_lbl.text = "%s equipped!" % str(s["name"])
		_msg_lbl.add_theme_color_override("font_color", UITheme.SUCCESS)
		_preview_robot.set_state(RobotVisual.AnimState.VICTORY)
		AudioManager.play_sfx("unlock", 0.0, 0.75)
		skin_changed.emit(_selected_preview_id)
		_refresh()
		return

	var price := int(s["price"])
	if SaveManager.purchase_skin(_selected_preview_id, price):
		_msg_lbl.text = "Unlocked %s!" % str(s["name"])
		_msg_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
		_preview_robot.set_state(RobotVisual.AnimState.VICTORY)
		AudioManager.play_sfx("complete", 0.0, 0.72)
		skin_changed.emit(_selected_preview_id)
		_refresh()
	else:
		var need := price - SaveManager.get_total_coins()
		_msg_lbl.text = "Need %d more coins to unlock!" % need
		_msg_lbl.add_theme_color_override("font_color", UITheme.MAGENTA)
		AudioManager.play_sfx("locked", 0.0, 0.8)
