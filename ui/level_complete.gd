class_name LevelCompleteMenu
extends CanvasLayer

## GRAVITY FLIP — Exciting Kid-Friendly Level Complete Celebration!
## Big confetti burst, cute celebrating mascot robot, 3 giant stars,
## coins & XP earned, big green NEXT LEVEL button, RETRY, and HOME buttons!

signal replay_requested
signal next_level_requested
signal menu_requested
signal main_menu_requested

var _card: PanelContainer
var _confetti: ConfettiBurst
var _robot: RobotVisual
var _title_lbl: Label
var _sub_lbl: Label
var _stars: Array[StarIcon] = []
var _coins_lbl: Label
var _xp_lbl: Label
var _time_lbl: Label
var _world_bonus_box: PanelContainer
var _world_bonus_lbl: Label
var _next_btn: Button
var _main_menu_btn: Button

func _ready() -> void:
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.08, 0.14, 0.34, 0.72)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	_confetti = ConfettiBurst.new()
	add_child(_confetti)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var center := CenterContainer.new()
	margin.add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(360, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 30, 4, 9, 22, 20))
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	_title_lbl = Label.new()
	_title_lbl.text = "LEVEL COMPLETE!"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_title_lbl, 30, UITheme.FUN_GREEN_DARK, true)
	v.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(_sub_lbl, 16, UITheme.FUN_TEXT_SOFT, true)
	v.add_child(_sub_lbl)

	# 3 Giant Animated Stars
	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 12)
	star_row.custom_minimum_size = Vector2(0, 74)
	v.add_child(star_row)
	for i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(68 if i == 1 else 56, 68 if i == 1 else 56)
		si.filled = false
		star_row.add_child(si)
		_stars.append(si)

	# Cute Celebrating Robot Mascot
	var r_stage := Control.new()
	r_stage.custom_minimum_size = Vector2(0, 82)
	v.add_child(r_stage)
	var rh := Control.new()
	rh.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rh.position = Vector2(0, -2)
	r_stage.add_child(rh)
	_robot = RobotVisual.new()
	_robot.scale = Vector2(1.18, 1.18)
	_robot.set_skin(SaveManager.get_selected_skin())
	_robot.set_state(RobotVisual.AnimState.VICTORY)
	rh.add_child(_robot)

	# Coins / XP / Time Trio
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	v.add_child(stats)
	_coins_lbl = _make_tile(stats, "COINS", "+0", Color("#FFF6CC"), UITheme.FUN_YELLOW_DARK)
	_xp_lbl = _make_tile(stats, "XP", "+0", Color("#E0F4FF"), UITheme.FUN_BLUE_DARK)
	_time_lbl = _make_tile(stats, "TIME", "0.0s", Color("#E2FCEB"), UITheme.FUN_GREEN_DARK)

	_world_bonus_box = PanelContainer.new()
	_world_bonus_box.visible = false
	_world_bonus_box.add_theme_stylebox_override("panel", UITheme.make_toy_card(Color("#FFF6CC"), UITheme.FUN_YELLOW_DARK, 16, 2, 4, 12, 8))
	v.add_child(_world_bonus_box)
	_world_bonus_lbl = Label.new()
	_world_bonus_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_world_bonus_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.apply_fun_font(_world_bonus_lbl, 13, UITheme.FUN_NAVY, true)
	_world_bonus_box.add_child(_world_bonus_lbl)

	_next_btn = Button.new()
	_next_btn.text = "NEXT LEVEL!"
	_next_btn.custom_minimum_size = Vector2(0, 60)
	_next_btn.add_theme_font_size_override("font_size", 24)
	UITheme.style_toy_button(_next_btn, UITheme.FUN_GREEN, UITheme.FUN_GREEN_DARK, UITheme.FUN_TEXT_DARK, 20, 0)
	_next_btn.pressed.connect(func(): next_level_requested.emit())
	v.add_child(_next_btn)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	v.add_child(btn_row)

	var retry_btn := Button.new()
	retry_btn.text = "RETRY"
	retry_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	retry_btn.custom_minimum_size = Vector2(0, 48)
	retry_btn.add_theme_font_size_override("font_size", 17)
	UITheme.style_toy_button(retry_btn, UITheme.FUN_YELLOW, UITheme.FUN_YELLOW_DARK, UITheme.FUN_NAVY, 16)
	retry_btn.pressed.connect(func(): replay_requested.emit())
	btn_row.add_child(retry_btn)

	_main_menu_btn = Button.new()
	_main_menu_btn.text = "HOME"
	_main_menu_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_main_menu_btn.custom_minimum_size = Vector2(0, 48)
	_main_menu_btn.add_theme_font_size_override("font_size", 17)
	UITheme.style_toy_button(_main_menu_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 16, 0)
	_main_menu_btn.pressed.connect(func(): main_menu_requested.emit())
	btn_row.add_child(_main_menu_btn)

func _make_tile(parent: HBoxContainer, label_text: String, val_text: String, bg: Color, bd: Color) -> Label:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", UITheme.make_toy_card(bg, bd, 16, 2, 4, 6, 8))
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pc.add_child(vb)
	var vl := Label.new()
	vl.text = val_text
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(vl, 20, UITheme.FUN_NAVY, true)
	vb.add_child(vl)
	var ll := Label.new()
	ll.text = label_text
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(ll, 11, bd, true)
	vb.add_child(ll)
	return vl

