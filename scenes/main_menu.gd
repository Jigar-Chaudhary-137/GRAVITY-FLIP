extends Control

## Commercial-grade Main Menu for GRAVITY FLIP 3.0 (Next BuildX).
## Clean neon midnight layout: Logo + coin/settings bar, large animated equipped-skin
## mascot stage, hero PLAY button, 2-column primary grid, and compact secondary footer.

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
var _credits_layer: CanvasLayer
var _daily_btn: Button
var _daily_dot: ColorRect
var _ach_btn: Button
var _play_btn: Button
var _skin_lbl: Label
var _time: float = 0.0

func _ready() -> void:
	_build_ui()
	_refresh_counters()
	SaveManager.data_changed.connect(_refresh_counters)

func _build_ui() -> void:
	var bg := NeonBackground.new()
	bg.auto_scroll_speed = 54.0
	add_child(bg)

	var grid_fx := _MenuGridFX.new()
	grid_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grid_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grid_fx)

	# Top Bar: Stars (left) + Coins + Settings icon (right)
	var safe_y := UITheme.get_safe_top_offset() * 0.5
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(20, 22 + safe_y)
	top_bar.size = Vector2(500, 44)
	top_bar.add_theme_constant_override("separation", 8)
	add_child(top_bar)

	var star_pill := _make_status_pill(Color(0.0, 0.90, 1.0, 0.45))
	top_bar.add_child(star_pill)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 5)
	star_pill.add_child(srow)
	var si := StarIcon.new()
	si.custom_minimum_size = Vector2(20, 20)
	si.filled = true
	srow.add_child(si)
	_star_lbl = Label.new()
	_star_lbl.text = "0/600"
	_star_lbl.add_theme_font_size_override("font_size", 14)
	_star_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	srow.add_child(_star_lbl)

	var flex := Control.new()
	flex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(flex)

	var coin_pill := _make_status_pill(Color(1.0, 0.82, 0.30, 0.55))
	top_bar.add_child(coin_pill)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 5)
	coin_pill.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(20, 20)
	crow.add_child(ci)
	_coin_lbl = Label.new()
	_coin_lbl.text = "0"
	_coin_lbl.add_theme_font_size_override("font_size", 15)
	_coin_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	crow.add_child(_coin_lbl)

	var gear_btn := Button.new()
	gear_btn.text = "SET"
	gear_btn.custom_minimum_size = Vector2(54, 42)
	gear_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_icon_button(gear_btn, UITheme.CYAN)
	gear_btn.pressed.connect(func(): _settings_menu.open_menu())
	top_bar.add_child(gear_btn)

	# Brand Logo Header
	var studio_lbl := Label.new()
	studio_lbl.text = "NEXT BUILDX  •  EDITION 3.0"
	studio_lbl.position = Vector2(0, 88 + safe_y)
	studio_lbl.size = Vector2(540, 22)
	studio_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio_lbl.add_theme_font_size_override("font_size", 12)
	studio_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	add_child(studio_lbl)

	var title_top := Label.new()
	title_top.text = "GRAVITY"
	title_top.position = Vector2(0, 110 + safe_y)
	title_top.size = Vector2(540, 68)
	title_top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_top.add_theme_font_size_override("font_size", 60)
	title_top.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	add_child(title_top)

	var title_bot := Label.new()
	title_bot.text = "FLIP"
	title_bot.position = Vector2(0, 166 + safe_y)
	title_bot.size = Vector2(540, 72)
	title_bot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_bot.add_theme_font_size_override("font_size", 62)
	title_bot.add_theme_color_override("font_color", UITheme.CYAN)
	add_child(title_bot)

	var tagline := Label.new()
	tagline.text = "CONTROL THE FALL. MASTER THE FLIP."
	tagline.position = Vector2(0, 238 + safe_y)
	tagline.size = Vector2(540, 24)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 12)
	tagline.add_theme_color_override("font_color", Color("#b4cbf2"))
	add_child(tagline)

	# Large Hero Mascot Showcase Stage
	var stage := Control.new()
	stage.position = Vector2(270, 366 + safe_y)
	add_child(stage)

	var halo := _RobotHalo.new()
	halo.position = Vector2(-106, -106)
	halo.size = Vector2(212, 212)
	stage.add_child(halo)

	_robot = RobotVisual.new()
	_robot.scale = Vector2(2.45, 2.45)
	_robot.set_skin(SaveManager.get_selected_skin())
	_robot.set_state(RobotVisual.AnimState.IDLE)
	stage.add_child(_robot)

	_skin_lbl = Label.new()
	_skin_lbl.position = Vector2(0, 456 + safe_y)
	_skin_lbl.size = Vector2(540, 20)
	_skin_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skin_lbl.add_theme_font_size_override("font_size", 11)
	_skin_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	add_child(_skin_lbl)

	# Clean Primary Actions Block
	var btn_box := VBoxContainer.new()
	btn_box.position = Vector2(46, 488 + safe_y)
	btn_box.size = Vector2(448, 360)
	btn_box.add_theme_constant_override("separation", 11)
	add_child(btn_box)

	_play_btn = Button.new()
	_play_btn.text = "PLAY"
	_play_btn.custom_minimum_size = Vector2(0, 68)
	_play_btn.add_theme_font_size_override("font_size", 28)
	UITheme.apply_hero_play_button(_play_btn)
	_play_btn.pressed.connect(func():
		var target := int(SaveManager.data["unlocked_level"])
		GameManager.start_level(target)
	)
	btn_box.add_child(_play_btn)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 10)
	btn_box.add_child(row1)

	var worlds_btn := Button.new()
	worlds_btn.text = "WORLD SELECT (20)"
	worlds_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	worlds_btn.custom_minimum_size = Vector2(0, 50)
	worlds_btn.add_theme_font_size_override("font_size", 14)
	UITheme.apply_primary_button(worlds_btn, UITheme.PURPLE)
	worlds_btn.pressed.connect(func(): GameManager.go_to_level_select())
	row1.add_child(worlds_btn)

	var skins_btn := Button.new()
	skins_btn.text = "SKIN COLLECTION (50)"
	skins_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skins_btn.custom_minimum_size = Vector2(0, 50)
	skins_btn.add_theme_font_size_override("font_size", 13)
	UITheme.apply_primary_button(skins_btn, Color("#ec4899"))
	skins_btn.pressed.connect(func(): _skins_menu.open_menu())
	row1.add_child(skins_btn)

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	btn_box.add_child(row2)

	_daily_btn = Button.new()
	_daily_btn.text = "DAILY CHALLENGE"
	_daily_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_daily_btn.custom_minimum_size = Vector2(0, 48)
	_daily_btn.add_theme_font_size_override("font_size", 13)
	UITheme.apply_secondary_button(_daily_btn, UITheme.GOLD_BRIGHT)
	_daily_btn.pressed.connect(func(): _daily_menu.open_menu())
	row2.add_child(_daily_btn)

	_daily_dot = ColorRect.new()
	_daily_dot.color = UITheme.GOLD_BRIGHT
	_daily_dot.size = Vector2(9, 9)
	_daily_dot.position = Vector2(202, 7)
	_daily_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_daily_dot.visible = false
	_daily_btn.add_child(_daily_dot)

	_ach_btn = Button.new()
	_ach_btn.text = "ACHIEVEMENTS"
	_ach_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_btn.custom_minimum_size = Vector2(0, 48)
	_ach_btn.add_theme_font_size_override("font_size", 13)
	UITheme.apply_secondary_button(_ach_btn, UITheme.CYAN)
	_ach_btn.pressed.connect(func(): _achievements_menu.open_menu())
	row2.add_child(_ach_btn)

	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 10)
	btn_box.add_child(row3)

	var howto_btn := Button.new()
	howto_btn.text = "HOW TO PLAY"
	howto_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	howto_btn.custom_minimum_size = Vector2(0, 46)
	howto_btn.add_theme_font_size_override("font_size", 13)
	UITheme.apply_secondary_button(howto_btn, Color("#2dd4bf"))
	howto_btn.pressed.connect(func(): _howto_menu.open_menu())
	row3.add_child(howto_btn)

	var stats_btn := Button.new()
	stats_btn.text = "STATISTICS"
	stats_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_btn.custom_minimum_size = Vector2(0, 46)
	stats_btn.add_theme_font_size_override("font_size", 13)
	UITheme.apply_secondary_button(stats_btn, Color("#c084fc"))
	stats_btn.pressed.connect(func(): _stats_menu.open_menu())
	row3.add_child(stats_btn)

	# Secondary slim row: Settings / Credits / Exit
	var sec_row := HBoxContainer.new()
	sec_row.add_theme_constant_override("separation", 8)
	btn_box.add_child(sec_row)

	var s_btn := Button.new()
	s_btn.text = "SETTINGS"
	s_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_btn.custom_minimum_size = Vector2(0, 40)
	s_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_secondary_button(s_btn, Color("#8ea3cc"))
	s_btn.pressed.connect(func(): _settings_menu.open_menu())
	sec_row.add_child(s_btn)

	var cred_btn := Button.new()
	cred_btn.text = "CREDITS"
	cred_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cred_btn.custom_minimum_size = Vector2(0, 40)
	cred_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_secondary_button(cred_btn, Color("#8ea3cc"))
	cred_btn.pressed.connect(func(): _credits_layer.show())
	sec_row.add_child(cred_btn)

	var exit_btn := Button.new()
	exit_btn.text = "EXIT"
	exit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exit_btn.custom_minimum_size = Vector2(0, 40)
	exit_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_secondary_button(exit_btn, Color("#ff4d79"))
	exit_btn.pressed.connect(func(): get_tree().quit(0))
	sec_row.add_child(exit_btn)

	# Clean bottom footer
	var footer := Label.new()
	footer.text = "20 WORLDS  •  200 LEVELS  •  50 SKINS  •  OFFLINE"
	footer.position = Vector2(0, 902)
	footer.size = Vector2(540, 26)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	add_child(footer)

	# Modals
	_skins_menu = SKINS_SCENE.instantiate()
	add_child(_skins_menu)
	_skins_menu.skin_changed.connect(func(sid: String):
		_robot.set_skin(sid)
		_refresh_counters()
	)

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
		GameManager.start_level(int(SaveManager.data["unlocked_level"]))
	)

	_build_credits_modal()

