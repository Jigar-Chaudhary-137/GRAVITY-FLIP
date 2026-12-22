extends Node2D

## Main gameplay scene controller for GRAVITY FLIP.
## Loads the active handcrafted level, syncs parallax background and camera,
## handles unified mobile touch + Windows keyboard/mouse input, tracks collectibles & timing,
## persists progress, and drives HUD / Pause / Game Over / Level Complete overlays.

const PLAYER_SCENE := preload("res://player/player.tscn")
const HUD_SCENE := preload("res://ui/hud.tscn")
const PAUSE_SCENE := preload("res://ui/pause_menu.tscn")
const COMPLETE_SCENE := preload("res://ui/level_complete.tscn")
const GAMEOVER_SCENE := preload("res://ui/game_over.tscn")

var _level_info: Dictionary
var _level: BaseLevel
var _player: PlayerController
var _camera: Camera2D
var _bg: NeonBackground
var _hud: GameHUD
var _pause_menu: PauseMenu
var _complete_menu: LevelCompleteMenu
var _gameover_menu: GameOverMenu

const MAGNET_DURATION := 7.0
const MAGNET_RADIUS := 180.0
const TIME_WARP_DURATION := 5.5
const TIME_WARP_SCALE := 0.48

var _run_time: float = 0.0
var _run_coins: int = 0
var _run_stars: Array[bool] = [false, false, false]
var _is_running: bool = false
var _is_ended: bool = false
var _shake_amount: float = 0.0
var _active_pointers: Dictionary = {}
var _magnet_timer: float = 0.0
var _warp_timer: float = 0.0
var _died_in_session: bool = false
var _run_deaths: int = 0
var _used_shield_this_run: bool = false
var _warp_overlay: ColorRect

func _ready() -> void:
	if GameManager.is_daily_adventure:
		var meta := DailyAdventureLayouts.get_level_meta(GameManager.current_daily_day)
		_level_info = {
			"num": int(meta["day"]),
			"world": 0,
			"name": str(meta["name"]),
			"subtitle": "%s • %s" % [str(meta["code"]), str(meta["env_name"])],
			"scene": "res://levels/world_generic.tscn",
			"difficulty": str(meta["difficulty"]),
			"speed": float(meta["speed"]),
			"length": float(meta["length"]),
			"par_time": float(meta["par_time"]),
			"bonus_coins": 100,
			"env_id": str(meta["env_id"]),
			"is_daily_adventure": true,
		}
	else:
		_level_info = LevelManager.get_level_info(GameManager.current_level)
	_build_scene()
	_start_gameplay()

