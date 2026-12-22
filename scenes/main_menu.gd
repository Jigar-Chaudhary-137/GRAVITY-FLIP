extends Control

## Professional Android Gaming Dashboard for GRAVITY FLIP (Next BuildX).
## Built purely with responsive Godot containers, anchors, and DisplayServer safe-area
## handling so it scales cleanly across 360x780, 360x800, 393x873, 412x915, and 540x960.
## Palette: #070D1B bg | #101A30 secondary | #111D35 card | #00BCEB cyan | #263B5D border.

const BG_DARK := Color("#070D1B")
const BG_SEC := Color("#101A30")
const CARD_BG := Color("#111D35")
const CARD_HOVER := Color("#162544")
const CYAN := Color("#00BCEB")
const TEXT_PRI := Color("#F4F7FC")
const TEXT_SEC := Color("#9BAAC3")
const BORDER := Color("#263B5D")
const SUCCESS := Color("#22C55E")
const GOLD := Color("#E5B84B")

const SKINS_SCENE := preload("res://ui/skins_menu.tscn")
const SETTINGS_SCENE := preload("res://ui/settings_menu.tscn")
const DAILY_SCENE := preload("res://ui/daily_menu.tscn")
const ACHIEVEMENTS_SCENE := preload("res://ui/achievements_menu.tscn")
const STATS_SCENE := preload("res://ui/stats_menu.tscn")
const HOWTO_SCENE := preload("res://ui/how_to_play_menu.tscn")
const PROFILE_SCENE := preload("res://ui/profile_menu.tscn")
const WEEKLY_SCENE := preload("res://ui/weekly_menu.tscn")

var _coin_lbl: Label
var _pilot_name_lbl: Label
var _pilot_lvl_lbl: Label
var _xp_fill: ColorRect
var _avatar_robot: RobotVisual
var _hero_robot: RobotVisual
var _skin_tag_lbl: Label
var _nav_sub_lbls: Dictionary = {}
var _daily_title_lbl: Label
var _daily_desc_lbl: Label
var _daily_reward_lbl: Label
var _daily_btn: Button
var _skins_menu: SkinsMenu
var _settings_menu: SettingsMenu
var _daily_menu: DailyMenu
var _achievements_menu: AchievementsMenu
var _stats_menu: StatsMenu
var _howto_menu: HowToPlayMenu
var _profile_menu: ProfileMenu
var _weekly_menu: WeeklyMenu
var _credits_layer: CanvasLayer
var _about_layer: CanvasLayer
var _play_btn: Button
var _safe_margin: MarginContainer

func _ready() -> void:
	_build_ui()
	_refresh_all()
	SaveManager.data_changed.connect(_refresh_all)
	get_viewport().size_changed.connect(_apply_safe_margins)