func _build_credits_modal() -> void:
	_credits_layer = CanvasLayer.new()
	_credits_layer.layer = 90
	add_child(_credits_layer)
	_credits_layer.hide()

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.11, 0.84)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_credits_layer.add_child(dim)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_credits_layer.add_child(cc)

	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(400, 320)
	var ps := UITheme.make_panel_style(Color(0.052, 0.082, 0.22, 0.98), UITheme.CYAN, 24, 2, 0.55)
	ps.content_margin_left = 24
	ps.content_margin_right = 24
	ps.content_margin_top = 24
	ps.content_margin_bottom = 22
	pc.add_theme_stylebox_override("panel", ps)
	cc.add_child(pc)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)

	var h := Label.new()
	h.text = "CREDITS"
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_font_size_override("font_size", 26)
	h.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(h)

	var body := Label.new()
	body.text = "GRAVITY FLIP 3.0\nStudio: Next BuildX\nEngine: Godot 4.8 (GL Compatibility)\n\nOriginal Procedural Art, Audio &\n20 Worlds / 200 Levels\n\nThank you for playing!"
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_font_size_override("font_size", 14)
	body.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	v.add_child(body)

	var cb := Button.new()
	cb.text = "CLOSE"
	cb.custom_minimum_size = Vector2(0, 44)
	UITheme.apply_primary_button(cb, UITheme.CYAN)
	cb.pressed.connect(func(): _credits_layer.hide())
	v.add_child(cb)