func _build_scene() -> void:
	var is_daily := bool(_level_info.get("is_daily_adventure", false))
	var level_num := int(_level_info["num"])
	var theme := WorldThemes.get_theme(level_num)
	if is_daily:
		theme = EnvironmentCatalog.build_theme_override(str(_level_info["env_id"]), WorldThemes.get_theme(1))
	else:
		var sel_env := SaveManager.get_selected_environment()
		if sel_env != "campaign_default" and EnvironmentCatalog != null:
			theme = EnvironmentCatalog.build_theme_override(sel_env, theme)

	var bg_layer := CanvasLayer.new()
	bg_layer.layer = -10
	add_child(bg_layer)
	_bg = NeonBackground.new()
	_bg.use_manual_scroll = true
	if is_daily or SaveManager.get_selected_environment() != "campaign_default":
		_bg.set_custom_theme(theme)
	else:
		_bg.theme_id = level_num
	bg_layer.add_child(_bg)

	# Load the handcrafted or expansion level scene
	var level_path := str(_level_info["scene"])
	var packed := load(level_path) as PackedScene
	_level = packed.instantiate() as BaseLevel
	_level.level_number = level_num
	_level.is_daily_mode = is_daily
	_level.daily_day_number = level_num if is_daily else 1
	add_child(_level)
	_level.star_collected.connect(_on_star_collected)
	_level.coin_collected.connect(_on_coin_collected)
	_level.powerup_collected.connect(_on_powerup_collected)
	_level.portal_reached.connect(_on_portal_reached)

	# Spawn player robot at start gate
	_player = PLAYER_SCENE.instantiate() as PlayerController
	_player.position = Vector2(150.0, 496.0)
	add_child(_player)
	_player.died.connect(_on_player_died)
	_player.shield_absorbed.connect(_on_shield_absorbed)

	# Subtle Time Warp visual tint layer (zero shader overhead, GL Compatibility safe)
	var warp_layer := CanvasLayer.new()
	warp_layer.layer = 12
	add_child(warp_layer)
	_warp_overlay = ColorRect.new()
	_warp_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_warp_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_warp_overlay.color = Color(0.55, 0.25, 0.98, 0.0)
	warp_layer.add_child(_warp_overlay)

	# Forward-looking smooth Camera2D keeping player at x=148 on 540px screen
	_camera = Camera2D.new()
	_camera.position = Vector2(270.0, 480.0)
	_camera.enabled = true
	add_child(_camera)

	# UI Layers
	_hud = HUD_SCENE.instantiate() as GameHUD
	add_child(_hud)
	if is_daily:
		_hud.setup_level(level_num, theme, "DAY %03d" % level_num, str(_level_info["name"]))
	else:
		_hud.setup_level(level_num, theme)
	_hud.pause_pressed.connect(_toggle_pause)
	var w_id := WorldThemes.get_world_id(level_num)
	if is_daily:
		_show_world_intro_banner(level_num, theme)
	elif w_id > 1 and not SaveManager.has_seen_world_intro(w_id):
		SaveManager.mark_world_intro_seen(w_id)
		_show_new_world_intro(w_id, theme)
	else:
		_show_world_intro_banner(level_num, theme)

	_pause_menu = PAUSE_SCENE.instantiate() as PauseMenu
	add_child(_pause_menu)
	_pause_menu.resume_requested.connect(_resume_game)
	_pause_menu.restart_requested.connect(func(): GameManager.restart_level())
	_pause_menu.menu_requested.connect(func(): GameManager.go_to_main_menu())

	_complete_menu = COMPLETE_SCENE.instantiate() as LevelCompleteMenu
	add_child(_complete_menu)
	_complete_menu.replay_requested.connect(func(): GameManager.restart_level())
	_complete_menu.next_level_requested.connect(_on_next_level)
	_complete_menu.menu_requested.connect(func(): GameManager.go_to_level_select())
	_complete_menu.main_menu_requested.connect(func(): GameManager.go_to_main_menu())

	_gameover_menu = GAMEOVER_SCENE.instantiate() as GameOverMenu
	add_child(_gameover_menu)
	_gameover_menu.retry_requested.connect(func(): GameManager.restart_level())
	_gameover_menu.menu_requested.connect(func(): GameManager.go_to_main_menu())

func _start_gameplay() -> void:
	_run_time = 0.0
	_run_coins = 0
	_run_stars = [false, false, false]
	_is_running = true
	_is_ended = false
	_magnet_timer = 0.0
	_warp_timer = 0.0
	_used_shield_this_run = false
	GameManager.reset_hazard_time_scale()
	_active_pointers.clear()
	SaveManager.record_stat_attempt()
	_player.start_run(float(_level_info["speed"]))
	_hud.set_powerup_status(0.0, PlayerController.SHIELD_DURATION, 0.0, MAGNET_DURATION, 0.0, TIME_WARP_DURATION)

func _exit_tree() -> void:
	GameManager.reset_hazard_time_scale()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if not _is_ended:
			_toggle_pause()
		return

	if event.is_action_pressed("restart"):
		if not get_tree().paused:
			GameManager.restart_level()
		return

	# Unified touch & mouse hold-to-rise (ignore presses after level end or on Pause button!)
	if event is InputEventScreenTouch:
		if _is_ended:
			_active_pointers.clear()
			_player.set_touch_held(false)
			return
		if event.pressed:
			if not _hud.is_point_in_pause_button(event.position):
				_active_pointers[event.index] = true
		else:
			_active_pointers.erase(event.index)
		_player.set_touch_held(not _active_pointers.is_empty())

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_active_pointers.clear()
		if _player != null:
			_player.set_touch_held(false)
		AudioManager.set_thrust_active(false)
		if what == NOTIFICATION_APPLICATION_PAUSED:
			AudioManager.apply_settings()
			if AudioManager._music_player != null:
				AudioManager._music_player.stream_paused = true
			SaveManager.save_data()
		if _is_running and not _is_ended and not get_tree().paused:
			_toggle_pause()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		if AudioManager._music_player != null:
			AudioManager._music_player.stream_paused = false
		AudioManager.apply_settings()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not _is_ended:
			_toggle_pause()

