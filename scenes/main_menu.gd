extends Control

## Showstopper Main Menu for GRAVITY FLIP (Next BuildX).
## Features live parallax Neon City, animated mascot robot showcase,
## prominent PLAY button, LEVELS, ROBOT SKINS, SETTINGS, and coin/star counters.

const SKINS_SCENE := preload("res://ui/skins_menu.tscn")
const SETTINGS_SCENE := preload("res://ui/settings_menu.tscn")
const DAILY_SCENE := preload("res://ui/daily_menu.tscn")
const ACHIEVEMENTS_SCENE := preload("res://ui/achievements_menu.tscn")
const STATS_SCENE := preload("res://ui/stats_menu.tscn")
const HOWTO_SCENE := preload("res://ui/how_to_play_menu.tscn")

var _coin_lbl: Label
var _star_lbl: Label
var _robot: RobotVisual
var _skins_menu: SkinsMenu
var _settings_menu: SettingsMenu
var _daily_menu: DailyMenu
var _achievements_menu: AchievementsMenu
var _stats_menu: StatsMenu
var _howto_menu: HowToPlayMenu
var _daily_btn: Button
var _daily_dot: ColorRect
var _ach_btn: Button
var _play_btn: Button
var _time: float = 0.0

func _ready() -> void:
	_build_ui()
	_refresh_counters()
	SaveManager.data_changed.connect(_refresh_counters)