func show_results(
	level_info: Dictionary,
	completion_time: float,
	_stars_collected_count: int,
	criteria_flags: Array,
	total_coins_earned: int,
	_bonus_coins: int,
	is_new_best: bool,
	has_next: bool,
	xp_earned: int = 0,
	leveled_up: bool = false,
	new_level: int = 1,
	world_cleared: bool = false,
	_run_deaths: int = 0
) -> void:
	var num := int(level_info["num"])
	_robot.set_skin(SaveManager.get_selected_skin())
	_robot.set_state(RobotVisual.AnimState.VICTORY)

	if num == 200:
		_title_lbl.text = "ALL 200 CONQUERED!"
		_sub_lbl.text = "YOU ARE AN OMEGA CHAMPION!"
		_world_bonus_box.visible = true
		_world_bonus_lbl.text = "Special Skin Unlocked: OMEGA-CORE!"
	elif world_cleared:
		var wid := int(num / 10)
		_title_lbl.text = "WORLD %d CLEARED!" % wid
		_sub_lbl.text = "Level %d  •  %s" % [num, str(level_info["name"])]
		_world_bonus_box.visible = true
		_world_bonus_lbl.text = "+250 XP Bonus! World %d is now OPEN!" % (wid + 1)
	else:
		_title_lbl.text = "LEVEL COMPLETE!"
		_sub_lbl.text = ("Level %d  •  NEW BEST!" % num) if is_new_best else ("Level %d  •  %s" % [num, str(level_info["name"])])
		if leveled_up:
			_world_bonus_box.visible = true
			_world_bonus_lbl.text = "LEVEL UP! You are now Level %d (+50 Coins)!" % new_level
		else:
			_world_bonus_box.visible = false

	_coins_lbl.text = "+%d" % total_coins_earned
	_xp_lbl.text = "+%d" % xp_earned
	_time_lbl.text = "%.1fs" % completion_time
	_next_btn.text = "NEXT LEVEL!" if has_next else "HOME"
	_main_menu_btn.visible = has_next

	for si in _stars:
		si.filled = false

	show()
	_confetti.trigger(62)

	if not bool(SaveManager.data.get("reduced_motion", false)):
		_card.pivot_offset = _card.size * 0.5
		_card.scale = Vector2(0.86, 0.86)
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_card, "scale", Vector2.ONE, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	for i in range(3):
		if bool(criteria_flags[i]):
			var delay := 0.20 + float(i) * 0.20
			var stw := create_tween()
			stw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			stw.tween_interval(delay)
			stw.tween_callback(func(idx: int = i):
				_stars[idx].pop_fill()
				AudioManager.play_sfx("coin", 0.0, 0.55 + float(idx) * 0.12)
			)

	# Trigger optional Robot Dance celebration animation!
	_play_robot_dance_if_equipped()

func _play_robot_dance_if_equipped() -> void:
	if _robot == null or bool(SaveManager.data.get("reduced_motion", false)):
		return
	var v_style := "default"
	if CosmeticCatalog != null:
		var it := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("victory"))
		v_style = str(it.get("style", "default"))
	if v_style in ["dance", "special"]:
		var dtw := create_tween().set_loops(3)
		dtw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		dtw.tween_property(_robot, "rotation", 0.28, 0.16)
		dtw.tween_property(_robot, "rotation", -0.28, 0.16)
		dtw.tween_property(_robot, "rotation", 0.0, 0.12)

func show_daily_results(level_info: Dictionary, dres: Dictionary, completion_time: float) -> void:
	var day_num := int(dres["day"])
	var stars_c := int(dres["stars"])
	_robot.set_skin(SaveManager.get_selected_skin())
	_robot.set_state(RobotVisual.AnimState.VICTORY)
	_title_lbl.text = "DAY %03d COMPLETE!" % day_num
	_sub_lbl.text = "%s  •  Streak: %d days" % [str(level_info["name"]), int(dres["streak"])]
	_coins_lbl.text = "+%d" % int(dres["total_coins"])
	_xp_lbl.text = "+%d" % int(dres["xp_earned"])
	_time_lbl.text = "%.1fs" % completion_time

	var bd: Dictionary = dres.get("breakdown", {})
	var bonus_lines: Array[String] = []
	if int(bd.get("completion", 0)) > 0:
		bonus_lines.append("Clear +%dc" % int(bd["completion"]))
	if int(bd.get("three_stars", 0)) > 0:
		bonus_lines.append("3-Star +%dc" % int(bd["three_stars"]))
	if int(bd.get("bonus", 0)) > 0:
		bonus_lines.append("Bonus +%dc" % int(bd["bonus"]))
	if int(bd.get("perfect", 0)) > 0:
		bonus_lines.append("Perfect +%dc" % int(bd["perfect"]))
	if not str(dres.get("milestone", "")).is_empty():
		bonus_lines.append("Badge: %s!" % str(dres["milestone"]))
	if bonus_lines.is_empty():
		_world_bonus_box.visible = true
		_world_bonus_lbl.text = "Best Score: %d (Rewards already claimed today)" % int(dres["best_score"])
	else:
		_world_bonus_box.visible = true
		_world_bonus_lbl.text = " • ".join(bonus_lines)

	_next_btn.text = "HOME"
	_main_menu_btn.visible = false
	for si in _stars:
		si.filled = false
	show()
	_confetti.trigger(72)
	for i in range(stars_c):
		var stw := create_tween()
		stw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		stw.tween_interval(0.18 + float(i) * 0.18)
		stw.tween_callback(func(idx: int = i):
			_stars[idx].pop_fill()
			AudioManager.play_sfx("coin", 0.0, 0.55 + float(idx) * 0.12)
		)
	_play_robot_dance_if_equipped()
