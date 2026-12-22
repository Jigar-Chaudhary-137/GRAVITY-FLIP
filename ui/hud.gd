class_name GameHUD
extends CanvasLayer

## GRAVITY FLIP — Big, Clear, Playful Kid-Friendly Gameplay HUD!
## Kept safely inside the ceiling rail band so the gameplay corridor stays 100% open.

signal pause_pressed

var _level_label: Label
var _world_label: Label
var _star_icons: Array[StarIcon] = []
var _coin_label: Label
var _progress_fill: ColorRect
var _progress_knob: ColorRect
var _progress_track: Control
var _pause_btn: Button
var _coin_pill: PanelContainer
var _powerup_bar: HBoxContainer
var _shield_badge: PanelContainer
var _shield_fill: ColorRect
var _shield_lbl: Label
var _magnet_badge: PanelContainer
var _magnet_fill: ColorRect
var _magnet_lbl: Label
var _warp_badge: PanelContainer
var _warp_fill: ColorRect
var _warp_lbl: Label

func _ready() -> void:
	layer = 20
	_build_ui()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var safe_y := UITheme.get_safe_top_offset() * 0.45
	var bar := Control.new()
	bar.position = Vector2(14, 12 + safe_y)
	bar.size = Vector2(512, 62)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar)

	# Big friendly chunky PAUSE button
	_pause_btn = Button.new()
	_pause_btn.text = "II"
	_pause_btn.position = Vector2(0, 4)
	_pause_btn.size = Vector2(52, 52)
	_pause_btn.add_theme_font_size_override("font_size", 22)
	UITheme.style_toy_button(_pause_btn, UITheme.FUN_WHITE, Color("#CBD8F5"), UITheme.FUN_NAVY, 16)
	_pause_btn.pressed.connect(func(): pause_pressed.emit())
	bar.add_child(_pause_btn)

	# Big clear Level badge
	_level_label = Label.new()
	_level_label.text = "LVL 1"
	_level_label.position = Vector2(62, 6)
	_level_label.size = Vector2(130, 28)
	UITheme.apply_fun_font(_level_label, 22, Color.WHITE, true, UITheme.FUN_NAVY, 5)
	bar.add_child(_level_label)

	_world_label = Label.new()
	_world_label.text = "NEON CITY"
	_world_label.position = Vector2(62, 32)
	_world_label.size = Vector2(140, 20)
	UITheme.apply_fun_font(_world_label, 12, Color("#E0F2FE"), true, UITheme.FUN_NAVY, 3)
	bar.add_child(_world_label)

	# 3 Big Energy Star slots
	var stars_box := HBoxContainer.new()
	stars_box.position = Vector2(204, 10)
	stars_box.size = Vector2(140, 42)
	stars_box.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_box.add_theme_constant_override("separation", 6)
	stars_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(stars_box)

	for _i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(38, 38)
		si.filled = false
		stars_box.add_child(si)
		_star_icons.append(si)

	# Sunshine Coin Counter Pill
	_coin_pill = PanelContainer.new()
	_coin_pill.position = Vector2(394, 7)
	_coin_pill.size = Vector2(118, 46)
	_coin_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coin_pill.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, 23, 2, 5, 10, 4))
	bar.add_child(_coin_pill)

	var coin_row := HBoxContainer.new()
	coin_row.alignment = BoxContainer.ALIGNMENT_CENTER
	coin_row.add_theme_constant_override("separation", 6)
	coin_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coin_pill.add_child(coin_row)

	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(24, 24)
	coin_row.add_child(ci)

	_coin_label = Label.new()
	_coin_label.text = "0"
	UITheme.apply_fun_font(_coin_label, 21, UITheme.FUN_NAVY, true)
	coin_row.add_child(_coin_label)

	# Chunky Readable Progress Bar
	var track_bg := Panel.new()
	track_bg.position = Vector2(22, 82)
	track_bg.size = Vector2(496, 16)
	track_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(0.11, 0.14, 0.32, 0.85)
	ts.border_color = Color.WHITE
	ts.set_border_width_all(2)
	ts.set_corner_radius_all(8)
	track_bg.add_theme_stylebox_override("panel", ts)
	root.add_child(track_bg)
	_progress_track = track_bg

	_progress_fill = ColorRect.new()
	_progress_fill.color = UITheme.FUN_GREEN
	_progress_fill.position = Vector2(3, 3)
	_progress_fill.size = Vector2(0, 10)
	_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track_bg.add_child(_progress_fill)

	_progress_knob = ColorRect.new()
	_progress_knob.color = UITheme.FUN_YELLOW
	_progress_knob.position = Vector2(-2, -1)
	_progress_knob.size = Vector2(12, 18)
	_progress_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track_bg.add_child(_progress_knob)

	# Clear Power-Up Timer Pills
	_powerup_bar = HBoxContainer.new()
	_powerup_bar.position = Vector2(18, 124)
	_powerup_bar.size = Vector2(504, 34)
	_powerup_bar.add_theme_constant_override("separation", 8)
	_powerup_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_powerup_bar)

	var sh := _make_power_badge("SHIELD", UITheme.FUN_BLUE)
	_shield_badge = sh["panel"]
	_shield_fill = sh["fill"]
	_shield_lbl = sh["lbl"]
	_powerup_bar.add_child(_shield_badge)
	_shield_badge.visible = false

	var mag := _make_power_badge("MAGNET", UITheme.FUN_PINK)
	_magnet_badge = mag["panel"]
	_magnet_fill = mag["fill"]
	_magnet_lbl = mag["lbl"]
	_powerup_bar.add_child(_magnet_badge)
	_magnet_badge.visible = false

	var wrp := _make_power_badge("WARP", UITheme.FUN_PURPLE)
	_warp_badge = wrp["panel"]
	_warp_fill = wrp["fill"]
	_warp_lbl = wrp["lbl"]
	_powerup_bar.add_child(_warp_badge)
	_warp_badge.visible = false

