class_name SettingsMenu
extends CanvasLayer

## Settings modal with Music/SFX toggles, volume sliders, and mobile Vibration toggle.

signal closed

var _card: PanelContainer
var _music_toggle: Button
var _sfx_toggle: Button
var _vib_toggle: Button
var _motion_toggle: Button
var _contrast_toggle: Button
var _music_slider: HSlider
var _sfx_slider: HSlider

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.10, 0.78)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(436, 610)
	var style := UITheme.make_panel_style(Color(0.055, 0.085, 0.22, 0.97), Color(0.0, 0.88, 1.0, 0.58), 28, 2, 0.65)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 26
	style.content_margin_bottom = 24
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	var title := Label.new()
	title.text = "SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	v.add_child(title)

	# Music row
	_music_toggle = _make_toggle_row(v, "MUSIC", func():
		SaveManager.set_audio_setting("music_enabled", not bool(SaveManager.data["music_enabled"]))
		AudioManager.apply_settings()
		_refresh()
	)
	_music_slider = _make_slider_row(v, "Music Volume", float(SaveManager.data["music_volume"]), func(val: float):
		SaveManager.set_audio_setting("music_volume", val)
		AudioManager.apply_settings()
	)

	# SFX row
	_sfx_toggle = _make_toggle_row(v, "SOUND EFFECTS", func():
		SaveManager.set_audio_setting("sfx_enabled", not bool(SaveManager.data["sfx_enabled"]))
		_refresh()
	)
	_sfx_slider = _make_slider_row(v, "SFX Volume", float(SaveManager.data["sfx_volume"]), func(val: float):
		SaveManager.set_audio_setting("sfx_volume", val)
	)

	# Vibration row
	_vib_toggle = _make_toggle_row(v, "VIBRATION", func():
		SaveManager.set_audio_setting("vibration_enabled", not bool(SaveManager.data["vibration_enabled"]))
		_refresh()
	)

	# Accessibility section
	var acc_hdr := Label.new()
	acc_hdr.text = "ACCESSIBILITY"
	acc_hdr.add_theme_font_size_override("font_size", 12)
	acc_hdr.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(acc_hdr)

	_motion_toggle = _make_toggle_row(v, "REDUCED MOTION", func():
		SaveManager.set_audio_setting("reduced_motion", not bool(SaveManager.data.get("reduced_motion", false)))
		_refresh()
	)

	_contrast_toggle = _make_toggle_row(v, "HIGH CONTRAST", func():
		SaveManager.set_audio_setting("high_contrast", not bool(SaveManager.data.get("high_contrast", false)))
		_refresh()
	)

	var ver := Label.new()
	ver.text = "GRAVITY FLIP v1.0  •  NEXT BUILDX"
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.add_theme_font_size_override("font_size", 12)
	ver.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	v.add_child(ver)

	var close_btn := Button.new()
	close_btn.text = "DONE"
	close_btn.custom_minimum_size = Vector2(0, 54)
	close_btn.add_theme_font_size_override("font_size", 19)
	UITheme.apply_primary_button(close_btn, UITheme.CYAN)
	close_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

	_refresh()

func _make_toggle_row(parent: VBoxContainer, label_text: String, cb: Callable) -> Button:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 17)
	lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	row.add_child(lbl)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(110, 44)
	btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_secondary_button(btn, UITheme.CYAN)
	btn.pressed.connect(cb)
	row.add_child(btn)
	return btn

func _make_slider_row(parent: VBoxContainer, label_text: String, initial: float, cb: Callable) -> HSlider:
	var lbl := Label.new()
	lbl.text = label_text
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	parent.add_child(lbl)

	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = initial
	s.custom_minimum_size = Vector2(0, 26)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#18244d")
	bg.set_corner_radius_all(5)
	bg.content_margin_top = 5
	bg.content_margin_bottom = 5
	var fg := StyleBoxFlat.new()
	fg.bg_color = UITheme.CYAN
	fg.set_corner_radius_all(5)
	s.add_theme_stylebox_override("slider", bg)
	s.add_theme_stylebox_override("grabber_area", fg)
	s.add_theme_stylebox_override("grabber_area_highlight", fg)
	s.value_changed.connect(cb)
	parent.add_child(s)
	return s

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
	tw.tween_property(_card, "modulate:a", 1.0, 0.15)

func _refresh() -> void:
	_music_toggle.text = "ON" if bool(SaveManager.data["music_enabled"]) else "OFF"
	_sfx_toggle.text = "ON" if bool(SaveManager.data["sfx_enabled"]) else "OFF"
	_vib_toggle.text = "ON" if bool(SaveManager.data["vibration_enabled"]) else "OFF"
	if _motion_toggle != null:
		_motion_toggle.text = "ON" if bool(SaveManager.data.get("reduced_motion", false)) else "OFF"
	if _contrast_toggle != null:
		_contrast_toggle.text = "ON" if bool(SaveManager.data.get("high_contrast", false)) else "OFF"
	_music_slider.value = float(SaveManager.data["music_volume"])
	_sfx_slider.value = float(SaveManager.data["sfx_volume"])
