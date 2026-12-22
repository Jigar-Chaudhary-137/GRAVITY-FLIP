class_name SettingsMenu
extends CanvasLayer

## GRAVITY FLIP — Clean, Friendly, Big-Button Settings & Accessibility!
## Every single setting updates live game behavior and persists in SaveManager v5.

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
var _privacy_layer: CanvasLayer

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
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

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	_card.add_child(root_v)

	var title := Label.new()
	title.text = "SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(title, 26, UITheme.FUN_NAVY, true)
	root_v.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(scroll)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	scroll.add_child(v)

	_add_hdr(v, "SOUND", UITheme.FUN_BLUE_DARK)
	_master_slider = _make_slider_row(v, "Master Volume", 0.0, 1.0, 0.05, float(SaveManager.data.get("master_volume", 1.0)), func(val: float):
		SaveManager.set_audio_setting("master_volume", val)
		AudioManager.apply_settings()
	)
	_music_toggle = _make_row(v, "Music", "ON", func():
		SaveManager.set_audio_setting("music_enabled", not bool(SaveManager.data["music_enabled"]))
		AudioManager.apply_settings()
		_refresh()
	)
	_music_slider = _make_slider_row(v, "Music Volume", 0.0, 1.0, 0.05, float(SaveManager.data["music_volume"]), func(val: float):
		SaveManager.set_audio_setting("music_volume", val)
		AudioManager.apply_settings()
	)
	_sfx_toggle = _make_row(v, "Sound Effects", "ON", func():
		SaveManager.set_audio_setting("sfx_enabled", not bool(SaveManager.data["sfx_enabled"]))
		_refresh()
	)
	_sfx_slider = _make_slider_row(v, "SFX Volume", 0.0, 1.0, 0.05, float(SaveManager.data["sfx_volume"]), func(val: float):
		SaveManager.set_audio_setting("sfx_volume", val)
	)

	_add_hdr(v, "GRAPHICS & FUN", UITheme.FUN_PINK_DARK)
	_effects_btn = _make_row(v, "Effects", "HIGH", func():
		var order := ["low", "medium", "high"]
		SaveManager.set_audio_setting("effects_quality", order[(order.find(str(SaveManager.data.get("effects_quality", "high"))) + 1) % 3])
		_refresh()
	)
	_trail_btn = _make_row(v, "Trail Glow", "HIGH", func():
		var order := ["low", "medium", "high"]
		SaveManager.set_audio_setting("trail_intensity", order[(order.find(str(SaveManager.data.get("trail_intensity", "high"))) + 1) % 3])
		_refresh()
	)
	_particle_btn = _make_row(v, "Sparkles", "HIGH", func():
		var order := ["low", "medium", "high"]
		SaveManager.set_audio_setting("particle_density", order[(order.find(str(SaveManager.data.get("particle_density", "high"))) + 1) % 3])
		_refresh()
	)

	_add_hdr(v, "CONTROLS", UITheme.FUN_PURPLE_DARK)
	_sens_lbl = Label.new()
	UITheme.apply_fun_font(_sens_lbl, 14, UITheme.FUN_TEXT_SOFT, false)
	v.add_child(_sens_lbl)
	_sens_slider = _make_slider_raw(v, 0.85, 1.20, 0.05, float(SaveManager.data.get("control_sensitivity", 1.0)), func(val: float):
		SaveManager.set_audio_setting("control_sensitivity", val)
		_refresh_sens_label()
	)
	_vib_toggle = _make_row(v, "Vibration", "ON", func():
		SaveManager.set_audio_setting("vibration_enabled", not bool(SaveManager.data["vibration_enabled"]))
		_refresh()
	)
	_make_row(v, "Tutorial", "WATCH", func():
		hide()
		replay_tutorial_requested.emit()
	)

	_add_hdr(v, "COMFORT", UITheme.FUN_GREEN_DARK)
	_motion_toggle = _make_row(v, "Reduced Motion", "OFF", func():
		SaveManager.set_audio_setting("reduced_motion", not bool(SaveManager.data.get("reduced_motion", false)))
		_refresh()
	)
	_contrast_toggle = _make_row(v, "High Contrast", "OFF", func():
		SaveManager.set_audio_setting("high_contrast", not bool(SaveManager.data.get("high_contrast", false)))
		_refresh()
	)
	_shake_toggle = _make_row(v, "Screen Shake", "ON", func():
		SaveManager.set_audio_setting("screen_shake", not bool(SaveManager.data.get("screen_shake", true)))
		_refresh()
	)
	_text_scale_toggle = _make_row(v, "Big Text", "NORMAL", func():
		var cur := float(SaveManager.data.get("ui_text_scale", 1.0))
		SaveManager.set_audio_setting("ui_text_scale", 1.0 if cur > 1.04 else 1.10)
		_refresh()
	)

	_save_info_lbl = Label.new()
	_save_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_save_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.apply_fun_font(_save_info_lbl, 12, UITheme.FUN_TEXT_SOFT, false)
	v.add_child(_save_info_lbl)

	var privacy_btn := _make_row(v, "Privacy Policy", "VIEW", func():
		if _privacy_layer != null:
			_privacy_layer.show()
	)
	privacy_btn.size_flags_horizontal = Control.SIZE_SHRINK_END

	var reset_btn := Button.new()
	reset_btn.text = "RESET SETTINGS"
	reset_btn.custom_minimum_size = Vector2(0, 44)
	reset_btn.add_theme_font_size_override("font_size", 15)
	UITheme.style_toy_button(reset_btn, UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, UITheme.FUN_NAVY, 14)
	reset_btn.pressed.connect(func():
		SaveManager.reset_settings_to_default()
		_refresh()
	)
	v.add_child(reset_btn)

	if not OS.has_feature("mobile"):
		var quit_btn := Button.new()
		quit_btn.text = "EXIT GAME"
		quit_btn.custom_minimum_size = Vector2(0, 44)
		quit_btn.add_theme_font_size_override("font_size", 15)
		UITheme.style_toy_button(quit_btn, UITheme.FUN_RED, UITheme.FUN_RED_DARK, Color.WHITE, 14)
		quit_btn.pressed.connect(func(): get_tree().quit(0))
		v.add_child(quit_btn)

	var done_btn := Button.new()
	done_btn.text = "DONE!"
	done_btn.custom_minimum_size = Vector2(0, 54)
	done_btn.add_theme_font_size_override("font_size", 22)
	UITheme.style_toy_button(done_btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
	done_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	root_v.add_child(done_btn)
	_build_privacy_modal()
	_refresh()

func _build_privacy_modal() -> void:
	_privacy_layer = CanvasLayer.new()
	_privacy_layer.layer = 92
	_privacy_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_privacy_layer)
	_privacy_layer.hide()

	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.08, 0.22, 0.85)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_privacy_layer.add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	_privacy_layer.add_child(margin)

	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 24, 3, 7, 18, 18))
	margin.add_child(pc)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	pc.add_child(pv)

	var title := Label.new()
	title.text = "PRIVACY POLICY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(title, 22, UITheme.FUN_TEXT_DARK)
	pv.add_child(title)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pv.add_child(sc)

	var body := Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.text = (
		"GRAVITY FLIP — Privacy Summary\n"
		+ "Developer: NextBuildX\n"
		+ "Version: 1.0.0\n\n"
		+ "1. Offline by Design\n"
		+ "GRAVITY FLIP works completely offline. This build does NOT request Internet permission, does NOT include ads (ADS_ENABLED = false), and does NOT include analytics or crash-reporting SDKs.\n\n"
		+ "2. Local Data Storage Only\n"
		+ "Your pilot nickname, level progress, stars, coins, unlocked skins, daily/weekly progress, achievements, and settings are stored strictly on your own device in a local JSON file (gravity_flip_save.json).\n\n"
		+ "3. Data Sharing & Third Parties\n"
		+ "No personal information is transmitted to NextBuildX servers or shared with third parties in this release.\n\n"
		+ "4. Permissions\n"
		+ "Only optional device vibration (VIBRATE) is requested for gameplay feedback.\n\n"
		+ "5. Data Deletion\n"
		+ "You can delete all local game data at any time by clearing the app's storage in Android Settings or uninstalling the game.\n\n"
		+ "6. Contact\n"
		+ "Support contact will be listed on the Google Play Store page."
	)
	UITheme.apply_fun_font(body, 14, UITheme.FUN_TEXT_DARK, false)
	sc.add_child(body)

	var close_p := Button.new()
	close_p.text = "CLOSE"
	close_p.custom_minimum_size = Vector2(0, 48)
	close_p.add_theme_font_size_override("font_size", 18)
	UITheme.style_toy_button(close_p, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 16)
	close_p.pressed.connect(func(): _privacy_layer.hide())
	pv.add_child(close_p)

