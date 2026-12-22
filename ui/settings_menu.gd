class_name SettingsMenu
extends CanvasLayer

## GRAVITY FLIP 4.0 — Comprehensive Settings & Accessibility modal.
## Every setting directly changes live game behavior and persists in SaveManager v5.

signal closed
signal replay_tutorial_requested

var _card: PanelContainer
var _master_slider: HSlider
var _music_toggle: Button
var _music_slider: HSlider
var _sfx_toggle: Button
var _sfx_slider: HSlider
var _vib_toggle: Button
var _effects_btn: Button
var _trail_btn: Button
var _particle_btn: Button
var _sens_slider: HSlider
var _sens_lbl: Label
var _shake_toggle: Button
var _motion_toggle: Button
var _contrast_toggle: Button
var _text_scale_toggle: Button
var _save_info_lbl: Label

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

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	_card.add_child(root_v)

	var title := Label.new()
	title.text = "SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22 + UITheme.get_ui_scale_delta())
	title.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	root_v.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(scroll)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	scroll.add_child(v)

	# --- AUDIO ---
	_add_section_header(v, "AUDIO")
	_master_slider = _make_slider_row(v, "Master Volume", 0.0, 1.0, 0.05, float(SaveManager.data.get("master_volume", 1.0)), func(val: float):
		SaveManager.set_audio_setting("master_volume", val)
		AudioManager.apply_settings()
	)
	_music_toggle = _make_toggle_row(v, "Music", func():
		SaveManager.set_audio_setting("music_enabled", not bool(SaveManager.data["music_enabled"]))
		AudioManager.apply_settings()
		_refresh()
	)
	_music_slider = _make_slider_row(v, "Music Volume", 0.0, 1.0, 0.05, float(SaveManager.data["music_volume"]), func(val: float):
		SaveManager.set_audio_setting("music_volume", val)
		AudioManager.apply_settings()
	)
	_sfx_toggle = _make_toggle_row(v, "Sound Effects", func():
		SaveManager.set_audio_setting("sfx_enabled", not bool(SaveManager.data["sfx_enabled"]))
		_refresh()
	)
	_sfx_slider = _make_slider_row(v, "SFX Volume", 0.0, 1.0, 0.05, float(SaveManager.data["sfx_volume"]), func(val: float):
		SaveManager.set_audio_setting("sfx_volume", val)
	)

	# --- GRAPHICS ---
	_add_section_header(v, "GRAPHICS")
	_effects_btn = _make_toggle_row(v, "Effects Quality", func():
		var order := ["low", "medium", "high"]
		var cur := order.find(str(SaveManager.data.get("effects_quality", "high")))
		SaveManager.set_audio_setting("effects_quality", order[(cur + 1) % 3])
		_refresh()
	)
	_trail_btn = _make_toggle_row(v, "Trail Quality", func():
		var order := ["low", "medium", "high"]
		var cur := order.find(str(SaveManager.data.get("trail_intensity", "high")))
		SaveManager.set_audio_setting("trail_intensity", order[(cur + 1) % 3])
		_refresh()
	)
	_particle_btn = _make_toggle_row(v, "Particle Density", func():
		var order := ["low", "medium", "high"]
		var cur := order.find(str(SaveManager.data.get("particle_density", "high")))
		SaveManager.set_audio_setting("particle_density", order[(cur + 1) % 3])
		_refresh()
	)

	# --- GAMEPLAY ---
	_add_section_header(v, "GAMEPLAY")
	_sens_lbl = Label.new()
	_sens_lbl.add_theme_font_size_override("font_size", 11)
	_sens_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	v.add_child(_sens_lbl)
	_sens_slider = _make_slider_raw(v, 0.85, 1.20, 0.05, float(SaveManager.data.get("control_sensitivity", 1.0)), func(val: float):
		SaveManager.set_audio_setting("control_sensitivity", val)
		_refresh_sens_label()
	)
	_vib_toggle = _make_toggle_row(v, "Vibration", func():
		SaveManager.set_audio_setting("vibration_enabled", not bool(SaveManager.data["vibration_enabled"]))
		_refresh()
	)
	var tut_btn := _make_action_row(v, "Tutorial", "REPLAY", func():
		hide()
		replay_tutorial_requested.emit()
	)
	tut_btn.size_flags_horizontal = Control.SIZE_SHRINK_END

	# --- ACCESSIBILITY ---
	_add_section_header(v, "ACCESSIBILITY")
	_motion_toggle = _make_toggle_row(v, "Reduced Motion", func():
		SaveManager.set_audio_setting("reduced_motion", not bool(SaveManager.data.get("reduced_motion", false)))
		_refresh()
	)
	_contrast_toggle = _make_toggle_row(v, "High Contrast", func():
		SaveManager.set_audio_setting("high_contrast", not bool(SaveManager.data.get("high_contrast", false)))
		_refresh()
	)
	_shake_toggle = _make_toggle_row(v, "Screen Shake", func():
		SaveManager.set_audio_setting("screen_shake", not bool(SaveManager.data.get("screen_shake", true)))
		_refresh()
	)
	_text_scale_toggle = _make_toggle_row(v, "Larger UI Text", func():
		var cur := float(SaveManager.data.get("ui_text_scale", 1.0))
		SaveManager.set_audio_setting("ui_text_scale", 1.0 if cur > 1.04 else 1.10)
		_refresh()
	)

	# --- SYSTEM ---
	_add_section_header(v, "SYSTEM")
	var lang_row := HBoxContainer.new()
	v.add_child(lang_row)
	var ll := Label.new()
	ll.text = "Language"
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ll.add_theme_font_size_override("font_size", 13)
	ll.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	lang_row.add_child(ll)
	var lv := Label.new()
	lv.text = "ENGLISH"
	lv.add_theme_font_size_override("font_size", 12)
	lv.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	lang_row.add_child(lv)

	_save_info_lbl = Label.new()
	_save_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_save_info_lbl.add_theme_font_size_override("font_size", 10)
	_save_info_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	v.add_child(_save_info_lbl)

	var reset_btn := Button.new()
	reset_btn.text = "RESET SETTINGS TO DEFAULT"
	reset_btn.custom_minimum_size = Vector2(0, 38)
	reset_btn.add_theme_font_size_override("font_size", 11)
	UITheme.style_dash_button(reset_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 10, UITheme.DASH_GOLD)
	reset_btn.pressed.connect(func():
		SaveManager.reset_settings_to_default()
		_refresh()
	)
	v.add_child(reset_btn)

	if not OS.has_feature("mobile"):
		var quit_btn := Button.new()
		quit_btn.text = "EXIT GAME"
		quit_btn.custom_minimum_size = Vector2(0, 36)
		quit_btn.add_theme_font_size_override("font_size", 11)
		UITheme.style_dash_button(quit_btn, UITheme.DASH_CARD, Color("#2A1420"), UITheme.DASH_RED, 10, UITheme.DASH_RED)
		quit_btn.pressed.connect(func(): get_tree().quit(0))
		v.add_child(quit_btn)

	var ver := Label.new()
	ver.text = "GRAVITY FLIP 4.0  •  NEXT BUILDX"
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.add_theme_font_size_override("font_size", 10)
	ver.add_theme_color_override("font_color", Color("#64748B"))
	v.add_child(ver)

	var done_btn := Button.new()
	done_btn.text = "DONE"
	done_btn.custom_minimum_size = Vector2(0, 46)
	done_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_dash_primary_button(done_btn)
	done_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	root_v.add_child(done_btn)
	_refresh()