func _build_ui() -> void:
	# Live parallax Neon City background
	var bg := NeonBackground.new()
	bg.auto_scroll_speed = 62.0
	add_child(bg)

	# Decorative bottom/top energy rail accents matching gameplay aesthetic
	var rails := _MenuRails.new()
	rails.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rails.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rails)

	# Top status bar: total stars (left) + total coins (right)
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(22, 26 + UITheme.get_safe_top_offset() * 0.5)
	top_bar.size = Vector2(496, 44)
	add_child(top_bar)

	var star_pill := _make_status_pill(Color(0.0, 0.88, 1.0, 0.45))
	top_bar.add_child(star_pill)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 6)
	star_pill.add_child(srow)
	var si := StarIcon.new()
	si.custom_minimum_size = Vector2(22, 22)
	si.filled = true
	srow.add_child(si)
	_star_lbl = Label.new()
	_star_lbl.text = "0/150"
	_star_lbl.add_theme_font_size_override("font_size", 16)
	_star_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	srow.add_child(_star_lbl)

	var flex := Control.new()
	flex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(flex)

	var coin_pill := _make_status_pill(Color(1.0, 0.82, 0.30, 0.52))
	top_bar.add_child(coin_pill)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 6)
	coin_pill.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(22, 22)
	crow.add_child(ci)
	_coin_lbl = Label.new()
	_coin_lbl.text = "0"
	_coin_lbl.add_theme_font_size_override("font_size", 16)
	_coin_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	crow.add_child(_coin_lbl)

	# Title logo block
	var studio_lbl := Label.new()
	studio_lbl.text = "NEXT BUILDX"
	studio_lbl.position = Vector2(0, 108)
	studio_lbl.size = Vector2(540, 26)
	studio_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio_lbl.add_theme_font_size_override("font_size", 14)
	studio_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	add_child(studio_lbl)

	var title_shadow := Label.new()
	title_shadow.text = "GRAVITY"
	title_shadow.position = Vector2(0, 134)
	title_shadow.size = Vector2(540, 74)
	title_shadow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_shadow.add_theme_font_size_override("font_size", 64)
	title_shadow.add_theme_color_override("font_color", Color(0.0, 0.88, 1.0, 0.25))
	add_child(title_shadow)

	var title_top := Label.new()
	title_top.text = "GRAVITY"
	title_top.position = Vector2(0, 130)
	title_top.size = Vector2(540, 74)
	title_top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_top.add_theme_font_size_override("font_size", 64)
	title_top.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	add_child(title_top)

	var title_bot := Label.new()
	title_bot.text = "FLIP"
	title_bot.position = Vector2(0, 192)
	title_bot.size = Vector2(540, 76)
	title_bot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_bot.add_theme_font_size_override("font_size", 66)
	title_bot.add_theme_color_override("font_color", UITheme.CYAN)
	add_child(title_bot)

	var tagline := Label.new()
	tagline.text = "CONTROL THE FALL. MASTER THE FLIP."
	tagline.position = Vector2(0, 272)
	tagline.size = Vector2(540, 28)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 13)
	tagline.add_theme_color_override("font_color", Color("#b4cbf2"))
	add_child(tagline)

	# Hero Robot Mascot Showcase Stage
	var stage := Control.new()
	stage.position = Vector2(270, 396)
	add_child(stage)

	var halo := _RobotHalo.new()
	halo.position = Vector2(-104, -104)
	halo.size = Vector2(208, 208)
	stage.add_child(halo)

	_robot = RobotVisual.new()
	_robot.scale = Vector2(2.45, 2.45)
	_robot.set_skin(SaveManager.get_selected_skin())
	_robot.set_state(RobotVisual.AnimState.IDLE)
	stage.add_child(_robot)

	# Primary Navigation Buttons (All 7 GRAVITY FLIP 2.0 sections)
	var btn_box := VBoxContainer.new()
	btn_box.position = Vector2(62, 514)
	btn_box.size = Vector2(416, 360)
	btn_box.add_theme_constant_override("separation", 12)
	add_child(btn_box)

	_play_btn = Button.new()
	_play_btn.text = "PLAY"
	_play_btn.custom_minimum_size = Vector2(0, 72)
	_play_btn.add_theme_font_size_override("font_size", 30)
	UITheme.apply_hero_play_button(_play_btn)
	_play_btn.pressed.connect(func():
		var target := int(SaveManager.data["unlocked_level"])
		GameManager.start_level(target)
	)
	btn_box.add_child(_play_btn)

	var row_top := HBoxContainer.new()
	row_top.add_theme_constant_override("separation", 12)
	btn_box.add_child(row_top)

	var levels_btn := Button.new()
	levels_btn.text = "LEVEL SELECT"
	levels_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_btn.custom_minimum_size = Vector2(0, 50)
	levels_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_primary_button(levels_btn, UITheme.PURPLE)
	levels_btn.pressed.connect(func(): GameManager.go_to_level_select())
	row_top.add_child(levels_btn)

	var howto_btn := Button.new()
	howto_btn.text = "HOW TO PLAY"
	howto_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	howto_btn.custom_minimum_size = Vector2(0, 50)
	howto_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_primary_button(howto_btn, UITheme.CYAN)
	howto_btn.pressed.connect(func(): _howto_menu.open_menu())
	row_top.add_child(howto_btn)

	var row_a := HBoxContainer.new()
	row_a.add_theme_constant_override("separation", 12)
	btn_box.add_child(row_a)

	_daily_btn = Button.new()
	_daily_btn.text = "DAILY"
	_daily_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_daily_btn.custom_minimum_size = Vector2(0, 48)
	_daily_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_secondary_button(_daily_btn, UITheme.GOLD_BRIGHT)
	_daily_btn.pressed.connect(func(): _daily_menu.open_menu())
	row_a.add_child(_daily_btn)

	_daily_dot = ColorRect.new()
	_daily_dot.color = UITheme.GOLD_BRIGHT
	_daily_dot.size = Vector2(10, 10)
	_daily_dot.position = Vector2(182, 8)
	_daily_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_daily_dot.visible = false
	_daily_btn.add_child(_daily_dot)

	_ach_btn = Button.new()
	_ach_btn.text = "ACHIEVEMENTS"
	_ach_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_btn.custom_minimum_size = Vector2(0, 48)
	_ach_btn.add_theme_font_size_override("font_size", 14)
	UITheme.apply_secondary_button(_ach_btn, UITheme.CYAN)
	_ach_btn.pressed.connect(func(): _achievements_menu.open_menu())
	row_a.add_child(_ach_btn)

	var row_b := HBoxContainer.new()
	row_b.add_theme_constant_override("separation", 12)
	btn_box.add_child(row_b)

	var skins_btn := Button.new()
	skins_btn.text = "SKIN SHOP (12)"
	skins_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skins_btn.custom_minimum_size = Vector2(0, 48)
	skins_btn.add_theme_font_size_override("font_size", 14)
	UITheme.apply_secondary_button(skins_btn, Color("#ff5ec4"))
	skins_btn.pressed.connect(func(): _skins_menu.open_menu())
	row_b.add_child(skins_btn)

	var stats_btn := Button.new()
	stats_btn.text = "STATISTICS"
	stats_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_btn.custom_minimum_size = Vector2(0, 48)
	stats_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_secondary_button(stats_btn, Color("#c084fc"))
	stats_btn.pressed.connect(func(): _stats_menu.open_menu())
	row_b.add_child(stats_btn)

	var settings_btn := Button.new()
	settings_btn.text = "SETTINGS"
	settings_btn.custom_minimum_size = Vector2(0, 46)
	settings_btn.add_theme_font_size_override("font_size", 15)
	UITheme.apply_secondary_button(settings_btn, Color("#8ea3cc"))
	settings_btn.pressed.connect(func(): _settings_menu.open_menu())
	btn_box.add_child(settings_btn)

	# Bottom footer badge
	var footer := Label.new()
	footer.text = "5 WORLDS  •  50 LEVELS  •  12 SKINS  •  OFFLINE"
	footer.position = Vector2(0, 902)
	footer.size = Vector2(540, 28)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	add_child(footer)

	# Modals
	_skins_menu = SKINS_SCENE.instantiate()
	add_child(_skins_menu)
	_skins_menu.skin_changed.connect(func(sid: String): _robot.set_skin(sid))

	_settings_menu = SETTINGS_SCENE.instantiate()
	add_child(_settings_menu)

	_daily_menu = DAILY_SCENE.instantiate()
	add_child(_daily_menu)
	_daily_menu.reward_claimed.connect(func(_amt: int): _refresh_counters())

	_achievements_menu = ACHIEVEMENTS_SCENE.instantiate()
	add_child(_achievements_menu)
	_achievements_menu.closed.connect(_refresh_counters)

	_stats_menu = STATS_SCENE.instantiate()
	add_child(_stats_menu)

	_howto_menu = HOWTO_SCENE.instantiate()
	add_child(_howto_menu)
	_howto_menu.start_playing_requested.connect(func():
		var target := int(SaveManager.data["unlocked_level"])
		GameManager.start_level(target)
	)