func _process(delta: float) -> void:
	if _player == null or _level == null:
		return

	# Track camera ahead of player so upcoming hazards always have generous sightline
	var target_x := _player.global_position.x + 122.0
	_camera.position.x = lerpf(_camera.position.x, target_x, clampf(delta * 10.0, 0.0, 1.0))
	_camera.position.y = 480.0

	if _shake_amount > 0.2:
		_camera.offset = Vector2(randf_range(-_shake_amount, _shake_amount), randf_range(-_shake_amount, _shake_amount))
		_shake_amount = lerpf(_shake_amount, 0.0, clampf(delta * 11.0, 0.0, 1.0))
	else:
		_camera.offset = Vector2.ZERO
		_shake_amount = 0.0

	_bg.manual_scroll_x = maxf(0.0, _camera.position.x - 270.0)

	if _is_running and not _is_ended:
		_run_time += delta
		SaveManager.record_stat_distance(float(_level_info["speed"]) * delta)
		var progress := (_player.global_position.x - 150.0) / maxf(1.0, _level.level_length - 150.0)
		_hud.set_progress(progress)

		# Update real-time power-up timers (never affected by hazard_time_scale!)
		if _magnet_timer > 0.0:
			_magnet_timer = maxf(0.0, _magnet_timer - delta)
			_apply_magnet_pull(delta)
		if _warp_timer > 0.0:
			_warp_timer = maxf(0.0, _warp_timer - delta)
			GameManager.hazard_time_scale = TIME_WARP_SCALE
			if _warp_overlay != null:
				var target_a := 0.06 if bool(SaveManager.data.get("reduced_motion", false)) else 0.10
				_warp_overlay.color.a = lerpf(_warp_overlay.color.a, target_a, clampf(delta * 6.0, 0.0, 1.0))
		else:
			GameManager.hazard_time_scale = 1.0
			if _warp_overlay != null and _warp_overlay.color.a > 0.002:
				_warp_overlay.color.a = lerpf(_warp_overlay.color.a, 0.0, clampf(delta * 7.0, 0.0, 1.0))

		if _player.visual != null:
			_player.visual.magnet_active = _magnet_timer > 0.0
			_player.visual.warp_active = _warp_timer > 0.0
			_player.visual.shield_active = _player.has_shield
			_player.visual.shield_remaining = _player.get_shield_remaining()
		_hud.set_powerup_status(_player.get_shield_remaining(), PlayerController.SHIELD_DURATION, _magnet_timer, MAGNET_DURATION, _warp_timer, TIME_WARP_DURATION)

func _apply_magnet_pull(delta: float) -> void:
	var ppos := _player.global_position
	var r_sq := MAGNET_RADIUS * MAGNET_RADIUS
	for c in _level.get_coins_list():
		if not is_instance_valid(c) or c.is_collected():
			continue
		if ppos.distance_squared_to(c.global_position) <= r_sq:
			c.attract_toward(ppos, delta, 500.0)

func activate_powerup(kind: String) -> void:
	SaveManager.record_stat_powerup(kind)
	DailyManager.on_powerup_used()
	AchievementManager.on_coins_or_powerup_changed()
	match kind:
		"shield":
			_used_shield_this_run = true
			_player.activate_shield()
			AudioManager.play_sfx("shield_up", 0.03, 0.85)
		"magnet":
			_magnet_timer = MAGNET_DURATION
			AudioManager.play_sfx("magnet_up", 0.03, 0.85)
		"time_warp":
			_warp_timer = TIME_WARP_DURATION
			GameManager.hazard_time_scale = TIME_WARP_SCALE
			AudioManager.play_sfx("warp_up", 0.02, 0.85)
	_hud.set_powerup_status(_player.get_shield_remaining(), PlayerController.SHIELD_DURATION, _magnet_timer, MAGNET_DURATION, _warp_timer, TIME_WARP_DURATION)

func _on_powerup_collected(kind: String) -> void:
	activate_powerup(kind)

func _on_shield_absorbed() -> void:
	var shake_ok := bool(SaveManager.data.get("screen_shake", true))
	_shake_amount = 0.0 if not shake_ok else (3.0 if bool(SaveManager.data.get("reduced_motion", false)) else 7.0)
	_hud.set_powerup_status(_player.get_shield_remaining(), PlayerController.SHIELD_DURATION, _magnet_timer, MAGNET_DURATION, _warp_timer, TIME_WARP_DURATION)

func _on_star_collected(star_index: int) -> void:
	if star_index >= 0 and star_index < 3 and not _run_stars[star_index]:
		_run_stars[star_index] = true
		_hud.set_star_collected(star_index)
		DailyManager.on_stars_collected(1)
		WeeklyManager.on_stars_collected(1)