func _add_hdr(parent: VBoxContainer, txt: String, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = txt
	UITheme.apply_fun_font(lbl, 16, col, true)
	parent.add_child(lbl)

func _make_row(parent: VBoxContainer, label_text: String, btn_text: String, cb: Callable) -> Button:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.apply_fun_font(lbl, 16, UITheme.FUN_NAVY, false)
	row.add_child(lbl)
	var btn := Button.new()
	btn.text = btn_text
	btn.custom_minimum_size = Vector2(106, 40)
	btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_toy_button(btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 14)
	btn.pressed.connect(cb)
	row.add_child(btn)
	return btn

func _make_slider_row(parent: VBoxContainer, label_text: String, min_v: float, max_v: float, step_v: float, initial: float, cb: Callable) -> HSlider:
	var lbl := Label.new()
	lbl.text = label_text
	UITheme.apply_fun_font(lbl, 14, UITheme.FUN_TEXT_SOFT, false)
	parent.add_child(lbl)
	return _make_slider_raw(parent, min_v, max_v, step_v, initial, cb)

func _make_slider_raw(parent: VBoxContainer, min_v: float, max_v: float, step_v: float, initial: float, cb: Callable) -> HSlider:
	var s := HSlider.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step_v
	s.value = initial
	s.custom_minimum_size = Vector2(0, 26)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#DCE7F8")
	bg.set_corner_radius_all(6)
	bg.content_margin_top = 5
	bg.content_margin_bottom = 5
	var fg := StyleBoxFlat.new()
	fg.bg_color = UITheme.FUN_BLUE
	fg.set_corner_radius_all(6)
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

func _refresh_sens_label() -> void:
	if _sens_lbl != null:
		_sens_lbl.text = "Control Speed: %.2fx" % float(SaveManager.data.get("control_sensitivity", 1.0))

func _refresh() -> void:
	_master_slider.value = float(SaveManager.data.get("master_volume", 1.0))
	_set_toggle(_music_toggle, bool(SaveManager.data["music_enabled"]), "ON", "OFF")
	_set_toggle(_sfx_toggle, bool(SaveManager.data["sfx_enabled"]), "ON", "OFF")
	_set_toggle(_vib_toggle, bool(SaveManager.data["vibration_enabled"]), "ON", "OFF")
	_effects_btn.text = str(SaveManager.data.get("effects_quality", "high")).to_upper()
	_trail_btn.text = str(SaveManager.data.get("trail_intensity", "high")).to_upper()
	_particle_btn.text = str(SaveManager.data.get("particle_density", "high")).to_upper()
	_sens_slider.value = float(SaveManager.data.get("control_sensitivity", 1.0))
	_refresh_sens_label()
	_set_toggle(_shake_toggle, bool(SaveManager.data.get("screen_shake", true)), "ON", "OFF")
	_set_toggle(_motion_toggle, bool(SaveManager.data.get("reduced_motion", false)), "ON", "OFF")
	_set_toggle(_contrast_toggle, bool(SaveManager.data.get("high_contrast", false)), "ON", "OFF")
	_set_toggle(_text_scale_toggle, float(SaveManager.data.get("ui_text_scale", 1.0)) > 1.04, "BIG", "NORMAL")
	_music_slider.value = float(SaveManager.data["music_volume"])
	_sfx_slider.value = float(SaveManager.data["sfx_volume"])

	var s_info := SaveManager.get_save_summary()
	_save_info_lbl.text = "Save v%d  •  %d/200 Levels  •  %d/600 Stars  •  NextBuildX" % [
		int(s_info["version"]), int(s_info["levels_cleared"]), int(s_info["stars"])
	]

func _set_toggle(btn: Button, on: bool, on_txt: String, off_txt: String) -> void:
	btn.text = on_txt if on else off_txt
	if on:
		UITheme.style_toy_button(btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 14)
	else:
		UITheme.style_toy_button(btn, Color("#CBD5E1"), Color("#94A3B8"), Color("#1E293B"), 14)