func _build_ui() -> void:
	# Clean midnight navy base + subtle lightweight hero ambience
	var base_bg := ColorRect.new()
	base_bg.color = BG_DARK
	base_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(base_bg)

	var subtle_bg := _SubtleBackdrop.new()
	subtle_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	subtle_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(subtle_bg)

	# Full-screen vertical layout: Scrollable dashboard body + pinned Bottom Nav
	var root_vb := VBoxContainer.new()
	root_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vb.add_theme_constant_override("separation", 0)
	add_child(root_vb)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	root_vb.add_child(scroll)

	_safe_margin = MarginContainer.new()
	_safe_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_safe_margin)
	_apply_safe_margins()

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	_safe_margin.add_child(content)

	# ------------------------------------------------------------------
	# A. TOP PROFILE & RESOURCE BAR
	# ------------------------------------------------------------------
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	content.add_child(top_bar)

	# Left: Profile pill (avatar + name + real level + XP bar — taps open Player Profile!)
	var prof_btn := Button.new()
	prof_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prof_btn.custom_minimum_size = Vector2(0, 56)
	_style_flat_button(prof_btn, CARD_BG, CARD_HOVER, BORDER, 14)
	UITheme.attach_button_juice(prof_btn)
	prof_btn.pressed.connect(func(): _profile_menu.open_menu())
	top_bar.add_child(prof_btn)

	var prow := HBoxContainer.new()
	prow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prow.offset_left = 10
	prow.offset_right = -12
	prow.offset_top = 8
	prow.offset_bottom = -8
	prow.add_theme_constant_override("separation", 10)
	prow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prof_btn.add_child(prow)

	var avatar_box := Panel.new()
	avatar_box.custom_minimum_size = Vector2(40, 40)
	avatar_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	avatar_box.clip_contents = true
	var av_st := StyleBoxFlat.new()
	av_st.bg_color = BG_SEC
	av_st.border_color = CYAN
	av_st.set_border_width_all(1)
	av_st.set_corner_radius_all(20)
	avatar_box.add_theme_stylebox_override("panel", av_st)
	prow.add_child(avatar_box)

	var av_center := Control.new()
	av_center.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	av_center.position = Vector2(0, -2)
	avatar_box.add_child(av_center)

	_avatar_robot = RobotVisual.new()
	_avatar_robot.scale = Vector2(0.42, 0.42)
	_avatar_robot.set_skin(SaveManager.get_selected_skin())
	_avatar_robot.set_state(RobotVisual.AnimState.IDLE)
	av_center.add_child(_avatar_robot)

	var pinfo := VBoxContainer.new()
	pinfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pinfo.alignment = BoxContainer.ALIGNMENT_CENTER
	pinfo.add_theme_constant_override("separation", 3)
	prow.add_child(pinfo)

	var p_top := HBoxContainer.new()
	pinfo.add_child(p_top)

	var p_name := Label.new()
	p_name.text = SaveManager.get_player_name()
	p_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_name.add_theme_font_size_override("font_size", 13)
	p_name.add_theme_color_override("font_color", TEXT_PRI)
	p_top.add_child(p_name)
	_pilot_name_lbl = p_name

	_pilot_lvl_lbl = Label.new()
	_pilot_lvl_lbl.text = "LVL 1"
	_pilot_lvl_lbl.add_theme_font_size_override("font_size", 11)
	_pilot_lvl_lbl.add_theme_color_override("font_color", CYAN)
	p_top.add_child(_pilot_lvl_lbl)

	var xp_track := ColorRect.new()
	xp_track.custom_minimum_size = Vector2(0, 5)
	xp_track.color = Color("#1B2A48")
	pinfo.add_child(xp_track)

	_xp_fill = ColorRect.new()
	_xp_fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_xp_fill.anchor_right = 0.0
	_xp_fill.color = CYAN
	xp_track.add_child(_xp_fill)

	# Right: Coins pill + Settings icon button
	var coin_card := PanelContainer.new()
	var c_st := _make_card_style(CARD_BG, BORDER, 14, 1)
	c_st.content_margin_left = 10
	c_st.content_margin_right = 12
	c_st.content_margin_top = 8
	c_st.content_margin_bottom = 8
	coin_card.add_theme_stylebox_override("panel", c_st)
	top_bar.add_child(coin_card)

	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_theme_constant_override("separation", 6)
	coin_card.add_child(crow)

	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(20, 20)
	crow.add_child(ci)

	_coin_lbl = Label.new()
	_coin_lbl.text = "0"
	_coin_lbl.add_theme_font_size_override("font_size", 14)
	_coin_lbl.add_theme_color_override("font_color", GOLD)
	crow.add_child(_coin_lbl)

	var gear_btn := Button.new()
	gear_btn.custom_minimum_size = Vector2(50, 50)
	_style_flat_button(gear_btn, CARD_BG, CARD_HOVER, BORDER, 14)
	gear_btn.pressed.connect(func(): _settings_menu.open_menu())
	top_bar.add_child(gear_btn)

	var gear_cc := CenterContainer.new()
	gear_cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gear_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear_btn.add_child(gear_cc)
	gear_cc.add_child(DashboardIcon.create("gear", 22, TEXT_SEC, 2.0))

	# ------------------------------------------------------------------
	# B. BRANDING & HERO MASCOT SECTION
	# ------------------------------------------------------------------
	var hero_card := PanelContainer.new()
	var h_st := _make_card_style(Color(0.06, 0.10, 0.19, 0.85), Color("#1E3152"), 20, 1)
	h_st.content_margin_left = 18
	h_st.content_margin_right = 18
	h_st.content_margin_top = 18
	h_st.content_margin_bottom = 16
	hero_card.add_theme_stylebox_override("panel", h_st)
	content.add_child(hero_card)

	var hvb := VBoxContainer.new()
	hvb.alignment = BoxContainer.ALIGNMENT_CENTER
	hvb.add_theme_constant_override("separation", 6)
	hero_card.add_child(hvb)

	var brand_lbl := Label.new()
	brand_lbl.text = "NEXT BUILDX"
	brand_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand_lbl.add_theme_font_size_override("font_size", 11)
	brand_lbl.add_theme_color_override("font_color", CYAN)
	hvb.add_child(brand_lbl)

	var logo := Label.new()
	logo.text = "GRAVITY FLIP"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.add_theme_font_size_override("font_size", 36)
	logo.add_theme_color_override("font_color", TEXT_PRI)
	hvb.add_child(logo)

	var tagline := Label.new()
	tagline.text = "Control the Fall, Master the Flip."
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 13)
	tagline.add_theme_color_override("font_color", TEXT_SEC)
	hvb.add_child(tagline)

	var stage := Control.new()
	stage.custom_minimum_size = Vector2(0, 178)
	hvb.add_child(stage)

	var stage_ring := _HeroStageRing.new()
	stage_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(stage_ring)

	var r_anchor := Control.new()
	r_anchor.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	r_anchor.position = Vector2(0, -8)
	stage.add_child(r_anchor)

	_hero_robot = RobotVisual.new()
	_hero_robot.scale = Vector2(1.82, 1.82)
	_hero_robot.set_skin(SaveManager.get_selected_skin())
	_hero_robot.set_state(RobotVisual.AnimState.IDLE)
	r_anchor.add_child(_hero_robot)

	_skin_tag_lbl = Label.new()
	_skin_tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skin_tag_lbl.add_theme_font_size_override("font_size", 11)
	_skin_tag_lbl.add_theme_color_override("font_color", TEXT_SEC)
	hvb.add_child(_skin_tag_lbl)

	# ------------------------------------------------------------------
	# C. PRIMARY DOMINANT PLAY BUTTON
	# ------------------------------------------------------------------
	_play_btn = Button.new()
	_play_btn.custom_minimum_size = Vector2(0, 64)
	_play_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var play_norm := StyleBoxFlat.new()
	play_norm.bg_color = CYAN
	play_norm.set_corner_radius_all(16)
	play_norm.shadow_color = Color(0.0, 0.74, 0.92, 0.28)
	play_norm.shadow_size = 10
	play_norm.shadow_offset = Vector2(0, 4)
	var play_hov := play_norm.duplicate() as StyleBoxFlat
	play_hov.bg_color = Color("#1ACBF5")
	var play_prs := play_norm.duplicate() as StyleBoxFlat
	play_prs.bg_color = Color("#009BC2")
	_play_btn.add_theme_stylebox_override("normal", play_norm)
	_play_btn.add_theme_stylebox_override("hover", play_hov)
	_play_btn.add_theme_stylebox_override("pressed", play_prs)
	_play_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UITheme.attach_button_juice(_play_btn)
	_play_btn.pressed.connect(func():
		GameManager.start_level(int(SaveManager.data["unlocked_level"]))
	)
	content.add_child(_play_btn)

	var play_cc := CenterContainer.new()
	play_cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	play_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_btn.add_child(play_cc)
	var play_row := HBoxContainer.new()
	play_row.add_theme_constant_override("separation", 10)
	play_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_cc.add_child(play_row)
	play_row.add_child(DashboardIcon.create("play", 22, Color("#041321"), 2.2))
	var play_lbl := Label.new()
	play_lbl.text = "PLAY"
	play_lbl.add_theme_font_size_override("font_size", 21)
	play_lbl.add_theme_color_override("font_color", Color("#041321"))
	play_row.add_child(play_lbl)

	# ------------------------------------------------------------------
	# D. CLEAN 2-COLUMN NAVIGATION GRID (6 UNIFORM DARK CARDS)
	# ------------------------------------------------------------------
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	content.add_child(grid)

	grid.add_child(_make_nav_card("howto", "book", "HOW TO PLAY", "Tutorial & demo", func(): _howto_menu.open_menu()))
	grid.add_child(_make_nav_card("worlds", "globe", "WORLD SELECT", "20 Worlds", func(): GameManager.go_to_level_select()))
	grid.add_child(_make_nav_card("skins", "skin", "SKIN COLLECTION", "1 / 50", func(): _skins_menu.open_menu()))
	grid.add_child(_make_nav_card("ach", "trophy", "ACHIEVEMENTS", "0 / 18", func(): _achievements_menu.open_menu()))
	grid.add_child(_make_nav_card("daily", "calendar", "DAILY CHALLENGE", "Today", func(): _daily_menu.open_menu()))
	grid.add_child(_make_nav_card("stats", "chart", "STATISTICS", "0 / 200", func(): _stats_menu.open_menu()))

	# ------------------------------------------------------------------
	# E. DAILY CHALLENGE PROMO CARD
	# ------------------------------------------------------------------
	var promo := PanelContainer.new()
	var pm_st := _make_card_style(BG_SEC, BORDER, 16, 1)
	pm_st.content_margin_left = 14
	pm_st.content_margin_right = 14
	pm_st.content_margin_top = 12
	pm_st.content_margin_bottom = 12
	promo.add_theme_stylebox_override("panel", pm_st)
	content.add_child(promo)

	var pm_row := HBoxContainer.new()
	pm_row.add_theme_constant_override("separation", 12)
	promo.add_child(pm_row)

	var gift_bg := Panel.new()
	gift_bg.custom_minimum_size = Vector2(44, 44)
	gift_bg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var g_st := StyleBoxFlat.new()
	g_st.bg_color = Color(0.90, 0.72, 0.29, 0.14)
	g_st.border_color = Color(0.90, 0.72, 0.29, 0.45)
	g_st.set_border_width_all(1)
	g_st.set_corner_radius_all(12)
	gift_bg.add_theme_stylebox_override("panel", g_st)
	pm_row.add_child(gift_bg)

	var g_cc := CenterContainer.new()
	g_cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gift_bg.add_child(g_cc)
	g_cc.add_child(DashboardIcon.create("gift", 22, GOLD, 1.9))

	var pm_text := VBoxContainer.new()
	pm_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pm_text.alignment = BoxContainer.ALIGNMENT_CENTER
	pm_text.add_theme_constant_override("separation", 2)
	pm_row.add_child(pm_text)

	_daily_title_lbl = Label.new()
	_daily_title_lbl.text = "DAILY CHALLENGE"
	_daily_title_lbl.add_theme_font_size_override("font_size", 13)
	_daily_title_lbl.add_theme_color_override("font_color", TEXT_PRI)
	pm_text.add_child(_daily_title_lbl)

	_daily_desc_lbl = Label.new()
	_daily_desc_lbl.text = "Complete today's challenge and earn rewards."
	_daily_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_daily_desc_lbl.add_theme_font_size_override("font_size", 11)
	_daily_desc_lbl.add_theme_color_override("font_color", TEXT_SEC)
	pm_text.add_child(_daily_desc_lbl)

	_daily_reward_lbl = Label.new()
	_daily_reward_lbl.text = "+50 coins"
	_daily_reward_lbl.add_theme_font_size_override("font_size", 10)
	_daily_reward_lbl.add_theme_color_override("font_color", GOLD)
	pm_text.add_child(_daily_reward_lbl)

	_daily_btn = Button.new()
	_daily_btn.text = "VIEW"
	_daily_btn.custom_minimum_size = Vector2(72, 36)
	_daily_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_daily_btn.add_theme_font_size_override("font_size", 12)
	_style_flat_button(_daily_btn, CARD_HOVER, Color("#1E3156"), CYAN, 10)
	_daily_btn.add_theme_color_override("font_color", CYAN)
	UITheme.attach_button_juice(_daily_btn)
	_daily_btn.pressed.connect(func(): _daily_menu.open_menu())
	pm_row.add_child(_daily_btn)

	# ------------------------------------------------------------------
	# F. PINNED BOTTOM NAVIGATION BAR (HOME / CREDITS / ABOUT)
	# ------------------------------------------------------------------
	var nav_bar := PanelContainer.new()
	var nb_st := StyleBoxFlat.new()
	nb_st.bg_color = Color("#091122")
	nb_st.border_color = Color("#1E3152")
	nb_st.border_width_top = 1
	nb_st.content_margin_left = 18
	nb_st.content_margin_right = 18
	nb_st.content_margin_top = 8
	nb_st.content_margin_bottom = int(maxf(10.0, UITheme.get_safe_bottom_offset() * 0.5))
	nav_bar.add_theme_stylebox_override("panel", nb_st)
	root_vb.add_child(nav_bar)

	var nb_row := HBoxContainer.new()
	nb_row.alignment = BoxContainer.ALIGNMENT_CENTER
	nb_row.add_theme_constant_override("separation", 12)
	nav_bar.add_child(nb_row)

	nb_row.add_child(_make_bottom_nav_item("home", "HOME", true, func(): pass))
	nb_row.add_child(_make_bottom_nav_item("users", "CREDITS", false, func(): _credits_layer.show()))
	nb_row.add_child(_make_bottom_nav_item("info", "ABOUT", false, func(): _about_layer.show()))

	# ------------------------------------------------------------------
	# MODALS
	# ------------------------------------------------------------------
	_skins_menu = SKINS_SCENE.instantiate()
	add_child(_skins_menu)
	_skins_menu.skin_changed.connect(func(sid: String):
		_hero_robot.set_skin(sid)
		_avatar_robot.set_skin(sid)
		_refresh_all()
	)

	_settings_menu = SETTINGS_SCENE.instantiate()
	add_child(_settings_menu)
	_settings_menu.replay_tutorial_requested.connect(func(): _howto_menu.open_menu())

	_daily_menu = DAILY_SCENE.instantiate()
	add_child(_daily_menu)
	_daily_menu.reward_claimed.connect(func(_amt: int): _refresh_all())
	_daily_menu.weekly_requested.connect(func(): _weekly_menu.open_menu())

	_weekly_menu = WEEKLY_SCENE.instantiate()
	add_child(_weekly_menu)
	_weekly_menu.reward_claimed.connect(func(_amt: int): _refresh_all())

	_profile_menu = PROFILE_SCENE.instantiate()
	add_child(_profile_menu)
	_profile_menu.closed.connect(_refresh_all)
	_profile_menu.weekly_requested.connect(func(): _weekly_menu.open_menu())

	_achievements_menu = ACHIEVEMENTS_SCENE.instantiate()
	add_child(_achievements_menu)
	_achievements_menu.closed.connect(_refresh_all)

	_stats_menu = STATS_SCENE.instantiate()
	add_child(_stats_menu)

	_howto_menu = HOWTO_SCENE.instantiate()
	add_child(_howto_menu)
	_howto_menu.start_playing_requested.connect(func():
		GameManager.start_level(int(SaveManager.data["unlocked_level"]))
	)

	_credits_layer = _build_text_modal(
		"CREDITS",
		"GRAVITY FLIP 4.0\n\nStudio: Next BuildX\nEngine: Godot 4.8 (GL Compatibility)\n\nOriginal Procedural Art, Audio &\n20 Worlds / 200 Levels / 50 Skins\n\nThank you for playing!"
	)
	_about_layer = _build_text_modal(
		"ABOUT",
		"Control the Fall, Master the Flip.\n\nHold anywhere (or Space / W / Up /\nLeft Click) to rise. Release to fall.\n\n• 20 Worlds & 200 Levels\n• 600 Energy Stars\n• 50 Unique Robot Skins\n• Daily, Login & Weekly Rewards\n\nVersion 4.0  •  Next BuildX"
	)

