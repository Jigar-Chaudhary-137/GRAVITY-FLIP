class_name LevelCompleteMenu
extends CanvasLayer

## GRAVITY FLIP 4.0 — Polished Level Complete, World Complete, and Level 200 Finale.
## Shows 3 Energy Star slots, star criteria, coins earned, XP earned (+ level-up badge),
## completion time, personal best indicator, run deaths, and 4 clean actions.

signal replay_requested
signal next_level_requested
signal menu_requested
signal main_menu_requested

var _card: PanelContainer
var _card_style: StyleBoxFlat
var _badge_lbl: Label
var _title_lbl: Label
var _sub_lbl: Label
var _stars: Array[StarIcon] = []
var _criteria_labels: Array[Label] = []
var _coins_lbl: Label
var _xp_lbl: Label
var _time_lbl: Label
var _meta_lbl: Label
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
	backdrop.color = Color(0.02, 0.04, 0.09, 0.86)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var center := CenterContainer.new()
	margin.add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(360, 0)
	_card_style = UITheme.make_dash_card(UITheme.DASH_BG, UITheme.DASH_CYAN, 22, 2, 20, 20)
	_card.add_theme_stylebox_override("panel", _card_style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	_badge_lbl = Label.new()
	_badge_lbl.text = "LEVEL CLEAR"
	_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge_lbl.add_theme_font_size_override("font_size", 11)
	_badge_lbl.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	v.add_child(_badge_lbl)

	_title_lbl = Label.new()
	_title_lbl.text = "LEVEL COMPLETE"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 24 + UITheme.get_ui_scale_delta())
	_title_lbl.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	v.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.text = "LVL 001"
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.add_theme_font_size_override("font_size", 12)
	_sub_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	v.add_child(_sub_lbl)

	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 14)
	star_row.custom_minimum_size = Vector2(0, 62)
	v.add_child(star_row)
	for i in range(3):
		var si := StarIcon.new()
		si.custom_minimum_size = Vector2(58 if i == 1 else 48, 58 if i == 1 else 48)
		si.filled = false
		star_row.add_child(si)
		_stars.append(si)

	# Criteria box
	var crit_panel := PanelContainer.new()
	crit_panel.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_SEC, UITheme.DASH_BORDER, 14, 1, 14, 10))
	v.add_child(crit_panel)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 4)
	crit_panel.add_child(cv)
	for i in range(3):
		var cl := Label.new()
		cl.add_theme_font_size_override("font_size", 12)
		cl.add_theme_color_override("font_color", UITheme.DASH_TEXT)
		cv.add_child(cl)
		_criteria_labels.append(cl)

	# 3-Metric Strip: Coins | XP | Time
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	v.add_child(stats)

	_coins_lbl = _make_stat_tile(stats, "COINS", "+0", UITheme.DASH_GOLD)
	_xp_lbl = _make_stat_tile(stats, "XP EARNED", "+0", UITheme.DASH_CYAN)
	_time_lbl = _make_stat_tile(stats, "TIME", "0.0s", UITheme.DASH_GREEN)

	_meta_lbl = Label.new()
	_meta_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_meta_lbl.add_theme_font_size_override("font_size", 11)
	_meta_lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	v.add_child(_meta_lbl)

	# World Completion Bonus Card (shown on 10, 20, ..., 190, and 200)
	_world_bonus_box = PanelContainer.new()
	_world_bonus_box.add_theme_stylebox_override("panel", UITheme.make_dash_card(Color("#1A231E"), UITheme.DASH_GOLD, 12, 1, 12, 8))
	_world_bonus_box.visible = false
	v.add_child(_world_bonus_box)
	_world_bonus_lbl = Label.new()
	_world_bonus_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_world_bonus_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_world_bonus_lbl.add_theme_font_size_override("font_size", 11)
	_world_bonus_lbl.add_theme_color_override("font_color", UITheme.DASH_GOLD)
	_world_bonus_box.add_child(_world_bonus_lbl)

	_next_btn = Button.new()
	_next_btn.text = "NEXT LEVEL"
	_next_btn.custom_minimum_size = Vector2(0, 50)
	_next_btn.add_theme_font_size_override("font_size", 16)
	UITheme.apply_dash_primary_button(_next_btn)
	_next_btn.pressed.connect(func(): next_level_requested.emit())
	v.add_child(_next_btn)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	v.add_child(btn_row)

	var replay_btn := Button.new()
	replay_btn.text = "RETRY"
	replay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay_btn.custom_minimum_size = Vector2(0, 42)
	replay_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_dash_button(replay_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 10, UITheme.DASH_TEXT)
	replay_btn.pressed.connect(func(): replay_requested.emit())
	btn_row.add_child(replay_btn)

	var levels_btn := Button.new()
	levels_btn.text = "WORLDS"
	levels_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_btn.custom_minimum_size = Vector2(0, 42)
	levels_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_dash_button(levels_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_CYAN, 10, UITheme.DASH_CYAN)
	levels_btn.pressed.connect(func(): menu_requested.emit())
	btn_row.add_child(levels_btn)

	_main_menu_btn = Button.new()
	_main_menu_btn.text = "MENU"
	_main_menu_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_main_menu_btn.custom_minimum_size = Vector2(0, 42)
	_main_menu_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_dash_button(_main_menu_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 10, UITheme.DASH_MUTED)
	_main_menu_btn.pressed.connect(func(): main_menu_requested.emit())
	btn_row.add_child(_main_menu_btn)