func _make_power_badge(title_text: String, accent: Color) -> Dictionary:
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color.WHITE, accent, 16, 2, 4, 10, 3))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(hb)

	var lbl := Label.new()
	lbl.text = title_text
	UITheme.apply_fun_font(lbl, 12, UITheme.FUN_NAVY, true)
	hb.add_child(lbl)

	var track := ColorRect.new()
	track.custom_minimum_size = Vector2(46, 8)
	track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	track.color = Color("#DCE7F8")
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(track)

	var fill := ColorRect.new()
	fill.size = Vector2(46, 8)
	fill.color = accent
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(fill)

	var t_lbl := Label.new()
	t_lbl.text = "5s"
	UITheme.apply_fun_font(t_lbl, 13, accent.darkened(0.25), true)
	hb.add_child(t_lbl)
	return {"panel": pc, "fill": fill, "lbl": t_lbl}

func set_powerup_status(shield_rem: float, shield_max: float, magnet_rem: float, magnet_max: float, warp_rem: float, warp_max: float) -> void:
	if _shield_badge != null:
		var sh_on := shield_rem > 0.0
		_shield_badge.visible = sh_on
		if sh_on and _shield_fill != null:
			_shield_fill.size.x = 46.0 * clampf(shield_rem / maxf(0.1, shield_max), 0.0, 1.0)
			_shield_lbl.text = "%ds" % clampi(int(ceil(shield_rem)), 1, maxi(1, int(ceil(shield_max))))
			_shield_fill.color = UITheme.FUN_YELLOW if shield_rem <= 1.25 else UITheme.FUN_BLUE
	if _magnet_badge != null:
		var mag_on := magnet_rem > 0.0
		_magnet_badge.visible = mag_on
		if mag_on and _magnet_fill != null:
			_magnet_fill.size.x = 46.0 * clampf(magnet_rem / maxf(0.1, magnet_max), 0.0, 1.0)
			_magnet_lbl.text = "%.1fs" % magnet_rem
	if _warp_badge != null:
		var wrp_on := warp_rem > 0.0
		_warp_badge.visible = wrp_on
		if wrp_on and _warp_fill != null:
			_warp_fill.size.x = 46.0 * clampf(warp_rem / maxf(0.1, warp_max), 0.0, 1.0)
			_warp_lbl.text = "%.1fs" % warp_rem

func setup_level(level_num: int, theme: Dictionary = {}, label_override: String = "", sub_override: String = "") -> void:
	var th := theme if not theme.is_empty() else WorldThemes.get_theme(level_num)
	_level_label.text = label_override if not label_override.is_empty() else ("LVL %d" % level_num)
	if _world_label != null:
		_world_label.text = sub_override if not sub_override.is_empty() else str(th["title"])
	_progress_fill.color = UITheme.FUN_GREEN
	_coin_label.text = "0"
	for si in _star_icons:
		si.filled = false
	set_progress(0.0)

func set_star_collected(idx: int) -> void:
	if idx >= 0 and idx < _star_icons.size():
		_star_icons[idx].pop_fill()

func set_coins(amount: int) -> void:
	_coin_label.text = str(amount)
	_coin_pill.pivot_offset = _coin_pill.size * 0.5
	var tw := create_tween()
	tw.tween_property(_coin_pill, "scale", Vector2(1.14, 1.14), 0.08)
	tw.tween_property(_coin_pill, "scale", Vector2.ONE, 0.14)

func is_point_in_pause_button(screen_pos: Vector2) -> bool:
	if _pause_btn == null:
		return false
	return _pause_btn.get_global_rect().grow(10.0).has_point(screen_pos)

func set_progress(p: float) -> void:
	var ratio := clampf(p, 0.0, 1.0)
	var max_w := _progress_track.size.x - 6.0
	var fw := max_w * ratio
	_progress_fill.size.x = fw
	_progress_knob.position.x = fw - 2.0