func _apply_safe_margins() -> void:
	if _safe_margin == null:
		return
	var top_pad := int(maxf(14.0, UITheme.get_safe_top_offset() * 0.6))
	_safe_margin.add_theme_constant_override("margin_left", 16)
	_safe_margin.add_theme_constant_override("margin_right", 16)
	_safe_margin.add_theme_constant_override("margin_top", top_pad)
	_safe_margin.add_theme_constant_override("margin_bottom", 14)

func _make_nav_card(key: String, icon_id: String, title_text: String, sub_text: String, cb: Callable) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 68)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_flat_button(btn, CARD_BG, CARD_HOVER, BORDER, 14)
	UITheme.attach_button_juice(btn)
	btn.pressed.connect(cb)

	var hb := HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 12
	hb.offset_right = -10
	hb.offset_top = 8
	hb.offset_bottom = -8
	hb.add_theme_constant_override("separation", 9)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(hb)

	var ic_bg := Panel.new()
	ic_bg.custom_minimum_size = Vector2(36, 36)
	ic_bg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ist := StyleBoxFlat.new()
	ist.bg_color = Color(0.0, 0.74, 0.92, 0.10)
	ist.border_color = Color(0.0, 0.74, 0.92, 0.25)
	ist.set_border_width_all(1)
	ist.set_corner_radius_all(10)
	ic_bg.add_theme_stylebox_override("panel", ist)
	hb.add_child(ic_bg)

	var icc := CenterContainer.new()
	icc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic_bg.add_child(icc)
	icc.add_child(DashboardIcon.create(icon_id, 18, CYAN, 1.85))

	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.alignment = BoxContainer.ALIGNMENT_CENTER
	tvb.add_theme_constant_override("separation", 1)
	tvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(tvb)

	var t := Label.new()
	t.text = title_text
	t.clip_text = true
	t.add_theme_font_size_override("font_size", 11)
	t.add_theme_color_override("font_color", TEXT_PRI)
	tvb.add_child(t)

	var sub := Label.new()
	sub.text = sub_text
	sub.clip_text = true
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", TEXT_SEC)
	tvb.add_child(sub)
	_nav_sub_lbls[key] = sub

	hb.add_child(DashboardIcon.create("chevron", 12, Color("#536B8F"), 1.8))
	return btn

