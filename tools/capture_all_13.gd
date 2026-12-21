extends Node

## Captures all 13 production visual QA screenshots directly from Godot's real GL Compatibility viewport.

const OUT_DIR := "C:/Users/Jigar/.gemini/antigravity/brain/34b352b8-0922-4dbd-a975-12e1176d8aa9/scratch/shots_v2"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	await _run()

func _wait(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _shot(name: String) -> void:
	await _wait(6)
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(OUT_DIR + "/" + name)
		print("[SHOT] %s (%dx%d)" % [name, img.get_width(), img.get_height()])

func _mount(path: String) -> Node:
	get_tree().paused = false
	for c in get_children():
		c.queue_free()
	await _wait(2)
	var inst := (load(path) as PackedScene).instantiate()
	add_child(inst)
	return inst

func _run() -> void:
	var backup := SaveManager.data.duplicate(true)
	SaveManager.data["unlocked_level"] = 5
	SaveManager.data["completed_levels"]["1"] = true
	SaveManager.data["completed_levels"]["2"] = true
	SaveManager.data["completed_levels"]["3"] = true
	SaveManager.data["completed_levels"]["4"] = true
	SaveManager.data["level_stars"]["1"] = 3
	SaveManager.data["level_stars"]["2"] = 3
	SaveManager.data["level_stars"]["3"] = 2
	SaveManager.data["level_stars"]["4"] = 3
	SaveManager.data["level_best_times"]["1"] = 22.4
	SaveManager.data["level_best_times"]["2"] = 23.9
	SaveManager.data["level_best_times"]["3"] = 26.2
	SaveManager.data["level_best_times"]["4"] = 25.8
	SaveManager.data["total_coins"] = 320
	SaveManager.save_data()

	# 1. Splash screen
	var s := await _mount("res://scenes/splash_screen.tscn")
	s._leaving = true
	await _wait(34)
	await _shot("01_splash.png")

	# 2. Main menu
	var mm := await _mount("res://scenes/main_menu.tscn")
	await _wait(16)
	await _shot("02_main_menu.png")

	# 12. Skins shop
	for c in mm.get_children():
		if c is SkinsMenu:
			c.open_menu()
			c._selected_preview_id = "golden"
			c._refresh()
			break
	await _wait(16)
	await _shot("12_skins_shop.png")

	# 13. Settings
	for c in mm.get_children():
		if c is SkinsMenu:
			c.hide()
		elif c is SettingsMenu:
			c.open_menu()
			break
	await _wait(16)
	await _shot("13_settings.png")

	# 3. Level selection
	await _mount("res://scenes/level_select.tscn")
	await _wait(14)
	await _shot("03_level_select.png")

	# 4. Gameplay Level 01 (showing new pill hint badge!)
	GameManager.current_level = 1
	var g := await _mount("res://scenes/game.tscn")
	await _wait(8)
	g._player.is_active = false
	g._player.global_position = Vector2(210, 480)
	g._player.visual.set_state(RobotVisual.AnimState.THRUST)
	g._player.visual.thrust_amount = 0.9
	g._camera.position.x = 340.0
	await _shot("04_game_lvl01.png")

	# 5. Gameplay Level 04 (Spikes)
	GameManager.current_level = 4
	g = await _mount("res://scenes/game.tscn")
	await _wait(6)
	g._player.is_active = false
	g._player.global_position = Vector2(720, 440)
	g._camera.position.x = 842.0
	await _shot("05_game_lvl04.png")

	# 6. Gameplay Level 06 (Lasers — force beam ON for visual readability check)
	GameManager.current_level = 6
	g = await _mount("res://scenes/game.tscn")
	await _wait(6)
	g._player.is_active = false
	g._player.global_position = Vector2(680, 496)
	g._camera.position.x = 802.0
	for obs in g._level.get_node("Obstacles").get_children():
		if obs is LaserGate:
			obs._update_state_from_timer(2.8)
	await _shot("06_game_lvl06.png")

	# 7. Gameplay Level 08 (Rotating Traps)
	GameManager.current_level = 8
	g = await _mount("res://scenes/game.tscn")
	await _wait(6)
	g._player.is_active = false
	g._player.global_position = Vector2(740, 310)
	g._camera.position.x = 862.0
	await _shot("07_game_lvl08.png")

	# 8. Gameplay Level 10 (Finale Exit Portal)
	GameManager.current_level = 10
	g = await _mount("res://scenes/game.tscn")
	await _wait(6)
	g._is_ended = true
	g._player.is_active = false
	g._player.global_position = Vector2(7900, 496)
	g._camera.position.x = 8040.0
	await _shot("08_game_lvl10.png")

	# 9. Pause menu
	g._is_ended = false
	g._pause_menu.open_menu()
	await _wait(16)
	await _shot("09_pause_menu.png")
	g._pause_menu.hide()

	# 10. Level Complete (now with REPLAY | LEVELS | MENU!)
	g._is_ended = true
	g._complete_menu.show_results(LevelManager.get_level_info(1), 22.4, 3, [true, true, true], 49, 15, true, true)
	await _wait(58)
	await _shot("10_level_complete.png")
	g._complete_menu.hide()

	# 11. Game Over
	g._gameover_menu.show_failure(0.68)
	await _wait(24)
	await _shot("11_game_over.png")

	SaveManager.data = backup
	SaveManager.save_data()
	print("[DONE] All 13 screenshots captured cleanly.")
	get_tree().quit(0)