func _process(delta: float) -> void:
	_time += delta
	if _play_btn != null and not _play_btn.is_hovered():
		_play_btn.pivot_offset = _play_btn.size * 0.5
		var pulse := 1.0 + 0.018 * sin(_time * 3.0)
		_play_btn.scale = _play_btn.scale.lerp(Vector2(pulse, pulse), delta * 8.0)

func _make_status_pill(border_col: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	var s := UITheme.make_panel_style(Color(0.05, 0.08, 0.22, 0.88), border_col, 22, 2, 0.25)
	s.content_margin_left = 12
	s.content_margin_right = 14
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	pc.add_theme_stylebox_override("panel", s)
	return pc

func _refresh_counters() -> void:
	if _coin_lbl != null:
		_coin_lbl.text = str(SaveManager.get_total_coins())
	if _star_lbl != null:
		_star_lbl.text = "%d/150" % SaveManager.get_total_stars()
	if _ach_btn != null:
		var u := AchievementManager.get_unlocked_count()
		var t := AchievementManager.get_all_definitions().size()
		_ach_btn.text = "BADGES (%d/%d)" % [u, t]
	if _daily_dot != null:
		var ds := DailyManager.get_status()
		_daily_dot.visible = bool(ds["completed"]) and not bool(ds["claimed"])

class _MenuRails extends Control:
	func _draw() -> void:
		draw_line(Vector2(0, 876), Vector2(540, 876), Color(0.65, 0.35, 1.0, 0.35), 2.5)
		draw_rect(Rect2(0, 876, 540, 84), Color(0.03, 0.045, 0.14, 0.65))

class _RobotHalo extends Control:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var r := 82.0 + sin(_t * 2.5) * 4.0
		draw_circle(c, r, Color(0.0, 0.85, 1.0, 0.07))
		draw_circle(c, r * 0.72, Color(0.65, 0.32, 1.0, 0.09))
		draw_arc(c, 88.0, _t * 0.7, _t * 0.7 + 1.8, 24, Color(0.0, 0.9, 1.0, 0.35), 2.0, true)
		draw_arc(c, 88.0, _t * 0.7 + PI, _t * 0.7 + PI + 1.8, 24, Color(0.7, 0.4, 1.0, 0.35), 2.0, true)
		draw_arc(c, 72.0, -_t * 1.1, -_t * 1.1 + 1.2, 20, Color(1.0, 0.84, 0.32, 0.25), 1.5, true)
