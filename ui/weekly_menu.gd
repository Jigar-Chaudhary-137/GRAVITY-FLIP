class_name WeeklyMenu
extends CanvasLayer

## GRAVITY FLIP 4.0 — Offline Weekly Challenges screen.
## Displays 3 deterministic weekly milestones with progress bars, coins + XP rewards,
## and single-claim protection.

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
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.09, 0.88)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", int(maxf(22.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(22.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_BG, UITheme.DASH_BORDER, 22, 1, 16, 18))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	var hdr := Label.new()
	hdr.text = "WEEKLY CHALLENGES"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 22 + UITheme.get_ui_scale_delta())
	hdr.add_theme_color_override("font_color", UITheme.DASH_GOLD)
	v.add_child(hdr)

	_week_lbl = Label.new()
	_week_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_week_lbl.add_theme_font_size_override("font_size", 11)
	_week_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	v.add_child(_week_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 11)
	scroll.add_child(_list_box)

	var note := Label.new()
	note.text = "Offline weekly rotation  •  Resets every Monday/week key"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 10)
	note.add_theme_color_override("font_color", Color("#64748B"))
	v.add_child(note)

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
	var st := WeeklyManager.get_status()
	_week_lbl.text = "WEEK %s  •  LOCAL MILESTONES" % str(st["week_key"])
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
		var b_col := UITheme.DASH_GREEN if claimed else (UITheme.DASH_GOLD if can_claim else UITheme.DASH_BORDER)
		card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_CARD, b_col, 16, 1, 14, 14))
		_list_box.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 7)
		card.add_child(vb)

		var top := HBoxContainer.new()
		vb.add_child(top)
		var tl := Label.new()
		tl.text = str(ch["title"])
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.add_theme_font_size_override("font_size", 15)
		tl.add_theme_color_override("font_color", UITheme.DASH_TEXT)
		top.add_child(tl)
		var rl := Label.new()
		rl.text = "+%dc  +%dXP" % [int(ch["reward"]), int(ch["xp"])]
		rl.add_theme_font_size_override("font_size", 12)
		rl.add_theme_color_override("font_color", UITheme.DASH_GOLD)
		top.add_child(rl)

		var dl := Label.new()
		dl.text = str(ch["desc"])
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
		vb.add_child(dl)

		var pr := HBoxContainer.new()
		pr.add_theme_constant_override("separation", 8)
		vb.add_child(pr)
		var track := ColorRect.new()
		track.custom_minimum_size = Vector2(0, 9)
		track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		track.color = Color("#1B2A48")
		pr.add_child(track)
		var fill := ColorRect.new()
		fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		fill.anchor_right = clampf(float(prog) / float(target), 0.0, 1.0)
		fill.color = UITheme.DASH_GREEN if (completed or claimed) else UITheme.DASH_GOLD
		track.add_child(fill)
		var pl := Label.new()
		pl.text = "%d/%d" % [prog, target]
		pl.add_theme_font_size_override("font_size", 11)
		pl.add_theme_color_override("font_color", UITheme.DASH_TEXT)
		pr.add_child(pl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 38)
		btn.add_theme_font_size_override("font_size", 12)
		if claimed:
			btn.text = "CLAIMED"
			btn.disabled = true
			UITheme.style_dash_button(btn, UITheme.DASH_SEC, UITheme.DASH_SEC, UITheme.DASH_GREEN, 10, UITheme.DASH_GREEN)
		elif can_claim:
			btn.text = "CLAIM WEEKLY REWARD"
			btn.disabled = false
			UITheme.apply_dash_primary_button(btn)
			btn.pressed.connect(func(s_idx: int = slot):
				var res := WeeklyManager.claim_mission(s_idx)
				if int(res["coins"]) > 0:
					_status_lbl.text = "Weekly reward claimed! (+%dc, +%dXP)" % [int(res["coins"]), int(res["xp"])]
					reward_claimed.emit(int(res["coins"]))
				_refresh()
			)
		else:
			btn.text = "IN PROGRESS"
			btn.disabled = true
			UITheme.style_dash_button(btn, UITheme.DASH_SEC, UITheme.DASH_SEC, UITheme.DASH_BORDER, 10, UITheme.DASH_MUTED)
		vb.add_child(btn)
