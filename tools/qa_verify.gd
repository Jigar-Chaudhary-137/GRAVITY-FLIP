extends Node

## Comprehensive 20-point automated QA verification suite for GRAVITY FLIP (Next BuildX).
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
	game_inst._on_portal_reached(Vector2(4900, 496)) # duplicate call!
	var expected_after := coins_before + 10 + int(LevelManager.get_level_info(1)["bonus_coins"])
	_check(SaveManager.get_total_coins() == expected_after and SaveManager.is_level_unlocked(2), "9h. Coins/stars awarded strictly once & next level unlocked")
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

	# 21. 10 distinct WorldThemes check (unique titles & sky/primary palettes)
	var seen_titles := {}
	var seen_primaries := {}
	var themes_ok := WorldThemes.get_theme_count() == 10
	for i in range(1, 11):
		var th := WorldThemes.get_theme(i)
		var t_name := str(th["title"])
		var p_hex := (th["primary"] as Color).to_html(false)
		if seen_titles.has(t_name) or seen_primaries.has(p_hex):
			themes_ok = false
			push_error("Duplicate world theme title/color on level %d (%s / %s)" % [i, t_name, p_hex])
		seen_titles[t_name] = true
		seen_primaries[p_hex] = true
	_check(themes_ok, "21. All 10 WorldThemes have unique titles & distinct primary palettes")

	# 22. Accessibility settings persistence check
	SaveManager.set_audio_setting("reduced_motion", true)
	SaveManager.set_audio_setting("high_contrast", true)
	SaveManager.data = {}
	SaveManager.load_data()
	_check(bool(SaveManager.data["reduced_motion"]) and bool(SaveManager.data["high_contrast"]), "22. Accessibility settings (reduced_motion & high_contrast) persist")

	# Restore clean initial save (backup or default)
	SaveManager.data = backup_save
	SaveManager.save_data()
	AudioManager.apply_settings()

	print("=== QA SUMMARY: %d PASSED, %d FAILED ===" % [_passed, _errors])
	get_tree().quit(0 if _errors == 0 else 1)