func _make_bottom_nav_item(icon_id: String, label_text: String, active: bool, cb: Callable) -> Button:
	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 44)
	btn.flat = true
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.pressed.connect(cb)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var col := CYAN if active else TEXT_SEC
	var ic := DashboardIcon.create(icon_id, 18, col, 1.8)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(ic)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", col)
	vb.add_child(lbl)
	return btn

func _make_card_style(bg: Color, border: Color, radius: int, bw: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(bw)
	st.set_corner_radius_all(radius)
	return st

func _style_flat_button(btn: Button, bg: Color, hover_bg: Color, border: Color, radius: int) -> void:
	var n := _make_card_style(bg, border, radius, 1)
	var h := _make_card_style(hover_bg, border.lightened(0.18), radius, 1)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _build_text_modal(title_text: String, body_text: String) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	layer.hide()

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.08, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(cc)

	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(332, 300)
	var ps := _make_card_style(CARD_BG, BORDER, 20, 1)
	ps.content_margin_left = 24
	ps.content_margin_right = 24
	ps.content_margin_top = 24
	ps.content_margin_bottom = 20
	pc.add_theme_stylebox_override("panel", ps)
	cc.add_child(pc)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	pc.add_child(v)

	var h := Label.new()
	h.text = title_text
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_font_size_override("font_size", 22)
	h.add_theme_color_override("font_color", TEXT_PRI)
	v.add_child(h)

	var b := Label.new()
	b.text = body_text
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", TEXT_SEC)
	v.add_child(b)

	var cb := Button.new()
	cb.text = "CLOSE"
	cb.custom_minimum_size = Vector2(0, 44)
	cb.add_theme_font_size_override("font_size", 14)
	_style_flat_button(cb, Color("#152442"), CARD_HOVER, CYAN, 12)
	cb.add_theme_color_override("font_color", CYAN)
	cb.pressed.connect(func(): layer.hide())
	v.add_child(cb)
	return layer

func _refresh_all() -> void:
	var coins := SaveManager.get_total_coins()
	var cleared := SaveManager.get_completed_level_count()
	var lv_info := SaveManager.get_player_level_info()
	var pilot_lvl := int(lv_info["level"])
	var xp_ratio := float(lv_info["ratio"])

	if _pilot_name_lbl != null:
		_pilot_name_lbl.text = SaveManager.get_player_name()
	if _coin_lbl != null:
		_coin_lbl.text = str(coins)
	if _pilot_lvl_lbl != null:
		_pilot_lvl_lbl.text = "LVL %d" % pilot_lvl
	if _xp_fill != null:
		_xp_fill.anchor_right = clampf(xp_ratio, 0.04, 1.0)

	var sid := SaveManager.get_selected_skin()
	var sd := GameManager.get_skin_data(sid)
	if _hero_robot != null:
		_hero_robot.set_skin(sid)
	if _avatar_robot != null:
		_avatar_robot.set_skin(sid)
	if _skin_tag_lbl != null:
		_skin_tag_lbl.text = "%s  •  %s" % [str(sd["name"]), str(sd.get("rarity", "COMMON"))]

	if _nav_sub_lbls.has("worlds"):
		(_nav_sub_lbls["worlds"] as Label).text = "%d / 20 Unlocked" % _count_unlocked_worlds()
	if _nav_sub_lbls.has("skins"):
		(_nav_sub_lbls["skins"] as Label).text = "%d / %d Owned" % [SaveManager.get_owned_skin_count(), GameManager.get_all_skins().size()]
	if _nav_sub_lbls.has("ach"):
		(_nav_sub_lbls["ach"] as Label).text = "%d / %d Unlocked" % [AchievementManager.get_unlocked_count(), AchievementManager.get_all_definitions().size()]
	if _nav_sub_lbls.has("stats"):
		(_nav_sub_lbls["stats"] as Label).text = "%d / 200 Cleared" % cleared

	var ds := DailyManager.get_status()
	var ch: Dictionary = ds["challenge"]
	var claim_cnt := int(ds.get("claimable_count", 0))
	var done_cnt := int(ds.get("done_count", 0))
	if _nav_sub_lbls.has("daily"):
		var dl := _nav_sub_lbls["daily"] as Label
		dl.text = ("%d Ready!" % claim_cnt) if claim_cnt > 0 else ("%d / 3 Done" % done_cnt)
	if _daily_title_lbl != null:
		_daily_title_lbl.text = "DAILY: %s" % str(ch["title"])
	if _daily_desc_lbl != null:
		_daily_desc_lbl.text = "3 Missions + 7-Day Login Bonus (%d/3)" % done_cnt
	if _daily_reward_lbl != null:
		_daily_reward_lbl.text = "+%dc +%dXP  •  %d/%d" % [int(ch["reward"]), int(ch.get("xp", 0)), int(ds["progress"]), int(ds["target"])]
	if _daily_btn != null:
		if done_cnt >= 3 and claim_cnt == 0:
			_daily_btn.text = "DONE"
			_daily_btn.add_theme_color_override("font_color", SUCCESS)
		elif claim_cnt > 0 or bool(DailyManager.get_login_status()["can_claim"]):
			_daily_btn.text = "CLAIM"
			_daily_btn.add_theme_color_override("font_color", GOLD)
		else:
			_daily_btn.text = "VIEW"
			_daily_btn.add_theme_color_override("font_color", CYAN)

func _count_unlocked_worlds() -> int:
	var c := 0
	for w in range(1, 21):
		if SaveManager.is_world_unlocked(w):
			c += 1
	return c

class _SubtleBackdrop extends Control:
	func _draw() -> void:
		# Restrained ambient vertical gradient bands & clean grid lines (zero noise!)
		var h := size.y if size.y > 10.0 else 960.0
		var w := size.x if size.x > 10.0 else 540.0
		draw_rect(Rect2(0, 0, w, h * 0.45), Color(0.0, 0.40, 0.65, 0.045))
		var step := 56.0
		var x := 0.0
		while x < w:
			draw_line(Vector2(x, 0), Vector2(x, h), Color(0.15, 0.24, 0.40, 0.14), 1.0)
			x += step
		var y := 0.0
		while y < h:
			draw_line(Vector2(0, y), Vector2(w, y), Color(0.15, 0.24, 0.40, 0.10), 1.0)
			y += step

class _HeroStageRing extends Control:
	var _t := 0.0
	func _process(delta: float) -> void:
		if not bool(SaveManager.data.get("reduced_motion", false)):
			_t += delta
			queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		draw_circle(c, 72.0, Color(0.0, 0.74, 0.92, 0.055))
		draw_arc(c, 70.0, 0.0, TAU, 48, Color(0.15, 0.24, 0.38, 0.72), 1.4, true)
		draw_arc(c, 70.0, _t * 0.45, _t * 0.45 + 1.35, 22, Color(0.0, 0.74, 0.92, 0.55), 2.0, true)
		draw_arc(c, 58.0, -_t * 0.35 + PI, -_t * 0.35 + PI + 0.9, 16, Color(0.61, 0.67, 0.76, 0.28), 1.2, true)
