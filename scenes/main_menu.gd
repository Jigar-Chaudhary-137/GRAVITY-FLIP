extends Control

## GRAVITY FLIP — Fun, Colorful, Kid-Friendly Arcade Home Screen (NextBuildX).
## Designed with BIG Fredoka rounded text, BIG chunky toy buttons, a cute bouncing
## robot mascot that reacts when tapped, and ultra-simple navigation:
##   Top: Player Pill | Coins | Settings
##   Center: GRAVITY FLIP Logo + "FLIP, FLY & HAVE FUN!" + Animated Robot
##   Main: Huge green PLAY button
##   Grid: WORLDS | ROBOT SKINS | DAILY REWARDS | BADGES | HOW TO PLAY | MY STATS
##   Bottom: HOME | PROFILE | SETTINGS

const SKINS_SCENE := preload("res://ui/skins_menu.tscn")
const SETTINGS_SCENE := preload("res://ui/settings_menu.tscn")
const DAILY_SCENE := preload("res://ui/daily_menu.tscn")
const ACHIEVEMENTS_SCENE := preload("res://ui/achievements_menu.tscn")
const STATS_SCENE := preload("res://ui/stats_menu.tscn")
const HOWTO_SCENE := preload("res://ui/how_to_play_menu.tscn")
const PROFILE_SCENE := preload("res://ui/profile_menu.tscn")
const WEEKLY_SCENE := preload("res://ui/weekly_menu.tscn")
const COIN_SHOP_SCENE := preload("res://ui/coin_shop_menu.tscn")
const ENV_SCENE := preload("res://ui/environments_menu.tscn")
const DAILY_ADV_SCENE := preload("res://ui/daily_adventure_menu.tscn")

var _coin_lbl: Label
var _pilot_name_lbl: Label
var _pilot_lvl_lbl: Label
var _avatar_robot: RobotVisual
var _hero_robot: RobotVisual
var _hero_holder: Control
var _skin_tag_lbl: Label
var _nav_sub_lbls: Dictionary = {}
var _skins_menu: SkinsMenu
var _settings_menu: SettingsMenu
var _daily_menu: DailyMenu
var _achievements_menu: AchievementsMenu
var _stats_menu: StatsMenu
var _howto_menu: HowToPlayMenu
var _profile_menu: ProfileMenu
var _weekly_menu: WeeklyMenu
var _coin_shop_menu: CoinShopMenu
var _env_menu: EnvironmentsMenu
var _daily_adv_menu: DailyAdventureMenu
var _backdrop: FunBackdrop
var _safe_margin: MarginContainer

func _ready() -> void:
	_build_ui()
	_refresh_all()
	SaveManager.data_changed.connect(_refresh_all)
	get_viewport().size_changed.connect(_apply_safe_margins)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		if AudioManager._music_player != null:
			AudioManager._music_player.stream_paused = true
		SaveManager.save_data()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		if AudioManager._music_player != null:
			AudioManager._music_player.stream_paused = false
		AudioManager.apply_settings()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Close whichever modal is open instead of abruptly closing the app!
		for modal in [_coin_shop_menu, _env_menu, _daily_adv_menu, _skins_menu, _settings_menu, _daily_menu, _weekly_menu, _profile_menu, _achievements_menu, _stats_menu, _howto_menu]:
			if modal != null and modal.visible:
				modal.hide()
				return

