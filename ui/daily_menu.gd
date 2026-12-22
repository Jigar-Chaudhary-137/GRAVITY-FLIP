class_name DailyMenu
extends CanvasLayer

## Offline Daily Challenge modal generated deterministically from the local date.

signal closed
signal reward_claimed(amount: int)

var _card: PanelContainer
var _date_lbl: Label
var _title_lbl: Label
var _desc_lbl: Label
var _progress_lbl: Label
var _progress_fill: ColorRect
var _progress_bg: ColorRect
var _reward_lbl: Label
var _claim_btn: Button
var _status_lbl: Label

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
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
	_card.custom_minimum_size = Vector2(448, 490)
	var style := UITheme.make_panel_style(Color(0.055, 0.085, 0.22, 0.98), Color(1.0, 0.82, 0.30, 0.65), 28, 2, 0.68)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 26
	style.content_margin_bottom = 24
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_card.add_child(v)

	var hdr := Label.new()
	hdr.text = "DAILY CHALLENGE"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 27)
	hdr.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	v.add_child(hdr)

	_date_lbl = Label.new()
	_date_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_date_lbl.add_theme_font_size_override("font_size", 12)
	_date_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	v.add_child(_date_lbl)

	var inner := PanelContainer.new()
	var is_s := UITheme.make_panel_style(Color(0.035, 0.055, 0.16, 0.95), Color(0.0, 0.88, 1.0, 0.38), 20, 2, 0.25)
	is_s.content_margin_left = 18
	is_s.content_margin_right = 18
	is_s.content_margin_top = 18
	is_s.content_margin_bottom = 18
	inner.add_theme_stylebox_override("panel", is_s)
	v.add_child(inner)

	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 10)
	inner.add_child(iv)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 22)
	_title_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	iv.add_child(_title_lbl)

	_desc_lbl = Label.new()
	_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.add_theme_font_size_override("font_size", 15)
	_desc_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	iv.add_child(_desc_lbl)

	_progress_bg = ColorRect.new()
	_progress_bg.custom_minimum_size = Vector2(0, 14)
	_progress_bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_bg.color = Color(0.10, 0.15, 0.34, 1.0)
	iv.add_child(_progress_bg)

	_progress_fill = ColorRect.new()
	_progress_fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_progress_fill.anchor_right = 0.0
	_progress_fill.color = UITheme.CYAN
	_progress_bg.add_child(_progress_fill)

	_progress_lbl = Label.new()
	_progress_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_lbl.add_theme_font_size_override("font_size", 14)
	_progress_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	iv.add_child(_progress_lbl)

	var rew_row := HBoxContainer.new()
	rew_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rew_row.add_theme_constant_override("separation", 8)
	v.add_child(rew_row)

	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(24, 24)
	rew_row.add_child(ci)

	_reward_lbl = Label.new()
	_reward_lbl.add_theme_font_size_override("font_size", 20)
	_reward_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	rew_row.add_child(_reward_lbl)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.custom_minimum_size = Vector2(0, 20)
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", UITheme.SUCCESS)
	v.add_child(_status_lbl)

	_claim_btn = Button.new()
	_claim_btn.custom_minimum_size = Vector2(0, 56)
	_claim_btn.add_theme_font_size_override("font_size", 19)
	UITheme.apply_hero_play_button(_claim_btn)
	_claim_btn.pressed.connect(_on_claim_pressed)
	v.add_child(_claim_btn)

	var note_pad := Control.new()
	note_pad.custom_minimum_size = Vector2(0, 4)
	v.add_child(note_pad)

	var note := Label.new()
	note.text = "Offline daily rotation  •  Resets each calendar day"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 11)
	note.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	v.add_child(note)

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
	var st := DailyManager.get_status()
	var ch: Dictionary = st["challenge"]
	_date_lbl.text = "DATE  %s" % str(ch["date"])
	_title_lbl.text = str(ch["title"])
	_desc_lbl.text = str(ch["desc"])
	var prog := int(st["progress"])
	var target := maxi(1, int(st["target"]))
	var ratio := clampf(float(prog) / float(target), 0.0, 1.0)
	_progress_fill.anchor_right = ratio
	_progress_fill.offset_right = 0.0
	_progress_fill.color = UITheme.SUCCESS if bool(st["completed"]) else UITheme.CYAN
	_progress_lbl.text = "%d / %d" % [prog, target]
	_reward_lbl.text = "+%d COINS" % int(ch["reward"])

	if bool(st["claimed"]):
		_claim_btn.text = "REWARD CLAIMED"
		_claim_btn.disabled = true
		_status_lbl.text = "Great job! Come back tomorrow for a new challenge."
		_status_lbl.add_theme_color_override("font_color", UITheme.SUCCESS)
	elif bool(st["completed"]):
		_claim_btn.text = "CLAIM REWARD"
		_claim_btn.disabled = false
		_status_lbl.text = "Challenge complete — claim your bonus coins!"
		_status_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	else:
		_claim_btn.text = "PLAY TO COMPLETE"
		_claim_btn.disabled = true
		_status_lbl.text = ""

func _on_claim_pressed() -> void:
	var got := DailyManager.claim_reward()
	if got > 0:
		AudioManager.play_sfx("complete", 0.0, 0.85)
		reward_claimed.emit(got)
	_refresh()