func _add_section_header(parent: VBoxContainer, txt: String) -> void:
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(0, 4)
	parent.add_child(pad)
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	parent.add_child(lbl)

func _make_toggle_row(parent: VBoxContainer, label_text: String, cb: Callable) -> Button:
	return _make_action_row(parent, label_text, "ON", cb)

func _make_action_row(parent: VBoxContainer, label_text: String, btn_text: String, cb: Callable) -> Button:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	row.add_child(lbl)
	var btn := Button.new()
	btn.text = btn_text
	btn.custom_minimum_size = Vector2(96, 34)
	btn.add_theme_font_size_override("font_size", 11)
	UITheme.style_dash_button(btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 9, UITheme.DASH_CYAN)
	btn.pressed.connect(cb)
	row.add_child(btn)
	return btn

func _make_slider_row(parent: VBoxContainer, label_text: String, min_v: float, max_v: float, step_v: float, initial: float, cb: Callable) -> HSlider:
	var lbl := Label.new()
	lbl.text = label_text
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	parent.add_child(lbl)
	return _make_slider_raw(parent, min_v, max_v, step_v, initial, cb)

func _make_slider_raw(parent: VBoxContainer, min_v: float, max_v: float, step_v: float, initial: float, cb: Callable) -> HSlider:
	var s := HSlider.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step_v
	s.value = initial
	s.custom_minimum_size = Vector2(0, 22)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#1B2A48")
	bg.set_corner_radius_all(4)
	bg.content_margin_top = 3
	bg.content_margin_bottom = 3
	var fg := StyleBoxFlat.new()
	fg.bg_color = UITheme.DASH_CYAN
	fg.set_corner_radius_all(4)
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
	if not bool(SaveManager.data.get("reduced_motion", false)):
		_card.modulate.a = 0.0
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_card, "modulate:a", 1.0, 0.15)

func _refresh_sens_label() -> void:
	if _sens_lbl != null:
		_sens_lbl.text = "Control Sensitivity: %.2fx" % float(SaveManager.data.get("control_sensitivity", 1.0))

func _refresh() -> void:
	_master_slider.value = float(SaveManager.data.get("master_volume", 1.0))
	_music_toggle.text = "ON" if bool(SaveManager.data["music_enabled"]) else "MUTED"
	_sfx_toggle.text = "ON" if bool(SaveManager.data["sfx_enabled"]) else "MUTED"
	_vib_toggle.text = "ON" if bool(SaveManager.data["vibration_enabled"]) else "OFF"
	_effects_btn.text = str(SaveManager.data.get("effects_quality", "high")).to_upper()
	_trail_btn.text = str(SaveManager.data.get("trail_intensity", "high")).to_upper()
	_particle_btn.text = str(SaveManager.data.get("particle_density", "high")).to_upper()
	_sens_slider.value = float(SaveManager.data.get("control_sensitivity", 1.0))
	_refresh_sens_label()
	_shake_toggle.text = "ON" if bool(SaveManager.data.get("screen_shake", true)) else "OFF"
	_motion_toggle.text = "ON" if bool(SaveManager.data.get("reduced_motion", false)) else "OFF"
	_contrast_toggle.text = "ON" if bool(SaveManager.data.get("high_contrast", false)) else "OFF"
	_text_scale_toggle.text = "LARGE" if float(SaveManager.data.get("ui_text_scale", 1.0)) > 1.04 else "NORMAL"
	_music_slider.value = float(SaveManager.data["music_volume"])
	_sfx_slider.value = float(SaveManager.data["sfx_volume"])

	var s_info := SaveManager.get_save_summary()
	_save_info_lbl.text = "Save v%d (Offline Atomic JSON)  •  %d bytes  •  %d/200 cleared  •  %d/600 stars" % [
		int(s_info["version"]), int(s_info["bytes"]), int(s_info["levels_cleared"]), int(s_info["stars"])
	]
