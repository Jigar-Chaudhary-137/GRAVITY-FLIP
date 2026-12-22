class_name DailyMenu
extends CanvasLayer

## GRAVITY FLIP — Playful Kid-Friendly Daily Rewards & Missions!
## Big gift calendar, big coin/star rewards, short easy labels, and big CLAIM buttons.

signal closed
signal reward_claimed(amount: int)
signal weekly_requested

var _card: PanelContainer
var _missions_box: VBoxContainer
var _login_grid: HBoxContainer
var _login_claim_btn: Button
var _status_lbl: Label

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	bg.set_palette(Color("#FFD44D"), Color("#FF9F43"), Color("#FF6B81"))
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", int(maxf(16.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(16.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 26, 3, 7, 16, 16))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	var hdr_row := HBoxContainer.new()
	v.add_child(hdr_row)
	var hdr := Label.new()
	hdr.text = "DAILY REWARDS!"
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.apply_fun_font(hdr, 24, UITheme.FUN_NAVY, true)
	hdr_row.add_child(hdr)

	var wk_btn := Button.new()
	wk_btn.text = "WEEKLY"
	wk_btn.custom_minimum_size = Vector2(96, 40)
	wk_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_toy_button(wk_btn, UITheme.FUN_PURPLE, UITheme.FUN_PURPLE_DARK, UITheme.FUN_TEXT_DARK, 14)
	wk_btn.pressed.connect(func():
		hide()
		weekly_requested.emit()
	)
	hdr_row.add_child(wk_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 12)
	scroll.add_child(inner)

	# 7-Day Gift Strip
	var cal := PanelContainer.new()
	cal.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color("#FFF8DC"), UITheme.FUN_YELLOW_DARK, 20, 3, 5, 12, 12))
	inner.add_child(cal)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	cal.add_child(cv)
	var ct := Label.new()
	ct.text = "7-DAY GIFT CALENDAR"
	ct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(ct, 17, UITheme.FUN_NAVY, true)
	cv.add_child(ct)

	_login_grid = HBoxContainer.new()
	_login_grid.add_theme_constant_override("separation", 4)
	cv.add_child(_login_grid)

	_login_claim_btn = Button.new()
	_login_claim_btn.custom_minimum_size = Vector2(0, 48)
	_login_claim_btn.add_theme_font_size_override("font_size", 18)
	_login_claim_btn.pressed.connect(_on_claim_login)
	cv.add_child(_login_claim_btn)

	var mt := Label.new()
	mt.text = "TODAY'S FUN MISSIONS"
	mt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(mt, 18, UITheme.FUN_NAVY, true)
	inner.add_child(mt)

	_missions_box = VBoxContainer.new()
	_missions_box.add_theme_constant_override("separation", 10)
	inner.add_child(_missions_box)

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
	for c in _login_grid.get_children():
		c.queue_free()
	var lst := DailyManager.get_login_status()
	var streak := int(lst["streak_day"])
	var next_day := int(lst["next_day"])
	var can_claim := bool(lst["can_claim"])
	var rewards: Array = lst["rewards"]

	for r in rewards:
		var day := int(r["day"])
		var is_done := (day <= streak and not (can_claim and streak == 7))
		var is_today := (can_claim and day == next_day)
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg_c := UITheme.FUN_YELLOW if is_today else (Color("#D1FAE5") if is_done else Color.WHITE)
		var bd_c := UITheme.FUN_ORANGE_DARK if is_today else (UITheme.FUN_GREEN_DARK if is_done else Color("#CBD5E1"))
		cell.add_theme_stylebox_override("panel", UITheme.make_toy_card(bg_c, bd_c, 12, 2, 4, 2, 6))
		_login_grid.add_child(cell)
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 1)
		cell.add_child(cv)
		var dl := Label.new()
		dl.text = "D%d" % day
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UITheme.apply_fun_font(dl, 12, UITheme.FUN_NAVY, true)
		cv.add_child(dl)
		var rl := Label.new()
		var ca := int(r["coins"])
		rl.text = "✓" if is_done else ("%d" % ca if ca > 0 else "XP")
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UITheme.apply_fun_font(rl, 12, UITheme.FUN_GREEN_DARK if is_done else UITheme.FUN_ORANGE_DARK, true)
		cv.add_child(rl)

	if can_claim:
		var rew_d: Dictionary = rewards[next_day - 1]
		_login_claim_btn.text = "GET GIFT! (%s)" % str(rew_d["label"])
		_login_claim_btn.disabled = false
		UITheme.style_toy_button(_login_claim_btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 16, 0)
	else:
		_login_claim_btn.text = "GIFT CLAIMED! SEE YOU TOMORROW"
		_login_claim_btn.disabled = true
		UITheme.style_toy_button(_login_claim_btn, Color("#CBD5E1"), Color("#94A3B8"), Color("#475569"), 16)

	for c in _missions_box.get_children():
		c.queue_free()
	for m in DailyManager.get_missions():
		var slot := int(m["slot"])
		var ch: Dictionary = m["challenge"]
		var prog := int(m["progress"])
		var target := maxi(1, int(m["target"]))
		var completed := bool(m["completed"])
		var claimed := bool(m["claimed"])
		var m_claim := bool(m["can_claim"])

		var card := PanelContainer.new()
		var bg_c := Color("#E7FFF0") if claimed else (Color("#FFF9DB") if m_claim else UITheme.FUN_CREAM)
		var bd_c := UITheme.FUN_GREEN_DARK if claimed else (UITheme.FUN_YELLOW_DARK if m_claim else UITheme.FUN_BLUE)
		card.add_theme_stylebox_override("panel", UITheme.make_toy_card(bg_c, bd_c, 18, 2, 5, 14, 12))
		_missions_box.add_child(card)
		var mv := VBoxContainer.new()
		mv.add_theme_constant_override("separation", 6)
		card.add_child(mv)

		var top := HBoxContainer.new()
		mv.add_child(top)
		var tl := Label.new()
		tl.text = str(ch["title"])
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UITheme.apply_fun_font(tl, 18, UITheme.FUN_NAVY, true)
		top.add_child(tl)
		var rw := Label.new()
		rw.text = "+%d 🪙" % int(ch["reward"])
		UITheme.apply_fun_font(rw, 15, UITheme.FUN_ORANGE_DARK, true)
		top.add_child(rw)

		var desc := Label.new()
		desc.text = str(ch["desc"]).to_upper()
		UITheme.apply_fun_font(desc, 14, UITheme.FUN_TEXT_SOFT, false)
		mv.add_child(desc)

		var pr := HBoxContainer.new()
		pr.add_theme_constant_override("separation", 8)
		mv.add_child(pr)
		var track := ColorRect.new()
		track.custom_minimum_size = Vector2(0, 12)
		track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		track.color = Color("#DCE7F8")
		pr.add_child(track)
		var fill := ColorRect.new()
		fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		fill.anchor_right = clampf(float(prog) / float(target), 0.0, 1.0)
		fill.color = UITheme.FUN_GREEN if (completed or claimed) else UITheme.FUN_BLUE
		track.add_child(fill)
		var pl := Label.new()
		pl.text = "%d / %d" % [prog, target]
		UITheme.apply_fun_font(pl, 14, UITheme.FUN_NAVY, true)
		pr.add_child(pl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 44)
		btn.add_theme_font_size_override("font_size", 17)
		if claimed:
			btn.text = "YAY! CLAIMED"
			btn.disabled = true
			UITheme.style_toy_button(btn, Color("#D1FAE5"), UITheme.FUN_GREEN_DARK, UITheme.FUN_GREEN_DARK, 14)
		elif m_claim:
			btn.text = "CLAIM REWARD!"
			btn.disabled = false
			UITheme.style_toy_button(btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 14, 0)
			btn.pressed.connect(func(s_idx: int = slot): _on_claim_mission(s_idx))
		else:
			btn.text = "KEEP PLAYING!"
			btn.disabled = true
			UITheme.style_toy_button(btn, Color("#E2E8F0"), Color("#CBD5E1"), Color("#64748B"), 14)
		mv.add_child(btn)

func _on_claim_mission(slot_idx: int) -> void:
	var res := DailyManager.claim_mission(slot_idx)
	if int(res["coins"]) > 0 or int(res["xp"]) > 0:
		_status_lbl.text = "Yay! +%d Coins & +%d XP!" % [int(res["coins"]), int(res["xp"])]
		reward_claimed.emit(int(res["coins"]))
	_refresh()

func _on_claim_login() -> void:
	var res := DailyManager.claim_login_reward()
	if int(res["day"]) > 0:
		_status_lbl.text = "Day %d gift opened!" % int(res["day"])
		reward_claimed.emit(int(res["coins"]))
	_refresh()
