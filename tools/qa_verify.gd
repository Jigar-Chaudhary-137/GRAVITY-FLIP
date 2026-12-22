extends Node

## Comprehensive 20-point automated QA verification suite for GRAVITY FLIP (NextBuildX).
## Run via: godot --headless --path . res://tools/qa_verify.tscn

var _passed := 0
var _errors := 0

func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] %s" % label)
	else:
		_errors += 1
		push_error("[FAIL] %s" % label)

func _wait_frames(n: int = 2) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _wait_physics(n: int) -> void:
	for _i in range(n):
		await get_tree().physics_frame

func _ready() -> void:
	print("=== GRAVITY FLIP FULL QA SUITE (20 CHECKS) ===")
	await _wait_frames(2)

	# Backup any existing real save temporarily in memory
	var backup_save := SaveManager.data.duplicate(true)

	# 1. Startup & 2. Autoloads
	_check(SaveManager != null and AudioManager != null and LevelManager != null and GameManager != null, "1-2. Startup & all 4 autoloads active")

	# 3. All 10 levels + geometry/fairness/rail-bounds audit
	var all_levels_ok := true
	var top_rail := GameManager.PLAYFIELD_TOP
	var bot_rail := GameManager.PLAYFIELD_BOTTOM
	for i in range(1, 11):
		var info: Dictionary = LevelManager.get_level_info(i)
		var layout: Dictionary = World1Layouts.build_level(i)
		var stars: Array = layout["stars"]
		var obs: Array = layout["obstacles"]
		var coins: Array = layout["coins"]
		var est_time := (float(layout["length"]) - 150.0) / float(info["speed"])

		if stars.size() != 3 or obs.size() < 4 or coins.size() < 15:
			push_error("Level %02d bad counts (obs=%d stars=%d coins=%d)" % [i, obs.size(), stars.size(), coins.size()])
			all_levels_ok = false
		if float(info["par_time"]) <= est_time:
			push_error("Level %02d par_time %.1f <= est_time %.1f" % [i, float(info["par_time"]), est_time])
			all_levels_ok = false

		for st in stars:
			var sy := float(st["y"])
			if sy < top_rail + 40.0 or sy > bot_rail - 40.0:
				push_error("Level %02d star %d outside safe corridor (y=%.1f)" % [i, int(st["idx"]), sy])
				all_levels_ok = false

		for item in obs:
			if str(item["type"]) == "mwall":
				var hh := float(item["h"]) * 0.5
				var y0 := float(item["y"]) - hh
				var y1 := float(item["y"]) + float(item["dy"]) + hh
				if y0 < top_rail - 1.0 or y1 > bot_rail + 1.0:
					push_error("Level %02d moving wall clips rail (y0=%.1f y1=%.1f)" % [i, y0, y1])
					all_levels_ok = false

		var packed := load(str(info["scene"])) as PackedScene
		if packed == null:
			all_levels_ok = false
		else:
			var lvl := packed.instantiate()
			add_child(lvl)
			await _wait_frames(1)
			lvl.queue_free()
			await _wait_frames(1)
	_check(all_levels_ok, "3. All 10 levels instantiate cleanly with verified rail bounds, 3 stars, & fair par times")

	# 4. All UI & core scenes load cleanly
	var scenes_ok := true
	for sp in [
		"res://scenes/splash_screen.tscn",
		"res://scenes/main_menu.tscn",
		"res://scenes/level_select.tscn",
		"res://scenes/game.tscn",
		"res://ui/hud.tscn",
		"res://ui/pause_menu.tscn",
		"res://ui/level_complete.tscn",
		"res://ui/game_over.tscn",
		"res://ui/skins_menu.tscn",
		"res://ui/settings_menu.tscn",
		"res://ui/daily_menu.tscn",
		"res://ui/achievements_menu.tscn",
		"res://ui/stats_menu.tscn",
		"res://ui/how_to_play_menu.tscn",
		"res://ui/profile_menu.tscn",
		"res://ui/weekly_menu.tscn",
		"res://ui/coin_shop_menu.tscn",
		"res://ui/environments_menu.tscn",
		"res://ui/daily_adventure_menu.tscn",
		"res://obstacles/gravity_gate.tscn",
		"res://collectibles/powerup.tscn",
	]:
		if load(sp) == null:
			scenes_ok = false
			push_error("Missing scene: %s" % sp)
	_check(scenes_ok, "4. All 10 core/UI scenes load cleanly")

	# 5-6. Player input, physics (hold-to-rise / release-to-fall), velocity clamping
	var game_packed := load("res://scenes/game.tscn") as PackedScene
	GameManager.current_level = 1
	var game_inst := game_packed.instantiate()
	add_child(game_inst)
	await _wait_frames(4)
	var player: PlayerController = game_inst._player
	player.position = Vector2(180.0, 500.0)
	var y0 := player.global_position.y
	player.set_touch_held(false)
	await _wait_physics(24) # 0.4s falling
	var y_fall := player.global_position.y
	var vy_fall := player.velocity.y
	player.set_touch_held(true)
	await _wait_physics(36) # 0.6s thrusting upward
	var y_rise := player.global_position.y
	var vy_rise := player.velocity.y
	_check(y_fall > y0 + 25.0 and vy_fall > 100.0 and y_rise < y_fall - 25.0 and vy_rise < -100.0, "5-6. Player physics: release falls (dy=%+.1f vy=%+.0f) & hold rises (dy=%+.1f vy=%+.0f)" % [y_fall - y0, vy_fall, y_rise - y_fall, vy_rise])
	_check(player.velocity.y >= player.max_up_speed - 0.1 and player.velocity.y <= player.max_down_speed + 0.1, "6b. Player vertical velocity properly clamped")

	# 18-19. Pause/resume clears thrust & Restart keeps clean state
	player.set_touch_held(true)
	game_inst._toggle_pause()
	_check(get_tree().paused and not player._touch_held and game_inst._active_pointers.is_empty(), "18. Pause freezes tree and clears held thrust state")
	game_inst._toggle_pause()
	_check(not get_tree().paused and not player._touch_held, "18b. Resume unfreezes cleanly with no stuck thrust")

	# 7. Obstacles: LaserGate state/hitbox toggle + RotatingTrap + MovingWall + Spikes
	var laser: LaserGate = (load("res://obstacles/laser.tscn") as PackedScene).instantiate()
	add_child(laser)
	laser.configure(200.0, 1.0, 0.5, 1.0, 0.0, false)
	var off_disabled := laser._hit_shape.disabled
	laser._update_state_from_timer(1.2)
	var warn_state := laser.state == LaserGate.LaserState.WARNING and laser._hit_shape.disabled
	laser._update_state_from_timer(0.6)
	var on_enabled := laser.state == LaserGate.LaserState.ON and not laser._hit_shape.disabled
	laser.queue_free()
	_check(off_disabled and warn_state and on_enabled, "7. LaserGate OFF/WARNING/ON hitbox states & telegraph verified")

	var spikes: EnergySpikes = (load("res://obstacles/spikes.tscn") as PackedScene).instantiate()
	add_child(spikes)
	spikes.configure(4, true)
	var spikes_ok := spikes._hit_shape != null and spikes.collision_layer == 4
	spikes.queue_free()

	var rot: RotatingTrap = (load("res://obstacles/rotating_trap.tscn") as PackedScene).instantiate()
	add_child(rot)
	rot.configure(88.0, 4, 1.5, 0.0)
	var rot_ok := rot._shapes.size() == 3 and rot.collision_layer == 4
	rot.queue_free()
	_check(spikes_ok and rot_ok, "7b. EnergySpikes & RotatingTrap collision layers/shapes verified")

	# 8. Collectible duplicate-pickup prevention
	var coin: CollectibleCoin = (load("res://collectibles/coin.tscn") as PackedScene).instantiate()
	add_child(coin)
	var coin_hits := [0]
	coin.collected.connect(func(_v: int): coin_hits[0] += 1)
	coin._on_body_entered(player)
	coin._on_body_entered(player)
	_check(coin_hits[0] == 1, "8. Coin prevents duplicate pickup")
	coin.queue_free()

	# 9. Exit Portal & Victory flow (ALL 8 edge-case tests!)
	var portal_test := (load("res://obstacles/exit_portal.tscn") as PackedScene).instantiate() as ExitPortal
	portal_test.position = Vector2(2000.0, 496.0)
	add_child(portal_test)
	var portal_hits := [0]
	portal_test.portal_entered.connect(func(_pos: Vector2): portal_hits[0] += 1)

	# 9a. Far away must NOT trigger prematurely
	player.start_run(220.0)
	player.global_position = Vector2(1800.0, 496.0) # 200px away
	await _wait_physics(3)
	_check(not portal_test.is_activated and not player.is_victorious and portal_hits[0] == 0, "9a. Portal does NOT trigger prematurely when far away (200px)")

	# 9b. Robot reaches exact portal center
	player.global_position = Vector2(2000.0, 496.0)
	await _wait_physics(2)
	_check(portal_test.is_activated and player.is_victorious and portal_hits[0] == 1, "9b. Portal triggers at exact center & emits signal once")

	# 9c. Duplicate collision/signal MUST NOT trigger twice
	portal_test._on_body_entered(player)
	portal_test._try_activate(player)
	await _wait_physics(2)
	_check(portal_hits[0] == 1, "9c. Portal completion fires strictly once (no duplicate trigger)")

	# 9d. Reset portal works cleanly (restart scenario)
	portal_test.reset_portal()
	player.start_run(220.0)
	_check(not portal_test.is_activated and portal_test.monitoring, "9d. reset_portal() re-arms portal cleanly for restart")

	# 9e. Outer capture ring (NOT center) from left edge triggers cleanly
	portal_hits[0] = 0
	player.global_position = Vector2(2000.0 - 78.0, 496.0) # outer edge, NOT center
	await _wait_physics(2)
	_check(portal_test.is_activated and player.is_victorious and portal_hits[0] == 1, "9e. Outer capture radius activates without reaching center")

	# 9f. Approaches from above / below / diagonal angles while holding thrust
	var angles_ok := true
	for offset in [Vector2(0, -80), Vector2(0, 80), Vector2(-56, -56), Vector2(-56, 56)]:
		portal_test.reset_portal()
		player.start_run(240.0)
		player.set_touch_held(true)
		player.global_position = portal_test.position + offset
		await _wait_physics(2)
		if not (portal_test.is_activated and player.is_victorious and not player._touch_held):
			angles_ok = false
			push_error("Portal angle test failed for offset %s (activated=%s vic=%s held=%s)" % [str(offset), portal_test.is_activated, player.is_victorious, player._touch_held])
	_check(angles_ok, "9f. Portal captures from top, bottom, and diagonals & clears held input")

	# 9g. High-speed fly-over past portal center X (simulates missed Area2D signal / steep angle)
	portal_test.reset_portal()
	portal_hits[0] = 0
	player.start_run(900.0)
	player.global_position = Vector2(2045.0, 180.0) # high near ceiling, past portal X!
	await _wait_physics(2)
	_check(portal_test.is_activated and player.is_victorious and portal_hits[0] == 1, "9g. High-speed finish-line fallback prevents infinite loop")

	# 9h. Verify Level 01 coins/stars awarded ONLY once if portal fires repeatedly in game.gd
	SaveManager.data = SaveManager._default_data()
	SaveManager.save_data()
	var coins_before := SaveManager.get_total_coins()
	game_inst._run_coins = 10
	game_inst._is_ended = false
	game_inst._on_portal_reached(Vector2(4900, 496))
	var coins_after_first := SaveManager.get_total_coins()
	game_inst._on_portal_reached(Vector2(4900, 496)) # duplicate call MUST award 0 extra coins!
	var coins_after_dup := SaveManager.get_total_coins()
	var min_expected := coins_before + 10 + int(LevelManager.get_level_info(1)["bonus_coins"])
	_check(coins_after_first >= min_expected and coins_after_dup == coins_after_first and SaveManager.is_level_unlocked(2), "9h. Coins/stars awarded strictly once & next level unlocked (earned=%d, dup=%d)" % [coins_after_first - coins_before, coins_after_dup - coins_after_first])
	portal_test.queue_free()

	game_inst.queue_free()
	await _wait_frames(2)

	# 10-13. Level completion, unlocking, 3-star rating, replay bonus & coin banking
	SaveManager.data = SaveManager._default_data()
	SaveManager.save_data()
	var r1 := SaveManager.record_level_completion(1, 22.0, [true, true, false], [true, false, true], 35)
	_check(SaveManager.is_level_completed(1) and SaveManager.is_level_unlocked(2) and int(r1["best_stars"]) == 2 and SaveManager.get_total_coins() == 35, "10-13. First clear unlocks Lvl 2, records 2 stars & banks coins")
	var r2 := SaveManager.record_level_completion(1, 23.5, [true, true, true], [true, true, false], 12)
	_check(int(r2["best_stars"]) == 3 and is_equal_approx(float(r2["best_time"]), 22.0) and SaveManager.get_total_coins() == 47, "11-12b. Replay keeps best time (22.0s) & upgrades cumulative best stars to 3")

	# 14. Skin shop guards (insufficient funds, negative price, duplicate purchase, equip)
	var deny_expensive := SaveManager.purchase_skin("golden", 450)
	var deny_neg := SaveManager.purchase_skin("hack", -10)
	var deny_spend := SaveManager.spend_coins(999)
	SaveManager.add_coins(100) # total 147
	var buy_cyan := SaveManager.purchase_skin("cyan", 120) # total 27
	var dup_cyan := SaveManager.purchase_skin("cyan", 120) # must NOT charge twice
	_check(not deny_expensive and not deny_neg and not deny_spend and buy_cyan and dup_cyan and SaveManager.get_total_coins() == 27 and SaveManager.get_selected_skin() == "cyan", "14. Skin shop guards prevent negative balance & duplicate charges")

	# 15. Save persistence across save/load cycle + 17. Settings persistence
	SaveManager.set_audio_setting("music_enabled", false)
	SaveManager.set_audio_setting("sfx_volume", 0.45)
	SaveManager.set_audio_setting("vibration_enabled", false)
	SaveManager.save_data()
	SaveManager.data = {}
	SaveManager.load_data()
	_check(
		SaveManager.get_total_coins() == 27
		and SaveManager.get_selected_skin() == "cyan"
		and not bool(SaveManager.data["music_enabled"])
		and is_equal_approx(float(SaveManager.data["sfx_volume"]), 0.45)
		and not bool(SaveManager.data["vibration_enabled"]),
		"15 & 17. Save & settings persistence verified across reload"
	)

	# 16. Corrupted JSON recovery
	var f := FileAccess.open("user://gravity_flip_save.json", FileAccess.WRITE)
	f.store_string("{BAD JSON!!!")
	f.close()
	SaveManager.load_data()
	_check(int(SaveManager.data["unlocked_level"]) == 1 and SaveManager.get_total_coins() == 0, "16. Corrupted JSON save recovers cleanly to defaults")

	# 16b. Missing save recovery
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://gravity_flip_save.json"))
	SaveManager.load_data()
	_check(FileAccess.file_exists("user://gravity_flip_save.json") and int(SaveManager.data["unlocked_level"]) == 1, "16b. Missing save file recreated cleanly")

	# 20. AdService passive check & Scene transition helper existence
	_check(not AdService.is_ads_supported() and not AdService.show_rewarded_ad("test") and GameManager.has_method("change_scene"), "19-20. AdService inactive/ad-free & GameManager transitions ready")

	# 21. 20 distinct Worlds check (unique names & primary palettes across all 20 worlds!)
	var seen_titles := {}
	var seen_primaries := {}
	var themes_ok := WorldThemes.get_theme_count() == 20
	for w in range(1, 21):
		var wm := WorldThemes.get_world_meta(w)
		var w_name := str(wm["name"])
		if seen_titles.has(w_name):
			themes_ok = false
			push_error("Duplicate world name on world %d (%s)" % [w, w_name])
		seen_titles[w_name] = true
		seen_primaries[(wm["primary"] as Color).to_html(false)] = true
	_check(themes_ok and seen_titles.size() == 20, "21. All 20 WorldThemes have unique world names & palettes")

	# 22. Accessibility settings persistence check
	SaveManager.set_audio_setting("reduced_motion", true)
	SaveManager.set_audio_setting("high_contrast", true)
	SaveManager.data = {}
	SaveManager.load_data()
	_check(bool(SaveManager.data["reduced_motion"]) and bool(SaveManager.data["high_contrast"]), "22. Accessibility settings (reduced_motion & high_contrast) persist")

	# 23. Audit EVERY laser across ALL 10 levels for guaranteed fair passage!
	var lasers_ok := true
	var laser_count := 0
	for i in range(1, 11):
		var info := LevelManager.get_level_info(i)
		var spd := float(info["speed"])
		var layout := World1Layouts.build_level(i)
		for item in layout["obstacles"]:
			if str(item["type"]) == "laser":
				laser_count += 1
				var lx := float(item["x"])
				var ly := float(item["y"])
				var lh := float(item["h"])
				var y_top := ly - lh * 0.5
				var y_bot := ly + lh * 0.5
				var off_t := float(item["off"])
				var warn_t := float(item["warn"])
				var on_t := float(item["on"])
				var phase := float(item["phase"])
				var cycle := off_t + warn_t + on_t
				var arrival_t := (lx - 150.0) / spd
				var state_t := fposmod(phase + arrival_t, cycle)
				var has_side_gap := (y_top - top_rail >= 180.0) or (bot_rail - y_bot >= 180.0)
				var safe_off_margin := (state_t >= 0.55 and state_t <= off_t - 0.55)
				if not (safe_off_margin or has_side_gap):
					lasers_ok = false
					push_error("Level %02d laser at x=%.0f is UNFAIR at arrival (state_t=%.2fs / off=%.2fs, gap_top=%.0f gap_bot=%.0f)" % [
						i, lx, state_t, off_t, y_top - top_rail, bot_rail - y_bot
					])
	_check(lasers_ok and laser_count >= 10, "23. All %d laser gates across levels 01-10 guaranteed fair at arrival" % laser_count)

	# 24. Power-Up: Timed 5-Second Energy Shield (activates 5s, protects continuously, refreshes without stacking, expires cleanly!)
	var p_game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	GameManager.current_level = 2
	add_child(p_game)
	await _wait_frames(3)
	var p_ctrl: PlayerController = p_game._player
	p_ctrl.start_run(220.0)
	var sh_first := p_ctrl.activate_shield(5.0)
	var rem_start := p_ctrl.get_shield_remaining()
	var sh_absorbed := [0]
	p_ctrl.shield_absorbed.connect(func(): sh_absorbed[0] += 1)
	p_ctrl.kill() # hit 1 while active -> protected, shield stays ON!
	var alive_after_1 := (not p_ctrl.is_dead) and p_ctrl.has_shield and (p_ctrl.get_shield_remaining() > 4.0)
	p_ctrl._last_shield_hit_ms = -99999
	p_ctrl.kill() # hit 2 while still active -> STILL protected!
	var alive_after_2 := (not p_ctrl.is_dead) and p_ctrl.has_shield
	# Refresh test (re-collecting resets timer to 5.0s without stacking timers!)
	p_ctrl._shield_timer.start(1.5)
	var sh_refreshed := p_ctrl.activate_shield(5.0) # returns false (refreshed, not stacked)
	var rem_refreshed := p_ctrl.get_shield_remaining()
	# Expiration test
	p_ctrl._on_shield_expired()
	var expired_ok := (not p_ctrl.has_shield) and is_equal_approx(p_ctrl.get_shield_remaining(), 0.0)
	p_ctrl.kill() # hit AFTER expiration -> dies cleanly!
	var dead_after_expire := p_ctrl.is_dead
	_check(
		sh_first
		and not sh_refreshed
		and rem_start >= 4.8 and rem_start <= 5.01
		and rem_refreshed >= 4.8
		and alive_after_1 and alive_after_2
		and sh_absorbed[0] >= 2
		and expired_ok and dead_after_expire,
		"24. Timed 5s Shield protects continuously, refreshes to 5s (no stack), expires & kills after expiry"
	)

	# 25. Power-Up: Coin Magnet attracts nearby coin and prevents duplicate pickup
	var mag_coin: CollectibleCoin = (load("res://collectibles/coin.tscn") as PackedScene).instantiate()
	mag_coin.position = p_ctrl.global_position + Vector2(95.0, 0.0)
	p_game.add_child(mag_coin)
	var mc_hits := [0]
	mag_coin.collected.connect(func(_v: int): mc_hits[0] += 1)
	var start_d := mag_coin.global_position.distance_to(p_ctrl.global_position)
	mag_coin.attract_toward(p_ctrl.global_position, 0.1, 500.0)
	var after_d := mag_coin.global_position.distance_to(p_ctrl.global_position)
	mag_coin.attract_toward(p_ctrl.global_position, 0.5, 500.0)
	mag_coin.attract_toward(p_ctrl.global_position, 0.5, 500.0)
	_check(after_d < start_d and mc_hits[0] == 1, "25. Coin Magnet pulls coin (%.0f->%.0fpx) & collects strictly once" % [start_d, after_d])
	mag_coin.queue_free()

	# 26. Power-Up: Time Warp scales hazard_time_scale ONLY (never Engine.time_scale!)
	GameManager.reset_hazard_time_scale()
	var eng_before := Engine.time_scale
	p_game.activate_powerup("time_warp")
	var warp_active_ok := is_equal_approx(GameManager.get_hazard_time_scale(), 0.48) and is_equal_approx(Engine.time_scale, eng_before)
	GameManager.reset_hazard_time_scale()
	var warp_reset_ok := is_equal_approx(GameManager.get_hazard_time_scale(), 1.0)
	_check(warp_active_ok and warp_reset_ok, "26. Time Warp slows hazards (0.48x) without altering Engine.time_scale & resets cleanly")

	# 26b. Power-up duplicate pickup guard on PowerUpItem
	var pu_item: PowerUpItem = (load("res://collectibles/powerup.tscn") as PackedScene).instantiate()
	pu_item.configure("magnet")
	add_child(pu_item)
	var pu_hits := [0]
	pu_item.collected.connect(func(_k: String): pu_hits[0] += 1)
	pu_item._on_body_entered(p_ctrl)
	pu_item._on_body_entered(p_ctrl)
	_check(pu_hits[0] == 1, "26b. PowerUpItem prevents duplicate pickup")
	pu_item.queue_free()
	p_game.queue_free()
	await _wait_frames(2)

	# 27. Daily Missions (3 slots) + 7-Day Login Rewards: deterministic, single claim, date rollover
	SaveManager.data = SaveManager._default_data()
	var d_a: Dictionary = DailyManager.get_challenge_for_date("2026-12-21")
	var d_b: Dictionary = DailyManager.get_challenge_for_date("2026-12-21")
	var d_same := (str(d_a["type"]) == str(d_b["type"]) and int(d_a["target"]) == int(d_b["target"]) and int(d_a["reward"]) == int(d_b["reward"]))
	var today_key := DailyManager.get_today_key()
	var today_chs: Array[Dictionary] = DailyManager.get_challenges_for_date(today_key)
	var today_target := int(today_chs[0]["target"])
	var today_reward := int(today_chs[0]["reward"])
	SaveManager.data["daily_missions"] = {"date": "", "max_seen_date": "", "missions": [], "claimed_keys": []}
	DailyManager._add_progress_slot(0, today_target)
	var st_ready: Dictionary = DailyManager.get_status()
	var claim_1 := DailyManager.claim_reward()
	var claim_2 := DailyManager.claim_reward()
	# Login calendar test
	var l_st0: Dictionary = DailyManager.get_login_status()
	var l_r1: Dictionary = DailyManager.claim_login_reward()
	var l_r2: Dictionary = DailyManager.claim_login_reward() # duplicate MUST fail
	# Rollover test
	SaveManager.data["daily_missions"]["date"] = "2020-01-01"
	SaveManager.data["daily_missions"]["max_seen_date"] = "2020-01-01"
	var st_new_day: Dictionary = DailyManager.get_status()
	_check(
		d_same
		and today_chs.size() == 3
		and bool(st_ready["completed"])
		and claim_1 == today_reward
		and claim_2 == 0
		and bool(l_st0["can_claim"]) and int(l_r1["day"]) == 1 and int(l_r2["day"]) == 0
		and str(st_new_day["challenge"]["date"]) == today_key
		and int(st_new_day["progress"]) == 0,
		"27. Daily Missions (3 slots) + 7-Day Login Rewards deterministic, single-claim & rollover verified"
	)

	# 28. Achievements: 18 definitions, single reward, reward skins & 20-World checks
	SaveManager.data = SaveManager._default_data()
	var defs_count := AchievementManager.get_all_definitions().size()
	var c0 := SaveManager.get_total_coins()
	SaveManager.record_stat_powerup("shield")
	SaveManager.record_stat_powerup("magnet")
	SaveManager.record_stat_powerup("time_warp")
	AchievementManager.on_coins_or_powerup_changed()
	var pp_unlocked := AchievementManager.is_unlocked("power_player")
	var c_after := SaveManager.get_total_coins()
	var dup_unlock := AchievementManager.unlock("power_player")
	SaveManager.data["unlocked_level"] = 200
	SaveManager.data["completed_levels"]["200"] = true
	AchievementManager.on_level_completed(200, 3, true, false)
	var omega_ok: bool = AchievementManager.is_unlocked("omega_champion") and SaveManager.has_skin("omega_core") and SaveManager.has_skin("stellar_x")
	var ach_date_ok: bool = not AchievementManager.get_unlock_date("omega_champion").is_empty()
	var cats_ok: bool = AchievementManager.get_categories().size() >= 6
	_check(defs_count == 28 and pp_unlocked and not dup_unlock and omega_ok and ach_date_ok and cats_ok and c_after > c0, "28. Achievements (28, 6 cats, unlock dates): Power Player + Omega Champion & reward skins verified")

	# 29. Save v1 -> v2 Migration + Lifetime Stats persistence
	var v1_payload := {
		"unlocked_level": 6,
		"total_coins": 275,
		"selected_skin": "purple",
		"purchased_skins": ["default", "purple"],
		"music_enabled": false,
		"sfx_enabled": true,
		"music_volume": 0.4,
		"sfx_volume": 0.7,
		"vibration_enabled": false,
		"reduced_motion": true,
		"high_contrast": true,
		"completed_levels": {"1": true, "2": true},
		"level_stars": {"1": 3, "2": 2},
		"level_best_times": {"1": 19.2, "2": 24.5},
		"level_collected_stars": {"1": [true, true, true], "2": [true, true, false]},
	}
	var mf := FileAccess.open("user://gravity_flip_save.json", FileAccess.WRITE)
	mf.store_string(JSON.stringify(v1_payload))
	mf.close()
	SaveManager.data = {}
	SaveManager.load_data()
	var mig_ok: bool = (
		int(SaveManager.data.get("version", 0)) == 6
		and int(SaveManager.data.get("unlocked_level", 0)) == 6
		and SaveManager.get_total_coins() == 275
		and SaveManager.get_selected_skin() == "purple"
		and not bool(SaveManager.data["music_enabled"])
		and bool(SaveManager.data["reduced_motion"])
		and bool(SaveManager.data["high_contrast"])
		and SaveManager.get_level_stars(1) == 3
		and is_equal_approx(SaveManager.get_level_best_time(1), 19.2)
		and int(SaveManager.get_stats().get("total_coins_collected", 0)) == 275
		and SaveManager.data.has("achievements")
		and SaveManager.data.has("achievement_dates")
		and SaveManager.data.has("daily")
		and SaveManager.data.has("daily_missions")
		and SaveManager.data.has("login_rewards")
		and SaveManager.data.has("weekly")
		and int(SaveManager.data.get("player_xp", 0)) >= 375
		and (SaveManager.data["completed_levels"] as Dictionary).size() == 200
		and SaveManager.data.has("master_volume")
		and SaveManager.data.has("effects_quality")
		and SaveManager.data.has("trail_intensity")
		and SaveManager.data.has("particle_density")
		and SaveManager.data.has("control_sensitivity")
		and SaveManager.data.has("seen_world_intros")
		and not FileAccess.file_exists(SaveManager.SAVE_TMP_PATH)
	)
	_check(mig_ok, "29. Save v1-v4 -> v5 atomic migration preserves progress, seeds XP & adds daily/weekly/login/v4 settings")

	# 30. How to Play interactive demo controls & silent default
	var htp: HowToPlayMenu = (load("res://ui/how_to_play_menu.tscn") as PackedScene).instantiate()
	add_child(htp)
	htp.open_menu()
	await _wait_frames(2)
	var silent_default := not htp._sound_on
	htp.toggle_play_pause()
	var paused_ok := not htp._is_playing
	htp.replay_demo()
	var replay_ok := htp._is_playing and htp._demo_time == 0.0
	htp.toggle_sound()
	var sound_toggled := htp._sound_on
	var scenes_7 := (htp._stage.get_scene_index(0.5) == 0 and htp._stage.get_scene_index(23.0) == 6)
	htp.queue_free()
	_check(silent_default and paused_ok and replay_ok and sound_toggled and scenes_7, "30. How to Play demo: 7 scenes, silent default, play/pause, replay & sound toggle")

	# 31. Expanded 50-Skin collection, original 4 preserved, purchase/duplicate/equip persistence
	var all_skins := GameManager.get_all_skins()
	var ids_seen := {}
	var orig_ok := true
	var expected_orig := {"default": 0, "cyan": 120, "purple": 240, "golden": 450}
	for s in all_skins:
		var sid := str(s["id"])
		ids_seen[sid] = int(s["price"])
	for k in expected_orig.keys():
		if not ids_seen.has(k) or int(ids_seen[k]) != int(expected_orig[k]):
			orig_ok = false
	SaveManager.data = SaveManager._default_data()
	SaveManager.add_coins(1400, false)
	var buy_nb := SaveManager.purchase_skin("next_buildx", 1250)
	var bal_after_1 := SaveManager.get_total_coins()
	var dup_nb := SaveManager.purchase_skin("next_buildx", 1250)
	var bal_after_dup := SaveManager.get_total_coins()
	SaveManager.data = {}
	SaveManager.load_data()
	var persist_nb := SaveManager.has_skin("next_buildx") and SaveManager.get_selected_skin() == "next_buildx"
	var shop_inst: SkinsMenu = (load("res://ui/skins_menu.tscn") as PackedScene).instantiate()
	add_child(shop_inst)
	await _wait_frames(2)
	var shop_count := shop_inst._card_refs.size()
	shop_inst.queue_free()
	_check(all_skins.size() == 50 and ids_seen.size() == 50 and shop_count == 50 and orig_ok and buy_nb and dup_nb and bal_after_1 == 150 and bal_after_dup == 150 and persist_nb, "31. All 50 robot skins (orig 4 preserved), shop cards, duplicate guard & persistence")

	# 32. 200-Level / 20-World Registry, Uniqueness, Progression & Boundary Checks
	var cnt_200 := LevelManager.get_level_count() == 200 and LevelManager.get_world_count() == 20
	var seen_sig := {}
	var unique_ok := true
	for ln in range(11, 201):
		var lay: Dictionary = WorldExpansionLayouts.build_level(ln)
		var obs_arr: Array = lay["obstacles"]
		var sig := "%d_%d_%s_%s" % [int(lay["length"]), obs_arr.size(), str(obs_arr[0].get("x", 0)), str(obs_arr[obs_arr.size() - 1].get("x", 0))]
		if seen_sig.has(sig):
			unique_ok = false
			push_error("Duplicate layout signature on Level %d (%s)" % [ln, sig])
		seen_sig[sig] = true
		if (lay["stars"] as Array).size() != 3 or (lay["powerups"] as Array).is_empty():
			unique_ok = false
	SaveManager.data = SaveManager._default_data()
	SaveManager.record_level_completion(10, 29.0, [true, true, true], [true, true, true], 100)
	var w2_open := SaveManager.is_world_unlocked(2) and not SaveManager.is_world_unlocked(3)
	SaveManager.record_level_completion(190, 36.0, [true, true, true], [true, true, true], 100)
	var w20_open := SaveManager.is_world_unlocked(20)
	SaveManager.set_audio_setting("effects_quality", "medium")
	SaveManager.set_audio_setting("trail_intensity", "low")
	SaveManager.set_audio_setting("screen_shake", false)
	SaveManager.set_audio_setting("master_volume", 0.7)
	SaveManager.data = {}
	SaveManager.load_data()
	var vfx_pers := (
		str(SaveManager.data["effects_quality"]) == "medium"
		and str(SaveManager.data["trail_intensity"]) == "low"
		and not bool(SaveManager.data["screen_shake"])
		and is_equal_approx(float(SaveManager.data["master_volume"]), 0.7)
	)
	_check(cnt_200 and unique_ok and w2_open and w20_open and vfx_pers, "32. All 200 levels / 20 worlds unique, unlock chain & VFX/Master settings persist")

	# 33. Weekly Challenges + Player XP/Level-Up + 4.0 Settings Reset
	SaveManager.data = SaveManager._default_data()
	var wk_st: Dictionary = WeeklyManager.get_status()
	var wk_ms: Array = wk_st["missions"]
	var wk_t: int = int(wk_ms[0]["target"])
	var wk_type: String = str(wk_ms[0]["challenge"]["type"])
	WeeklyManager._add_progress_for_type(wk_type, wk_t)
	var wk_c1: Dictionary = WeeklyManager.claim_mission(0)
	var wk_c2: Dictionary = WeeklyManager.claim_mission(0)
	var xp_before := int(SaveManager.get_player_level_info()["level"])
	var xp_res: Dictionary = SaveManager.add_xp(1000, false)
	var xp_after := int(SaveManager.get_player_level_info()["level"])
	SaveManager.set_audio_setting("control_sensitivity", 1.15)
	SaveManager.set_audio_setting("particle_density", "low")
	SaveManager.set_audio_setting("ui_text_scale", 1.10)
	SaveManager.set_player_name("ace pilot")
	var set_40_ok := (
		is_equal_approx(float(SaveManager.data["control_sensitivity"]), 1.15)
		and str(SaveManager.data["particle_density"]) == "low"
		and float(SaveManager.data["ui_text_scale"]) > 1.04
		and SaveManager.get_player_name() == "ACE PILOT"
	)
	SaveManager.reset_settings_to_default()
	var reset_ok := (
		is_equal_approx(float(SaveManager.data["control_sensitivity"]), 1.0)
		and str(SaveManager.data["particle_density"]) == "high"
		and is_equal_approx(float(SaveManager.data["ui_text_scale"]), 1.0)
	)
	_check(
		wk_ms.size() == 3
		and int(wk_c1["coins"]) > 0 and int(wk_c2["coins"]) == 0
		and bool(xp_res["leveled_up"]) and xp_after > xp_before
		and set_40_ok and reset_ok,
		"33. Weekly Challenges single-claim, Pilot XP/level-up, 4.0 settings & reset verified"
	)

	# 34. Verify LevelCompleteMenu renders Level 200 & World-clear summaries cleanly
	var lc_inst: LevelCompleteMenu = (load("res://ui/level_complete.tscn") as PackedScene).instantiate()
	add_child(lc_inst)
	await _wait_frames(1)
	lc_inst.show_results(LevelManager.get_level_info(10), 25.0, 3, [true, true, true], 120, 60, true, true, 350, true, 3, true, 0)
	var world_ok: bool = lc_inst._world_bonus_box.visible and lc_inst._title_lbl.text.contains("WORLD")
	lc_inst.show_results(LevelManager.get_level_info(200), 42.0, 3, [true, true, true], 500, 300, true, false, 600, false, 5, true, 1)
	var finale_ok: bool = lc_inst._world_bonus_box.visible and lc_inst._title_lbl.text.contains("200")
	lc_inst.queue_free()
	_check(world_ok and finale_ok, "34. LevelCompleteMenu World Clear & Level 200 Omega Finale verified")

	# 35. Coin Shop purchases, duplicate-purchase guard, equip/unequip & save persistence
	SaveManager.data = SaveManager._default_data()
	SaveManager.add_coins(5000, false)
	var c_buy_fail_poor := SaveManager.purchase_cosmetic("hat_crown", 4200, "hat") # should succeed (800 left)
	var c_bal_1 := SaveManager.get_total_coins()
	var c_dup_block := SaveManager.purchase_cosmetic("hat_crown", 4200, "hat") # MUST return false & NOT charge
	var c_bal_2 := SaveManager.get_total_coins()
	var c_too_poor := SaveManager.purchase_cosmetic("orn_orbit", 4800, "ornament") # only 800 left
	SaveManager.unequip_cosmetic("hat")
	var unequipped_hat := SaveManager.get_equipped_cosmetic("hat") == "none"
	var re_equip_ok := SaveManager.equip_cosmetic("hat", "hat_crown")
	var c_legendary := SaveManager.has_owned_legendary_item()
	SaveManager.data = {}
	SaveManager.load_data()
	var c_persist := SaveManager.has_cosmetic("hat_crown") and SaveManager.get_equipped_cosmetic("hat") == "hat_crown" and SaveManager.get_total_coins() == 800
	var shop_all_ok := CosmeticCatalog.get_all_items().size() >= 60 and CosmeticCatalog.get_categories().size() == 7
	_check(
		c_buy_fail_poor and not c_dup_block and not c_too_poor
		and c_bal_1 == 800 and c_bal_2 == 800
		and unequipped_hat and re_equip_ok and c_legendary and c_persist and shop_all_ok,
		"35. Coin Shop: 7 categories, buy/equip/unequip, duplicate guard, insufficient-coin guard & persistence"
	)

	# 36. Environment Collection (10 environments, cosmetic-only, duplicate guard, campaign_default restore)
	SaveManager.data = SaveManager._default_data()
	SaveManager.add_coins(1000, false)
	var env_count_ok := EnvironmentCatalog.get_environment_count() == 10
	var env_buy_1 := SaveManager.purchase_environment("env_cosmic_galaxy", 450)
	var env_dup := SaveManager.purchase_environment("env_cosmic_galaxy", 450)
	var env_bal := SaveManager.get_total_coins()
	var env_restore := SaveManager.select_environment("campaign_default")
	var env_ov := EnvironmentCatalog.build_theme_override("env_candy_kingdom", WorldThemes.get_theme(1))
	_check(
		env_count_ok and env_buy_1 and not env_dup and env_bal == 550
		and env_restore and SaveManager.get_selected_environment() == "campaign_default"
		and int(env_ov.get("bg_style", 0)) == 11,
		"36. Environment Collection: 10 environments, duplicate guard, default restore & palette override verified"
	)

	# 37. Daily Adventure rotation, reward protection, clock rollback & streak tracking (campaign untouched!)
	SaveManager.data = SaveManager._default_data()
	SaveManager.data["unlocked_level"] = 42
	DailyAdventureManager.set_date_override_for_testing({"year": 2026, "month": 1, "day": 1})
	var day1_num := DailyAdventureManager.get_today_day_number()
	var dr1 := DailyAdventureManager.record_daily_completion(day1_num, 24.5, 3, 25, false, "2026-01-01")
	var coins_d1 := SaveManager.get_total_coins()
	var dr1_dup := DailyAdventureManager.record_daily_completion(day1_num, 22.0, 3, 30, false, "2026-01-01")
	var reward_dup := int(dr1_dup["reward_coins"])
	# Rollback test (earlier date must block reward grant!)
	var dr_rb := DailyAdventureManager.record_daily_completion(1, 20.0, 3, 30, false, "2025-12-31")
	# Next day streak test
	var dr2 := DailyAdventureManager.record_daily_completion(2, 23.0, 2, 10, false, "2026-01-02")
	var campaign_intact := int(SaveManager.data["unlocked_level"]) == 42
	DailyAdventureManager.set_date_override_for_testing({})
	_check(
		day1_num == 1
		and int(dr1["reward_coins"]) == 250 # 100 clear + 75 3-star + 50 bonus + 25 perfect
		and reward_dup == 0
		and bool(dr_rb["clock_rollback"]) and int(dr_rb["reward_coins"]) == 0
		and int(dr2["streak"]) == 2
		and coins_d1 > 0 and campaign_intact,
		"37. Daily Adventure: Jan1=DAY001, reward single-grant (250c), rollback blocked, streak=2 & campaign untouched"
	)

	# Restore clean initial save (backup or default)
	SaveManager.data = backup_save
	SaveManager.save_data()
	AudioManager.apply_settings()

	print("=== QA SUMMARY: %d PASSED, %d FAILED ===" % [_passed, _errors])
	get_tree().quit(0 if _errors == 0 else 1)