func _build_ui() -> void:
	# Playful sky synced with the player's equipped Menu Theme!
	var bg := FunBackdrop.new()
	bg.respect_menu_theme = true
	add_child(bg)
	_backdrop = bg

	var root_vb := VBoxContainer.new()
	root_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vb.add_theme_constant_override("separation", 0)
	add_child(root_vb)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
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
	# TOP: Cute Player Pill + Sunshine Coins + Settings Gear
	# ------------------------------------------------------------------
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	content.add_child(top_bar)

	var prof_btn := Button.new()
	prof_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prof_btn.custom_minimum_size = Vector2(0, 62)
	UITheme.style_toy_button(prof_btn, UITheme.FUN_WHITE, Color("#CBD8F5"), UITheme.FUN_NAVY, 31)
	prof_btn.pressed.connect(func():
		_bounce_mascot()
		_profile_menu.open_menu()
	)
	top_bar.add_child(prof_btn)

	var prow := HBoxContainer.new()
	prow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prow.offset_left = 8
	prow.offset_right = -14
	prow.offset_top = 4
	prow.offset_bottom = -8
	prow.add_theme_constant_override("separation", 10)
	prow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prof_btn.add_child(prow)

	var av_circle := Panel.new()
	av_circle.custom_minimum_size = Vector2(46, 46)
	av_circle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	av_circle.clip_contents = true
	av_circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var av_st := StyleBoxFlat.new()
	av_st.bg_color = Color("#1B2A6B")
	av_st.border_color = UITheme.FUN_CYAN
	av_st.set_border_width_all(2)
	av_st.set_corner_radius_all(23)
	av_circle.add_theme_stylebox_override("panel", av_st)
	prow.add_child(av_circle)

	var av_c := Control.new()
	av_c.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	av_c.position = Vector2(0, -1)
	av_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	av_circle.add_child(av_c)
	_avatar_robot = RobotVisual.new()
	_avatar_robot.scale = Vector2(0.46, 0.46)
	_avatar_robot.set_skin(SaveManager.get_selected_skin())
	av_c.add_child(_avatar_robot)

	var p_vb := VBoxContainer.new()
	p_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	p_vb.add_theme_constant_override("separation", 0)
	p_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prow.add_child(p_vb)

	_pilot_name_lbl = Label.new()
	_pilot_name_lbl.text = SaveManager.get_player_name()
	UITheme.apply_extrabold_font(_pilot_name_lbl, 19, UITheme.FUN_TEXT_DARK)
	p_vb.add_child(_pilot_name_lbl)

	_pilot_lvl_lbl = Label.new()
	_pilot_lvl_lbl.text = "LEVEL 1"
	UITheme.apply_fun_font(_pilot_lvl_lbl, 14, Color("#0E5AA8"), true)
	p_vb.add_child(_pilot_lvl_lbl)

	# Coin Pill
	var coin_card := PanelContainer.new()
	coin_card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, 28, 2, 6, 12, 8))
	top_bar.add_child(coin_card)

	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_theme_constant_override("separation", 6)
	coin_card.add_child(crow)
	var ci := CoinIcon.new()
	ci.custom_minimum_size = Vector2(24, 24)
	crow.add_child(ci)
	_coin_lbl = Label.new()
	_coin_lbl.text = "0"
	UITheme.apply_extrabold_font(_coin_lbl, 21, UITheme.FUN_TEXT_DARK)
	crow.add_child(_coin_lbl)

	# Settings Gear Button
	var gear_btn := Button.new()
	gear_btn.custom_minimum_size = Vector2(58, 58)
	gear_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UITheme.style_toy_button(gear_btn, UITheme.FUN_WHITE, Color("#CBD8F5"), UITheme.FUN_NAVY, 20)
	gear_btn.pressed.connect(func():
		_bounce_mascot()
		_settings_menu.open_menu()
	)
	top_bar.add_child(gear_btn)
	var gcc := CenterContainer.new()
	gcc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gcc.offset_bottom = -4
	gcc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear_btn.add_child(gcc)
	gcc.add_child(DashboardIcon.create("gear", 30, UITheme.FUN_NAVY, 2.8))

	# ------------------------------------------------------------------
	# CENTER: BIG GRAVITY FLIP Logo + Cute Animated Mascot
	# ------------------------------------------------------------------
	var hero_vb := VBoxContainer.new()
	hero_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_vb.add_theme_constant_override("separation", 4)
	content.add_child(hero_vb)

	var studio_pill := PanelContainer.new()
	studio_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	studio_pill.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color(0.06, 0.11, 0.28, 0.82), Color(1, 1, 1, 0.45), 16, 2, 2, 16, 4))
	hero_vb.add_child(studio_pill)
	var st_lbl := Label.new()
	st_lbl.text = "NextBuildX"
	UITheme.apply_extrabold_font(st_lbl, 15, Color.WHITE)
	studio_pill.add_child(st_lbl)

	var logo := Label.new()
	logo.text = "GRAVITY FLIP"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(logo, 44, Color.WHITE, Color("#0E1738"), 4)
	hero_vb.add_child(logo)

	var tagline := Label.new()
	tagline.text = "FLIP, FLY & HAVE FUN!"
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(tagline, 18, Color("#FFE04D"), Color("#0E1738"), 3)
	hero_vb.add_child(tagline)

	# Friendly Mascot Spotlight Bubble (tap to make robot jump happily!)
	var stage_btn := Button.new()
	stage_btn.custom_minimum_size = Vector2(0, 188)
	stage_btn.flat = true
	stage_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	stage_btn.pressed.connect(_bounce_mascot)
	hero_vb.add_child(stage_btn)

	var halo := _FunMascotHalo.new()
	halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_btn.add_child(halo)

	_hero_holder = Control.new()
	_hero_holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_hero_holder.position = Vector2(0, -10)
	_hero_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_btn.add_child(_hero_holder)

	_hero_robot = RobotVisual.new()
	_hero_robot.scale = Vector2(2.05, 2.05)
	_hero_robot.set_skin(SaveManager.get_selected_skin())
	_hero_robot.set_state(RobotVisual.AnimState.VICTORY)
	_hero_holder.add_child(_hero_robot)

	var skin_pill := PanelContainer.new()
	skin_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	skin_pill.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color(0.06, 0.11, 0.28, 0.86), Color(1, 1, 1, 0.35), 14, 2, 2, 16, 5))
	hero_vb.add_child(skin_pill)
	_skin_tag_lbl = Label.new()
	UITheme.apply_extrabold_font(_skin_tag_lbl, 15, Color.WHITE)
	skin_pill.add_child(_skin_tag_lbl)

	# ------------------------------------------------------------------
	# MAIN ACTION: HUGE JUICY MINT-GREEN PLAY BUTTON!
	# ------------------------------------------------------------------
	var play_btn := Button.new()
	play_btn.custom_minimum_size = Vector2(0, 74)
	play_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_toy_button(play_btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 26, 0)
	play_btn.pressed.connect(func():
		_bounce_mascot()
		GameManager.start_level(int(SaveManager.data["unlocked_level"]))
	)
	content.add_child(play_btn)

	var pcc := CenterContainer.new()
	pcc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pcc.offset_bottom = -5
	pcc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_btn.add_child(pcc)
	var play_row := HBoxContainer.new()
	play_row.add_theme_constant_override("separation", 12)
	play_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pcc.add_child(play_row)
	play_row.add_child(DashboardIcon.create("play", 28, UITheme.FUN_TEXT_DARK, 2.5))
	var plbl := Label.new()
	plbl.text = "PLAY!"
	UITheme.apply_extrabold_font(plbl, 28, UITheme.FUN_TEXT_DARK)
	play_row.add_child(plbl)

	# ------------------------------------------------------------------
	# SIMPLE 2×3 COLORFUL ROUNDED ACTION GRID (HIGH-CONTRAST DARK NAVY!)
	# ------------------------------------------------------------------
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	content.add_child(grid)

	grid.add_child(_make_fun_card("worlds", "globe", "WORLDS", "20 Adventures", UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, func(): GameManager.go_to_level_select()))
	grid.add_child(_make_fun_card("shop", "gift", "COIN SHOP", "Cosmetics!", UITheme.FUN_ORANGE, UITheme.FUN_ORANGE_DARK, UITheme.FUN_TEXT_DARK, func(): _coin_shop_menu.open_menu()))
	grid.add_child(_make_fun_card("daily_adv", "calendar", "DAILY 365", "Today's Level", UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, func(): _daily_adv_menu.open_menu()))
	grid.add_child(_make_fun_card("envs", "globe", "SCENERY", "10 Themes", UITheme.FUN_CYAN, UITheme.FUN_CYAN_DARK, UITheme.FUN_TEXT_DARK, func(): _env_menu.open_menu()))
	grid.add_child(_make_fun_card("skins", "skin", "ROBOT SKINS", "1 / 50 Toys", UITheme.FUN_PINK, UITheme.FUN_PINK_DARK, UITheme.FUN_TEXT_DARK, func(): _skins_menu.open_menu()))
	grid.add_child(_make_fun_card("daily", "gift", "DAILY GIFTS", "Free Gifts!", UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, UITheme.FUN_TEXT_DARK, func(): _daily_menu.open_menu()))
	grid.add_child(_make_fun_card("ach", "trophy", "BADGES", "0 / 28 Won", UITheme.FUN_PURPLE, UITheme.FUN_PURPLE_DARK, UITheme.FUN_TEXT_DARK, func(): _achievements_menu.open_menu()))
	grid.add_child(_make_fun_card("stats", "chart", "MY STATS", "0 / 200 Done", UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, func(): _stats_menu.open_menu()))

	# ------------------------------------------------------------------
	# SIMPLE BOTTOM NAVIGATION: HOME | PROFILE | SETTINGS
	# ------------------------------------------------------------------
	var nav_bar := PanelContainer.new()
	var nb_st := StyleBoxFlat.new()
	nb_st.bg_color = Color("#FFFFFF")
	nb_st.border_color = Color("#D6E4FF")
	nb_st.border_width_top = 3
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

	nb_row.add_child(_make_bottom_item("home", "HOME", true, _bounce_mascot))
	nb_row.add_child(_make_bottom_item("users", "PROFILE", false, func(): _profile_menu.open_menu()))
	nb_row.add_child(_make_bottom_item("gear", "SETTINGS", false, func(): _settings_menu.open_menu()))

	# ------------------------------------------------------------------
	# MODALS (ALL EXISTING FUNCTIONALITY PRESERVED!)
	# ------------------------------------------------------------------
	_skins_menu = SKINS_SCENE.instantiate()
	add_child(_skins_menu)
	_skins_menu.skin_changed.connect(func(sid: String):
		_hero_robot.set_skin(sid)
		_avatar_robot.set_skin(sid)
		_bounce_mascot()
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

	_coin_shop_menu = COIN_SHOP_SCENE.instantiate()
	add_child(_coin_shop_menu)
	_coin_shop_menu.cosmetic_changed.connect(_refresh_all)
	_coin_shop_menu.skins_requested.connect(func(): _skins_menu.open_menu())
	_coin_shop_menu.environments_requested.connect(func(): _env_menu.open_menu())

	_env_menu = ENV_SCENE.instantiate()
	add_child(_env_menu)
	_env_menu.environment_changed.connect(_refresh_all)

	_daily_adv_menu = DAILY_ADV_SCENE.instantiate()
	add_child(_daily_adv_menu)
	_daily_adv_menu.play_daily_requested.connect(func(day_num: int):
		GameManager.start_daily_adventure(day_num)
	)

func _bounce_mascot() -> void:
	if _hero_holder == null or bool(SaveManager.data.get("reduced_motion", false)):
		return
	var base_y := -10.0
	var tw := create_tween()
	tw.tween_property(_hero_holder, "position:y", base_y - 24.0, 0.14).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(_hero_holder, "position:y", base_y, 0.24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	if _hero_robot != null:
		_hero_robot.coin_flash = 0.25

func _apply_safe_margins() -> void:
	if _safe_margin == null:
		return
	_safe_margin.add_theme_constant_override("margin_left", 16)
	_safe_margin.add_theme_constant_override("margin_right", 16)
	_safe_margin.add_theme_constant_override("margin_top", int(maxf(14.0, UITheme.get_safe_top_offset() * 0.6)))
	_safe_margin.add_theme_constant_override("margin_bottom", 14)

func _make_fun_card(key: String, icon_id: String, title_text: String, sub_text: String, fill: Color, bottom_col: Color, txt_col: Color, cb: Callable) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 96)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_toy_button(btn, fill, bottom_col, txt_col, 22)
	btn.pressed.connect(func():
		_bounce_mascot()
		cb.call()
	)

	var hb := HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 14
	hb.offset_right = -12
	hb.offset_top = 8
	hb.offset_bottom = -12
	hb.add_theme_constant_override("separation", 10)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(hb)

	var ic_bg := Panel.new()
	ic_bg.custom_minimum_size = Vector2(46, 46)
	ic_bg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ist := StyleBoxFlat.new()
	ist.bg_color = Color(1, 1, 1, 0.36)
	ist.set_corner_radius_all(15)
	ic_bg.add_theme_stylebox_override("panel", ist)
	hb.add_child(ic_bg)

	var icc := CenterContainer.new()
	icc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic_bg.add_child(icc)
	icc.add_child(DashboardIcon.create(icon_id, 26, txt_col, 2.7))

	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.alignment = BoxContainer.ALIGNMENT_CENTER
	tvb.add_theme_constant_override("separation", 1)
	tvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(tvb)

	var t := Label.new()
	t.text = title_text
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.apply_extrabold_font(t, 17, txt_col)
	tvb.add_child(t)

	var sub := Label.new()
	sub.text = sub_text
	UITheme.apply_fun_font(sub, 14, Color("#1C2B54"), false)
	tvb.add_child(sub)
	_nav_sub_lbls[key] = sub
	return btn

func _make_bottom_item(icon_id: String, label_text: String, active: bool, cb: Callable) -> Button:
	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 50)
	btn.flat = true
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.pressed.connect(cb)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var col := Color("#0E5AA8") if active else Color("#2C3B63")
	var ic := DashboardIcon.create(icon_id, 24, col, 2.6)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(ic)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_extrabold_font(lbl, 14, col)
	vb.add_child(lbl)
	return btn

