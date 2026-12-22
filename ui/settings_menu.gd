class_name SettingsMenu
extends CanvasLayer

## Upgraded Settings modal for GRAVITY FLIP 3.0.
## Includes Master/Music/SFX volume sliders, Vibration, Effects Quality, Trail Intensity,
## Screen Shake, Reduced Motion, and High Contrast toggles.

signal closed

var _card: PanelContainer
var _music_toggle: Button
var _sfx_toggle: Button
var _vib_toggle: Button
var _shake_toggle: Button
var _effects_btn: Button
var _trail_btn: Button
var _motion_toggle: Button
var _contrast_toggle: Button
var _master_slider: HSlider
var _music_slider: HSlider
var _sfx_slider: HSlider

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.10, 0.80)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(456, 790)
	var style := UITheme.make_panel_style(Color(0.052, 0.082, 0.22, 0.98), Color(0.0, 0.88, 1.0, 0.58), 26, 2, 0.65)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 18
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_card.add_child(v)

	var title := Label.new()
	title.text = "SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	v.add_child(title)

	_master_slider = _make_slider_row(v, "Master Volume", float(SaveManager.data.get("master_volume", 1.0)), func(val: float):
		SaveManager.set_audio_setting("master_volume", val)
		AudioManager.apply_settings()
	)

	_music_toggle = _make_toggle_row(v, "MUSIC", func():
		SaveManager.set_audio_setting("music_enabled", not bool(SaveManager.data["music_enabled"]))
		AudioManager.apply_settings()
		_refresh()
	)
	_music_slider = _make_slider_row(v, "Music Volume", float(SaveManager.data["music_volume"]), func(val: float):
		SaveManager.set_audio_setting("music_volume", val)
		AudioManager.apply_settings()
	)

	_sfx_toggle = _make_toggle_row(v, "SOUND EFFECTS", func():
		SaveManager.set_audio_setting("sfx_enabled", not bool(SaveManager.data["sfx_enabled"]))
		_refresh()
	)
	_sfx_slider = _make_slider_row(v, "SFX Volume", float(SaveManager.data["sfx_volume"]), func(val: float):
		SaveManager.set_audio_setting("sfx_volume", val)
	)

	_vib_toggle = _make_toggle_row(v, "VIBRATION", func():
		SaveManager.set_audio_setting("vibration_enabled", not bool(SaveManager.data["vibration_enabled"]))
		_refresh()
	)

	var vfx_hdr := Label.new()
	vfx_hdr.text = "VISUALS & EFFECTS"
	vfx_hdr.add_theme_font_size_override("font_size", 11)
	vfx_hdr.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(vfx_hdr)

	_effects_btn = _make_toggle_row(v, "EFFECTS QUALITY", func():
		var order := ["low", "medium", "high"]
		var cur := order.find(str(SaveManager.data.get("effects_quality", "high")))
		SaveManager.set_audio_setting("effects_quality", order[(cur + 1) % 3])
		_refresh()
	)

	_trail_btn = _make_toggle_row(v, "TRAIL INTENSITY", func():
		var order := ["low", "medium", "high"]
		var cur := order.find(str(SaveManager.data.get("trail_intensity", "high")))
		SaveManager.set_audio_setting("trail_intensity", order[(cur + 1) % 3])
		_refresh()
	)

	_shake_toggle = _make_toggle_row(v, "SCREEN SHAKE", func():
		SaveManager.set_audio_setting("screen_shake", not bool(SaveManager.data.get("screen_shake", true)))
		_refresh()
	)

	var acc_hdr := Label.new()
	acc_hdr.text = "ACCESSIBILITY"
	acc_hdr.add_theme_font_size_override("font_size", 11)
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
	ver.text = "GRAVITY FLIP 3.0  •  NEXT BUILDX"
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.add_theme_font_size_override("font_size", 11)
	ver.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	v.add_child(ver)

	var close_btn := Button.new()
	close_btn.text = "DONE"
	close_btn.custom_minimum_size = Vector2(0, 48)
	close_btn.add_theme_font_size_override("font_size", 18)
	UITheme.apply_primary_button(close_btn, UITheme.CYAN)
	close_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

	if not OS.has_feature("mobile"):
		var quit_btn := Button.new()
		quit_btn.text = "EXIT GAME"
		quit_btn.custom_minimum_size = Vector2(0, 34)
		quit_btn.add_theme_font_size_override("font_size", 12)
		UITheme.apply_secondary_button(quit_btn, Color("#ff4d79"))
		quit_btn.pressed.connect(func(): get_tree().quit(0))
		v.add_child(quit_btn)

	_refresh()

func _make_toggle_row(parent: VBoxContainer, label_text: String, cb: Callable) -> Button:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	row.add_child(lbl)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(114, 38)
	btn.add_theme_font_size_override("font_size", 13)
	UITheme.apply_secondary_button(btn, UITheme.CYAN)
	btn.pressed.connect(cb)
	row.add_child(btn)
	return btn

func _make_slider_row(parent: VBoxContainer, label_text: String, initial: float, cb: Callable) -> HSlider:
	var lbl := Label.new()
	lbl.text = label_text
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	parent.add_child(lbl)

	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = initial
	s.custom_minimum_size = Vector2(0, 22)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#18244d")
	bg.set_corner_radius_all(5)
	bg.content_margin_top = 4
	bg.content_margin_bottom = 4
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
	_card.scale = Vector2(0.90, 0.90)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.15)

func _refresh() -> void:
	_master_slider.value = float(SaveManager.data.get("master_volume", 1.0))
	_music_toggle.text = "ON" if bool(SaveManager.data["music_enabled"]) else "OFF"
	_sfx_toggle.text = "ON" if bool(SaveManager.data["sfx_enabled"]) else "OFF"
	_vib_toggle.text = "ON" if bool(SaveManager.data["vibration_enabled"]) else "OFF"
	_effects_btn.text = str(SaveManager.data.get("effects_quality", "high")).to_upper()
	_trail_btn.text = str(SaveManager.data.get("trail_intensity", "high")).to_upper()
	_shake_toggle.text = "ON" if bool(SaveManager.data.get("screen_shake", true)) else "OFF"
	_motion_toggle.text = "ON" if bool(SaveManager.data.get("reduced_motion", false)) else "OFF"
	_contrast_toggle.text = "ON" if bool(SaveManager.data.get("high_contrast", false)) else "OFF"
	_music_slider.value = float(SaveManager.data["music_volume"])
	_sfx_slider.value = float(SaveManager.data["sfx_volume"])