func _process(delta: float) -> void:
	_time += delta
	if _play_btn != null and not _play_btn.is_hovered() and not bool(SaveManager.data.get("reduced_motion", false)):
		_play_btn.pivot_offset = _play_btn.size * 0.5
		var pulse := 1.0 + 0.015 * sin(_time * 2.8)
		_play_btn.scale = _play_btn.scale.lerp(Vector2(pulse, pulse), delta * 8.0)

func _make_status_pill(border_col: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	var s := UITheme.make_panel_style(Color(0.05, 0.08, 0.22, 0.90), border_col, 20, 2, 0.22)
	s.content_margin_left = 11
	s.content_margin_right = 13
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	pc.add_theme_stylebox_override("panel", s)
	return pc

func _refresh_counters() -> void:
	if _coin_lbl != null:
		_coin_lbl.text = str(SaveManager.get_total_coins())
	if _star_lbl != null:
		_star_lbl.text = "%d/600" % SaveManager.get_total_stars()
	if _ach_btn != null:
		var u := AchievementManager.get_unlocked_count()
		var t := AchievementManager.get_all_definitions().size()
		_ach_btn.text = "BADGES (%d/%d)" % [u, t]
	if _daily_dot != null:
		var ds := DailyManager.get_status()
		_daily_dot.visible = bool(ds["completed"]) and not bool(ds["claimed"])
	if _skin_lbl != null:
		var sd := GameManager.get_skin_data(SaveManager.get_selected_skin())
		_skin_lbl.text = "EQUIPPED: %s  •  %s" % [str(sd["name"]), str(sd.get("rarity", "COMMON"))]

class _MenuGridFX extends Control:
	func _draw() -> void:
		draw_line(Vector2(0, 880), Vector2(540, 880), Color(0.0, 0.90, 1.0, 0.36), 2.2)
		draw_rect(Rect2(0, 880, 540, 80), Color(0.025, 0.04, 0.13, 0.72))

class _RobotHalo extends Control:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var r := 84.0 + sin(_t * 2.5) * 4.0
		draw_circle(c, r, Color(0.0, 0.85, 1.0, 0.07))
		draw_circle(c, r * 0.72, Color(0.65, 0.32, 1.0, 0.09))
		draw_arc(c, 90.0, _t * 0.7, _t * 0.7 + 1.8, 24, Color(0.0, 0.9, 1.0, 0.38), 2.0, true)
		draw_arc(c, 90.0, _t * 0.7 + PI, _t * 0.7 + PI + 1.8, 24, Color(0.7, 0.4, 1.0, 0.38), 2.0, true)
		draw_arc(c, 74.0, -_t * 1.1, -_t * 1.1 + 1.2, 20, Color(1.0, 0.84, 0.32, 0.25), 1.5, true)