func _refresh_all() -> void:
	var coins := SaveManager.get_total_coins()
	var cleared := SaveManager.get_completed_level_count()
	var lv_info := SaveManager.get_player_level_info()

	if _pilot_name_lbl != null:
		_pilot_name_lbl.text = SaveManager.get_player_name()
	if _pilot_lvl_lbl != null:
		_pilot_lvl_lbl.text = "LEVEL %d" % int(lv_info["level"])
	if _coin_lbl != null:
		_coin_lbl.text = str(coins)

	var sid := SaveManager.get_selected_skin()
	var sd := GameManager.get_skin_data(sid)
	if _hero_robot != null:
		_hero_robot.set_skin(sid)
	if _avatar_robot != null:
		_avatar_robot.set_skin(sid)
	if _skin_tag_lbl != null:
		_skin_tag_lbl.text = str(sd["name"])

	if _nav_sub_lbls.has("worlds"):
		(_nav_sub_lbls["worlds"] as Label).text = "%d / 20 Open" % _count_unlocked_worlds()
	if _nav_sub_lbls.has("skins"):
		(_nav_sub_lbls["skins"] as Label).text = "%d / %d Toys" % [SaveManager.get_owned_skin_count(), GameManager.get_all_skins().size()]
	if _nav_sub_lbls.has("ach"):
		(_nav_sub_lbls["ach"] as Label).text = "%d / %d Won" % [AchievementManager.get_unlocked_count(), AchievementManager.get_all_definitions().size()]
	if _nav_sub_lbls.has("stats"):
		(_nav_sub_lbls["stats"] as Label).text = "%d / 200 Done" % cleared

	var ds := DailyManager.get_status()
	var claim_cnt := int(ds.get("claimable_count", 0))
	var login_ready := bool(DailyManager.get_login_status()["can_claim"])
	if _nav_sub_lbls.has("daily"):
		var dl := _nav_sub_lbls["daily"] as Label
		dl.text = "Gift Ready!" if (claim_cnt > 0 or login_ready) else ("%d / 3 Done" % int(ds.get("done_count", 0)))
	if _nav_sub_lbls.has("daily_adv"):
		var das := DailyAdventureManager.get_today_status()
		var dal := _nav_sub_lbls["daily_adv"] as Label
		dal.text = "DAY %03d ✓" % int(das["day"]) if bool(das["completed"]) else "DAY %03d" % int(das["day"])
	if _nav_sub_lbls.has("envs"):
		(_nav_sub_lbls["envs"] as Label).text = "%d / %d Owned" % [SaveManager.get_owned_environment_count(), EnvironmentCatalog.get_environment_count()]
	if _nav_sub_lbls.has("shop"):
		(_nav_sub_lbls["shop"] as Label).text = "%d Owned" % SaveManager.get_purchased_cosmetic_count()
	if _backdrop != null:
		_backdrop.apply_equipped_menu_theme()
	if _hero_robot != null:
		_hero_robot.queue_redraw()
	if _avatar_robot != null:
		_avatar_robot.queue_redraw()

func _count_unlocked_worlds() -> int:
	var c := 0
	for w in range(1, 21):
		if SaveManager.is_world_unlocked(w):
			c += 1
	return c

class _FunMascotHalo extends Control:
	var _t := 0.0
	func _process(delta: float) -> void:
		if not bool(SaveManager.data.get("reduced_motion", false)):
			_t += delta
			queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var pulse := 1.0 + sin(_t * 2.5) * 0.04
		draw_circle(c, 82.0 * pulse, Color(1.0, 1.0, 1.0, 0.24))
		draw_circle(c, 68.0 * pulse, Color(1.0, 1.0, 1.0, 0.34))
		draw_arc(c, 82.0 * pulse, 0.0, TAU, 40, Color(1.0, 1.0, 1.0, 0.72), 4.0, true)
		# Cute orbiting sparkle dots around mascot!
		for i in range(3):
			var a := _t * 1.1 + float(i) * (TAU / 3.0)
			var p := c + Vector2(cos(a) * 94.0, sin(a) * 76.0)
			draw_circle(p, 5.5, Color("#FFEA70", 0.92))
			draw_circle(p, 2.5, Color.WHITE)
