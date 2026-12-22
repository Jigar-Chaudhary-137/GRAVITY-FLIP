class_name WeeklyMenu
extends CanvasLayer

## GRAVITY FLIP — Playful Kid-Friendly Weekly Challenges!

signal closed
signal reward_claimed(amount: int)

var _card: PanelContainer
var _week_lbl: Label
var _list_box: VBoxContainer
var _status_lbl: Label

func _ready() -> void:
	layer = 82
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	bg.set_palette(Color("#A66CFF"), Color("#7B61FF"), Color("#2EB8FF"))
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", int(maxf(20.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(20.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 26, 3, 7, 16, 18))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	var hdr := Label.new()
	hdr.text = "WEEKLY FUN!"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(hdr, 26, UITheme.FUN_PURPLE_DARK, true)
	v.add_child(hdr)

	_week_lbl = Label.new()
	_week_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_week_lbl, 14, UITheme.FUN_TEXT_SOFT, false)
	v.add_child(_week_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 12)
	scroll.add_child(_list_box)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_status_lbl, 15, UITheme.FUN_GREEN_DARK, true)
	v.add_child(_status_lbl)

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

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_status_lbl.text = ""
	_refresh()
	show()

func _refresh() -> void:
	var st := WeeklyManager.get_status()
	_week_lbl.text = "WEEK %s" % str(st["week_key"])
	for c in _list_box.get_children():
		c.queue_free()

	for m in st["missions"]:
		var slot := int(m["slot"])
		var ch: Dictionary = m["challenge"]
		var prog := int(m["progress"])
		var target := maxi(1, int(m["target"]))
		var completed := bool(m["completed"])
		var claimed := bool(m["claimed"])
		var can_claim := bool(m["can_claim"])

		var card := PanelContainer.new()
		var bg_c := Color("#E7FFF0") if claimed else (Color("#FFF9DB") if can_claim else UITheme.FUN_CREAM)
		var bd_c := UITheme.FUN_GREEN_DARK if claimed else (UITheme.FUN_YELLOW_DARK if can_claim else UITheme.FUN_PURPLE)
		card.add_theme_stylebox_override("panel", UITheme.make_toy_card(bg_c, bd_c, 20, 3, 5, 14, 14))
		_list_box.add_child(card)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 7)
		card.add_child(vb)

		var top := HBoxContainer.new()
		vb.add_child(top)
		var tl := Label.new()
		tl.text = str(ch["title"])
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UITheme.apply_fun_font(tl, 18, UITheme.FUN_NAVY, true)
		top.add_child(tl)
		var rl := Label.new()
		rl.text = "+%dc" % int(ch["reward"])
		UITheme.apply_fun_font(rl, 16, UITheme.FUN_ORANGE_DARK, true)
		top.add_child(rl)

		var dl := Label.new()
		dl.text = str(ch["desc"])
		UITheme.apply_fun_font(dl, 14, UITheme.FUN_TEXT_SOFT, false)
		vb.add_child(dl)

		var pr := HBoxContainer.new()
		pr.add_theme_constant_override("separation", 8)
		vb.add_child(pr)
		var track := ColorRect.new()
		track.custom_minimum_size = Vector2(0, 12)
		track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		track.color = Color("#DCE7F8")
		pr.add_child(track)
		var fill := ColorRect.new()
		fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		fill.anchor_right = clampf(float(prog) / float(target), 0.0, 1.0)
		fill.color = UITheme.FUN_GREEN if (completed or claimed) else UITheme.FUN_PURPLE
		track.add_child(fill)
		var pl := Label.new()
		pl.text = "%d / %d" % [prog, target]
		UITheme.apply_fun_font(pl, 14, UITheme.FUN_NAVY, true)
		pr.add_child(pl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 44)
		btn.add_theme_font_size_override("font_size", 16)
		if claimed:
			btn.text = "YAY! CLAIMED"
			btn.disabled = true
			UITheme.style_toy_button(btn, Color("#D1FAE5"), UITheme.FUN_GREEN_DARK, UITheme.FUN_GREEN_DARK, 14)
		elif can_claim:
			btn.text = "CLAIM PRIZE!"
			btn.disabled = false
			UITheme.style_toy_button(btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 14, 0)
			btn.pressed.connect(func(s_idx: int = slot):
				var res := WeeklyManager.claim_mission(s_idx)
				if int(res["coins"]) > 0:
					_status_lbl.text = "Prize claimed! +%d Coins!" % int(res["coins"])
					reward_claimed.emit(int(res["coins"]))
				_refresh()
			)
		else:
			btn.text = "KEEP GOING!"
			btn.disabled = true
			UITheme.style_toy_button(btn, Color("#E2E8F0"), Color("#CBD5E1"), Color("#64748B"), 14)
		vb.add_child(btn)
