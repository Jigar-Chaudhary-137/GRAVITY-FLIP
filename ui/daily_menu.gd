class_name DailyMenu
extends CanvasLayer

## GRAVITY FLIP 4.0 — Daily Missions (3 Deterministic Slots) + 7-Day Login Calendar
## + Quick Weekly Challenges tab switch. Offline local persistence with single-claim guards.

signal closed
signal reward_claimed(amount: int)
signal weekly_requested

var _card: PanelContainer
var _date_lbl: Label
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
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.09, 0.88)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", int(maxf(16.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(16.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_BG, UITheme.DASH_BORDER, 22, 1, 16, 16))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	# Header
	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 8)
	v.add_child(hdr_row)
	var title_vb := VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(title_vb)
	var hdr := Label.new()
	hdr.text = "DAILY MISSIONS"
	hdr.add_theme_font_size_override("font_size", 21 + UITheme.get_ui_scale_delta())
	hdr.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	title_vb.add_child(hdr)
	_date_lbl = Label.new()
	_date_lbl.add_theme_font_size_override("font_size", 11)
	_date_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	title_vb.add_child(_date_lbl)

	var wk_btn := Button.new()
	wk_btn.text = "WEEKLY >"
	wk_btn.custom_minimum_size = Vector2(96, 36)
	wk_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wk_btn.add_theme_font_size_override("font_size", 11)
	UITheme.style_dash_button(wk_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_GOLD, 10, UITheme.DASH_GOLD)
	wk_btn.pressed.connect(func():
		hide()
		weekly_requested.emit()
	)
	hdr_row.add_child(wk_btn)

	# Scrollable body (3 daily missions + 7-day login strip)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	var inner_v := VBoxContainer.new()
	inner_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner_v.add_theme_constant_override("separation", 10)
	scroll.add_child(inner_v)

	# 7-Day Login Reward Calendar
	var cal_card := PanelContainer.new()
	cal_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_SEC, Color(0.90, 0.72, 0.29, 0.40), 16, 1, 12, 12))
	inner_v.add_child(cal_card)
	var cal_v := VBoxContainer.new()
	cal_v.add_theme_constant_override("separation", 8)
	cal_card.add_child(cal_v)

	var cal_hdr := Label.new()
	cal_hdr.text = "7-DAY LOGIN REWARDS"
	cal_hdr.add_theme_font_size_override("font_size", 12)
	cal_hdr.add_theme_color_override("font_color", UITheme.DASH_GOLD)
	cal_v.add_child(cal_hdr)

	_login_grid = HBoxContainer.new()
	_login_grid.add_theme_constant_override("separation", 4)
	cal_v.add_child(_login_grid)

	_login_claim_btn = Button.new()
	_login_claim_btn.custom_minimum_size = Vector2(0, 38)
	_login_claim_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_dash_primary_button(_login_claim_btn)
	_login_claim_btn.pressed.connect(_on_claim_login)
	cal_v.add_child(_login_claim_btn)

	# 3 Mission Cards Header
	var m_hdr := Label.new()
	m_hdr.text = "TODAY'S 3 MISSIONS"
	m_hdr.add_theme_font_size_override("font_size", 12)
	m_hdr.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	inner_v.add_child(m_hdr)

	_missions_box = VBoxContainer.new()
	_missions_box.add_theme_constant_override("separation", 9)
	inner_v.add_child(_missions_box)

	var note := Label.new()
	note.text = "Offline daily rotation  •  Resets every calendar day"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 10)
	note.add_theme_color_override("font_color", Color("#64748B"))
	inner_v.add_child(note)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.custom_minimum_size = Vector2(0, 18)
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_color", UITheme.DASH_GREEN)
	v.add_child(_status_lbl)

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

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_status_lbl.text = ""
	_refresh()
	show()
	if not bool(SaveManager.data.get("reduced_motion", false)):
		_card.modulate.a = 0.0
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _refresh() -> void:
	_date_lbl.text = "DATE  %s  •  OFFLINE LOCAL PROGRESS" % DailyManager.get_today_key()

	# Rebuild 7-Day Login Strip
	for c in _login_grid.get_children():
		c.queue_free()
	var lst := DailyManager.get_login_status()
	var streak := int(lst["streak_day"])
	var next_day := int(lst["next_day"])
	var can_claim_login := bool(lst["can_claim"])
	var rewards: Array = lst["rewards"]

	for r in rewards:
		var day := int(r["day"])
		var is_done := (day <= streak and not (can_claim_login and streak == 7))
		var is_today := (can_claim_login and day == next_day)
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var b_col := UITheme.DASH_GOLD if is_today else (UITheme.DASH_GREEN if is_done else UITheme.DASH_BORDER)
		var bg_col := Color("#24201A") if is_today else (Color("#10221C") if is_done else UITheme.DASH_CARD)
		cell.add_theme_stylebox_override("panel", UITheme.make_dash_card(bg_col, b_col, 9, 1, 2, 6))
		_login_grid.add_child(cell)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 2)
		cell.add_child(cv)
		var dl := Label.new()
		dl.text = "D%d" % day
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.add_theme_font_size_override("font_size", 10)
		dl.add_theme_color_override("font_color", UITheme.DASH_GOLD if is_today else (UITheme.DASH_GREEN if is_done else UITheme.DASH_MUTED))
		cv.add_child(dl)

		var rl := Label.new()
		var c_amt := int(r["coins"])
		var x_amt := int(r["xp"])
		rl.text = "✓" if is_done else (("%dc+" % c_amt if x_amt > 0 else "%dc" % c_amt) if c_amt > 0 else "%dX" % x_amt)
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.add_theme_font_size_override("font_size", 9)
		rl.add_theme_color_override("font_color", UITheme.DASH_GREEN if is_done else UITheme.DASH_TEXT)
		cv.add_child(rl)

	if can_claim_login:
		var rew_d: Dictionary = rewards[next_day - 1]
		_login_claim_btn.text = "CLAIM DAY %d  (%s)" % [next_day, str(rew_d["label"])]
		_login_claim_btn.disabled = false
	else:
		_login_claim_btn.text = "DAY %d CLAIMED  •  COME BACK TOMORROW" % maxi(1, streak)
		_login_claim_btn.disabled = true

	# Rebuild 3 Daily Mission Cards
	for c in _missions_box.get_children():
		c.queue_free()
	var missions := DailyManager.get_missions()
	for m in missions:
		var slot := int(m["slot"])
		var ch: Dictionary = m["challenge"]
		var prog := int(m["progress"])
		var target := maxi(1, int(m["target"]))
		var completed := bool(m["completed"])
		var claimed := bool(m["claimed"])
		var can_claim := bool(m["can_claim"])

		var card := PanelContainer.new()
		var b_col := UITheme.DASH_GREEN if claimed else (UITheme.DASH_GOLD if can_claim else UITheme.DASH_BORDER)
		card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_CARD, b_col, 14, 1, 14, 12))
		_missions_box.add_child(card)

		var mv := VBoxContainer.new()
		mv.add_theme_constant_override("separation", 6)
		card.add_child(mv)

		var top := HBoxContainer.new()
		mv.add_child(top)
		var tl := Label.new()
		tl.text = str(ch["title"])
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.add_theme_font_size_override("font_size", 14)
		tl.add_theme_color_override("font_color", UITheme.DASH_TEXT)
		top.add_child(tl)
		var rew := Label.new()
		rew.text = "+%dc  +%dXP" % [int(ch["reward"]), int(ch["xp"])]
		rew.add_theme_font_size_override("font_size", 11)
		rew.add_theme_color_override("font_color", UITheme.DASH_GOLD)
		top.add_child(rew)

		var desc := Label.new()
		desc.text = str(ch["desc"])
		desc.add_theme_font_size_override("font_size", 12)
		desc.add_theme_color_override("font_color", UITheme.DASH_MUTED)
		mv.add_child(desc)

		var p_row := HBoxContainer.new()
		p_row.add_theme_constant_override("separation", 8)
		mv.add_child(p_row)
		var track := ColorRect.new()
		track.custom_minimum_size = Vector2(0, 8)
		track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		track.color = Color("#1B2A48")
		p_row.add_child(track)
		var fill := ColorRect.new()
		fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		fill.anchor_right = clampf(float(prog) / float(target), 0.0, 1.0)
		fill.color = UITheme.DASH_GREEN if (completed or claimed) else UITheme.DASH_CYAN
		track.add_child(fill)
		var pl := Label.new()
		pl.text = "%d/%d" % [prog, target]
		pl.add_theme_font_size_override("font_size", 11)
		pl.add_theme_color_override("font_color", UITheme.DASH_TEXT)
		p_row.add_child(pl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 36)
		btn.add_theme_font_size_override("font_size", 12)
		if claimed:
			btn.text = "CLAIMED"
			btn.disabled = true
			UITheme.style_dash_button(btn, UITheme.DASH_SEC, UITheme.DASH_SEC, UITheme.DASH_GREEN, 10, UITheme.DASH_GREEN)
		elif can_claim:
			btn.text = "CLAIM REWARD"
			btn.disabled = false
			UITheme.apply_dash_primary_button(btn)
			btn.pressed.connect(func(s_idx: int = slot): _on_claim_mission(s_idx))
		else:
			btn.text = "IN PROGRESS"
			btn.disabled = true
			UITheme.style_dash_button(btn, UITheme.DASH_SEC, UITheme.DASH_SEC, UITheme.DASH_BORDER, 10, UITheme.DASH_MUTED)
		mv.add_child(btn)

func _on_claim_mission(slot_idx: int) -> void:
	var res := DailyManager.claim_mission(slot_idx)
	var coins := int(res["coins"])
	var xp := int(res["xp"])
	if coins > 0 or xp > 0:
		_status_lbl.text = "Claimed +%d coins & +%d XP!" % [coins, xp]
		reward_claimed.emit(coins)
	_refresh()

func _on_claim_login() -> void:
	var res := DailyManager.claim_login_reward()
	var day := int(res["day"])
	if day > 0:
		_status_lbl.text = "Day %d bonus claimed! (+%dc, +%dXP)" % [day, int(res["coins"]), int(res["xp"])]
		reward_claimed.emit(int(res["coins"]))
	_refresh()