func _on_coin_collected(amount: int) -> void:
	_run_coins += amount
	_hud.set_coins(_run_coins)
	if _player != null:
		_player.trigger_coin_flash()
	DailyManager.on_coins_collected(amount)
	WeeklyManager.on_coins_collected(amount)

func _on_player_died() -> void:
	if _is_ended:
		return
	_is_ended = true
	_is_running = false
	_died_in_session = true
	_run_deaths += 1
	_magnet_timer = 0.0
	_warp_timer = 0.0
	GameManager.reset_hazard_time_scale()
	if _warp_overlay != null:
		_warp_overlay.color.a = 0.0
	_active_pointers.clear()
	_player.set_touch_held(false)
	var shake_ok := bool(SaveManager.data.get("screen_shake", true))
	_shake_amount = 0.0 if not shake_ok else (4.0 if bool(SaveManager.data.get("reduced_motion", false)) else 11.0)
	SaveManager.record_stat_death()
	SaveManager.record_stat_playtime(_run_time)
	DailyManager.on_run_survived(_run_time)

	# Still bank any coins collected during the attempt!
	if _run_coins > 0:
		SaveManager.add_coins(_run_coins, true)
		AchievementManager.on_coins_or_powerup_changed()

	var progress := clampf((_player.global_position.x - 150.0) / maxf(1.0, _level.level_length - 150.0), 0.0, 0.99)
	await get_tree().create_timer(0.42).timeout
	_gameover_menu.show_failure(progress)

func _on_portal_reached(_portal_pos: Vector2) -> void:
	if _is_ended:
		return
	_is_ended = true
	_is_running = false
	_magnet_timer = 0.0
	_warp_timer = 0.0
	GameManager.reset_hazard_time_scale()
	if _warp_overlay != null:
		_warp_overlay.color.a = 0.0
	_active_pointers.clear()
	_player.set_touch_held(false)
	_hud.set_progress(1.0)
	_hud.set_powerup_status(0.0, PlayerController.SHIELD_DURATION, 0.0, MAGNET_DURATION, 0.0, TIME_WARP_DURATION)

	var stars_count := 0
	for s in _run_stars:
		if s:
			stars_count += 1

	var par_time := float(_level_info["par_time"])
	var criteria := [
		true,                     # Star 1: Complete the level
		stars_count == 3,         # Star 2: Collect all 3 Energy Stars
		_run_time <= par_time,    # Star 3: Beat target completion time
	]

	var earned_rating := 0
	for c in criteria:
		if c:
			earned_rating += 1

	var level_num := int(_level_info["num"])
	var is_daily := bool(_level_info.get("is_daily_adventure", false))
	SaveManager.record_stat_playtime(_run_time)

	if is_daily:
		var dres := DailyAdventureManager.record_daily_completion(level_num, _run_time, stars_count, _run_coins, _died_in_session)
		var ztw_d := create_tween()
		ztw_d.tween_property(_camera, "zoom", Vector2(1.06, 1.06), 0.35).set_ease(Tween.EASE_OUT)
		await get_tree().create_timer(0.55).timeout
		_complete_menu.show_daily_results(_level_info, dres, _run_time)
		return

	var first_clear := not SaveManager.is_level_completed(level_num)
	var bonus := int(_level_info["bonus_coins"]) if first_clear else 5
	var total_earned := _run_coins + bonus

	var result := SaveManager.record_level_completion(level_num, _run_time, _run_stars, criteria, total_earned)
	DailyManager.on_run_survived(_run_time)
	DailyManager.on_level_completed(earned_rating, _died_in_session, _used_shield_this_run)
	WeeklyManager.on_level_completed(_died_in_session, bool(result.get("world_cleared", false)))
	AchievementManager.on_level_completed(level_num, earned_rating, _run_time <= par_time, _died_in_session)

	# Celebratory gentle zoom pulse
	var ztw := create_tween()
	ztw.tween_property(_camera, "zoom", Vector2(1.06, 1.06), 0.35).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(0.55).timeout
	_complete_menu.show_results(
		_level_info,
		_run_time,
		stars_count,
		criteria,
		total_earned,
		bonus,
		bool(result["is_new_best"]),
		LevelManager.has_next_level(level_num),
		int(result.get("xp_earned", 0)),
		bool(result.get("leveled_up", false)),
		int(result.get("new_level", 1)),
		bool(result.get("world_cleared", false)),
		_run_deaths
	)

func _toggle_pause() -> void:
	if get_tree().paused:
		_resume_game()
	else:
		_active_pointers.clear()
		_player.set_touch_held(false)
		AudioManager.set_thrust_active(false)
		get_tree().paused = true
		_pause_menu.open_menu()

