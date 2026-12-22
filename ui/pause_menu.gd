class_name PauseMenu
extends CanvasLayer

## Clean neon Pause overlay with Resume, Restart, Main Menu, and quick audio toggles.

signal resume_requested
signal restart_requested
signal menu_requested

var _card: PanelContainer
var _music_btn: Button
var _sfx_btn: Button

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.10, 0.72)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(390, 440)
	var style := UITheme.make_panel_style(Color(0.055, 0.085, 0.22, 0.96), Color(0.0, 0.88, 1.0, 0.6), 28, 2, 0.6)
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 30
	style.content_margin_bottom = 30
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_card.add_child(v)

	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(title, 34, Color.WHITE)
	v.add_child(title)

	var sub := Label.new()
	sub.text = "TAKE A BREATHER"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(sub, 15, UITheme.CYAN_SOFT, true)
	v.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	v.add_child(spacer)

	var resume_btn := Button.new()
	resume_btn.text = "RESUME"
	resume_btn.custom_minimum_size = Vector2(0, 58)
	resume_btn.add_theme_font_size_override("font_size", 24)
	resume_btn.add_theme_font_override("font", UITheme.get_font_extrabold())
	UITheme.apply_hero_play_button(resume_btn)
	resume_btn.pressed.connect(func(): resume_requested.emit())
	v.add_child(resume_btn)

	var restart_btn := Button.new()
	restart_btn.text = "RESTART"
	restart_btn.custom_minimum_size = Vector2(0, 52)
	restart_btn.add_theme_font_size_override("font_size", 20)
	restart_btn.add_theme_font_override("font", UITheme.get_font_extrabold())
	UITheme.apply_primary_button(restart_btn, UITheme.PURPLE)
	restart_btn.pressed.connect(func(): restart_requested.emit())
	v.add_child(restart_btn)

	var menu_btn := Button.new()
	menu_btn.text = "MAIN MENU"
	menu_btn.custom_minimum_size = Vector2(0, 50)
	menu_btn.add_theme_font_size_override("font_size", 18)
	menu_btn.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.apply_secondary_button(menu_btn)
	menu_btn.pressed.connect(func(): menu_requested.emit())
	v.add_child(menu_btn)

	var audio_row := HBoxContainer.new()
	audio_row.add_theme_constant_override("separation", 12)
	v.add_child(audio_row)

	_music_btn = Button.new()
	_music_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_music_btn.custom_minimum_size = Vector2(0, 46)
	_music_btn.add_theme_font_size_override("font_size", 14)
	UITheme.apply_secondary_button(_music_btn, UITheme.CYAN)
	_music_btn.pressed.connect(_toggle_music)
	audio_row.add_child(_music_btn)

	_sfx_btn = Button.new()
	_sfx_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sfx_btn.custom_minimum_size = Vector2(0, 46)
	_sfx_btn.add_theme_font_size_override("font_size", 14)
	UITheme.apply_secondary_button(_sfx_btn, UITheme.CYAN)
	_sfx_btn.pressed.connect(_toggle_sfx)
	audio_row.add_child(_sfx_btn)

	_refresh_audio_labels()

func open_menu() -> void:
	_refresh_audio_labels()
	show()
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.88, 0.88)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _toggle_music() -> void:
	SaveManager.set_audio_setting("music_enabled", not bool(SaveManager.data["music_enabled"]))
	AudioManager.apply_settings()
	_refresh_audio_labels()

func _toggle_sfx() -> void:
	SaveManager.set_audio_setting("sfx_enabled", not bool(SaveManager.data["sfx_enabled"]))
	_refresh_audio_labels()

func _refresh_audio_labels() -> void:
	if _music_btn != null:
		_music_btn.text = "MUSIC: ON" if bool(SaveManager.data["music_enabled"]) else "MUSIC: OFF"
	if _sfx_btn != null:
		_sfx_btn.text = "SFX: ON" if bool(SaveManager.data["sfx_enabled"]) else "SFX: OFF"