func _make_stat_tile(parent: HBoxContainer, label_text: String, val_text: String, col: Color) -> Label:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_CARD, UITheme.DASH_BORDER, 12, 1, 6, 8))
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	pc.add_child(vb)
	var vl := Label.new()
	vl.text = val_text
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vl.add_theme_font_size_override("font_size", 15)
	vl.add_theme_color_override("font_color", col)
	vb.add_child(vl)
	var ll := Label.new()
	ll.text = label_text
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ll.add_theme_font_size_override("font_size", 9)
	ll.add_theme_color_override("font_color", UITheme.DASH_MUTED)
	vb.add_child(ll)
	return vl

func show_results(
	level_info: Dictionary,
	completion_time: float,
	stars_collected_count: int,
	criteria_flags: Array,
	total_coins_earned: int,
	bonus_coins: int,
	is_new_best: bool,
	has_next: bool,
	xp_earned: int = 0,
	leveled_up: bool = false,
	new_level: int = 1,
	world_cleared: bool = false,
	run_deaths: int = 0
) -> void:
	var num := int(level_info["num"])
	var th := WorldThemes.get_theme(num)
	var p_col: Color = th["primary"]
	_card_style.border_color = Color(p_col.r, p_col.g, p_col.b, 0.72)
	var par := float(level_info["par_time"])

	if num == 200:
		_badge_lbl.text = "OMEGA CHAMPION  •  20/20 WORLDS"
		_title_lbl.text = "ALL 200 CONQUERED!"
		_sub_lbl.text = "TOTAL STARS: %d / 600  •  LEGENDARY FINISH" % SaveManager.get_total_stars()
		_world_bonus_box.visible = true
		_world_bonus_lbl.text = "Final Reward Unlocked: OMEGA-CORE Mythic Skin & +500c!"
	elif world_cleared:
		var wid := int(num / 10)
		_badge_lbl.text = "WORLD %02d COMPLETE" % wid
		_title_lbl.text = "WORLD %02d CLEARED!" % wid
		_sub_lbl.text = "LVL %03d  •  %s" % [num, str(level_info["name"])]
		_world_bonus_box.visible = true
		_world_bonus_lbl.text = "10/10 Cleared  •  %d/30 Stars  •  +250 XP Bonus  •  World %02d Unlocked!" % [SaveManager.get_world_stars(wid), wid + 1]
	else:
		_badge_lbl.text = "PERSONAL BEST!" if is_new_best else "LEVEL CLEAR"
		_title_lbl.text = "LEVEL COMPLETE"
		_sub_lbl.text = "LVL %03d  •  %s" % [num, str(level_info["name"])]
		_world_bonus_box.visible = false

	_coins_lbl.text = "+%d" % total_coins_earned
	_xp_lbl.text = "+%d" % xp_earned
	_time_lbl.text = ("%.1fs ★" % completion_time) if is_new_best else ("%.1fs" % completion_time)

	var parts: Array[String] = []
	if bonus_coins > 0:
		parts.append("Clear bonus +%dc" % bonus_coins)
	if is_new_best:
		parts.append("New best time")
	if leveled_up:
		parts.append("Level Up → LVL %d!" % new_level)
	parts.append("Flawless run!" if run_deaths == 0 else "Deaths: %d" % run_deaths)
	_meta_lbl.text = "  •  ".join(parts)

	_next_btn.text = "NEXT LEVEL" if has_next else "MAIN MENU"
	_main_menu_btn.visible = has_next

	var lines := [
		["✓ Clear the level" if bool(criteria_flags[0]) else "○ Clear the level", bool(criteria_flags[0])],
		["✓ Collect 3/3 Energy Stars" if bool(criteria_flags[1]) else "○ Energy Stars (%d/3)" % stars_collected_count, bool(criteria_flags[1])],
		["✓ Beat %.1fs target" % par if bool(criteria_flags[2]) else "○ Target %.1fs (got %.1fs)" % [par, completion_time], bool(criteria_flags[2])],
	]
	for i in range(3):
		_criteria_labels[i].text = str(lines[i][0])
		_criteria_labels[i].add_theme_color_override("font_color", UITheme.DASH_GOLD if bool(lines[i][1]) else UITheme.DASH_MUTED)

	for si in _stars:
		si.filled = false

	show()
	if not bool(SaveManager.data.get("reduced_motion", false)):
		_card.pivot_offset = _card.size * 0.5
		_card.scale = Vector2(0.90, 0.90)
		_card.modulate.a = 0.0
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.set_parallel(true)
		tw.tween_property(_card, "scale", Vector2.ONE, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw.tween_property(_card, "modulate:a", 1.0, 0.16)

	for i in range(3):
		if bool(criteria_flags[i]):
			var delay := 0.24 + float(i) * 0.20
			var stw := create_tween()
			stw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			stw.tween_interval(delay)
			stw.tween_callback(func(idx: int = i):
				_stars[idx].pop_fill()
				AudioManager.play_sfx("coin", 0.0, 0.55 + float(idx) * 0.12)
			)