func _resume_game() -> void:
	_active_pointers.clear()
	if _player != null:
		_player.set_touch_held(false)
	_pause_menu.hide()
	get_tree().paused = false

func _show_world_intro_banner(level_num: int, theme: Dictionary) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 30
	add_child(layer)

	var p_col: Color = theme["primary"]
	var s_col: Color = theme["secondary"]
	var banner := PanelContainer.new()
	banner.position = Vector2(54, 166)
	banner.size = Vector2(432, 74)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bs := UITheme.make_panel_style(Color(0.03, 0.05, 0.14, 0.86), p_col, 20, 2, 0.35)
	bs.content_margin_left = 18
	bs.content_margin_right = 18
	bs.content_margin_top = 10
	bs.content_margin_bottom = 10
	banner.add_theme_stylebox_override("panel", bs)
	layer.add_child(banner)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(vb)

	var top_lbl := Label.new()
	var disp_title := str(_level_info.get("name", theme["title"]))
	if bool(_level_info.get("is_daily_adventure", false)):
		top_lbl.text = "DAY %03d  •  %s" % [level_num, disp_title]
	else:
		top_lbl.text = "LEVEL %02d  •  %s" % [level_num, disp_title]
	top_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_lbl.add_theme_font_size_override("font_size", 18)
	top_lbl.add_theme_color_override("font_color", p_col.lightened(0.25))
	vb.add_child(top_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = str(_level_info.get("subtitle", theme["tagline"])).to_upper()
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", s_col.lightened(0.35))
	vb.add_child(sub_lbl)

	var reduced := bool(SaveManager.data.get("reduced_motion", false))
	banner.modulate.a = 0.0
	var start_x := banner.position.x
	if not reduced:
		banner.position.x = start_x - 24.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(banner, "modulate:a", 1.0, 0.28).set_ease(Tween.EASE_OUT)
	if not reduced:
		tw.tween_property(banner, "position:x", start_x, 0.34).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.chain().tween_interval(1.45)
	tw.chain().tween_property(banner, "modulate:a", 0.0, 0.40).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func():
		if is_instance_valid(layer):
			layer.queue_free()
	)

func _show_new_world_intro(world_id: int, theme: Dictionary) -> void:
	var wm := WorldThemes.get_world_meta(world_id)
	var p_col: Color = wm["primary"]
	var layer := CanvasLayer.new()
	layer.layer = 35
	add_child(layer)

	var card := PanelContainer.new()
	card.position = Vector2(40, 290)
	card.size = Vector2(460, 148)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cs := UITheme.make_panel_style(Color(0.03, 0.05, 0.14, 0.94), p_col, 24, 3, 0.55)
	cs.content_margin_left = 22
	cs.content_margin_right = 22
	cs.content_margin_top = 18
	cs.content_margin_bottom = 18
	card.add_theme_stylebox_override("panel", cs)
	layer.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6)
	card.add_child(vb)

	var wnum := Label.new()
	wnum.text = "NEW WORLD UNLOCKED  •  WORLD %02d" % world_id
	wnum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wnum.add_theme_font_size_override("font_size", 12)
	wnum.add_theme_color_override("font_color", p_col.lightened(0.25))
	vb.add_child(wnum)

	var wname := Label.new()
	wname.text = str(wm["name"])
	wname.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wname.add_theme_font_size_override("font_size", 28)
	wname.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	vb.add_child(wname)

	var wsub := Label.new()
	wsub.text = "LEVELS %s  •  %s" % [str(wm["range"]), str(wm["tagline"]).to_upper()]
	wsub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wsub.add_theme_font_size_override("font_size", 12)
	wsub.add_theme_color_override("font_color", Color(theme["secondary"]).lightened(0.3))
	vb.add_child(wsub)

	AudioManager.play_sfx("unlock", 0.0, 0.72)
	card.modulate.a = 0.0
	card.scale = Vector2(0.88, 0.88)
	card.pivot_offset = card.size * 0.5
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(card, "modulate:a", 1.0, 0.30)
	tw.tween_property(card, "scale", Vector2.ONE, 0.32).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.chain().tween_interval(1.85)
	tw.chain().tween_property(card, "modulate:a", 0.0, 0.40)
	tw.chain().tween_callback(func():
		if is_instance_valid(layer):
			layer.queue_free()
	)

func _on_next_level() -> void:
	var num := int(_level_info["num"])
	if LevelManager.has_next_level(num):
		GameManager.start_level(num + 1)
	else:
		GameManager.go_to_main_menu()
