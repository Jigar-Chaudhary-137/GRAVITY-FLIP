class_name StatsMenu
extends CanvasLayer

## GRAVITY FLIP — Colorful, Easy-to-Read MY STATS Screen!

signal closed

var _card: PanelContainer
var _list_box: VBoxContainer

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var bg := FunBackdrop.new()
	bg.set_palette(Color("#FF9F43"), Color("#FF6B81"), Color("#A66CFF"))
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", int(maxf(18.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(18.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_toy_card(UITheme.FUN_WHITE, UITheme.FUN_NAVY, 26, 3, 7, 16, 16))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	var title := Label.new()
	title.text = "MY STATS!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.apply_fun_font(title, 26, UITheme.FUN_NAVY, true)
	v.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_list_box)

	var close_btn := Button.new()
	close_btn.text = "DONE"
	close_btn.custom_minimum_size = Vector2(0, 52)
	close_btn.add_theme_font_size_override("font_size", 20)
	UITheme.style_toy_button(close_btn, UITheme.FUN_BLUE, UITheme.FUN_BLUE_DARK, UITheme.FUN_TEXT_DARK, 18, 0)
	close_btn.pressed.connect(func():
		hide()
		closed.emit()
	)
	v.add_child(close_btn)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_rebuild()
	show()

func _rebuild() -> void:
	for c in _list_box.get_children():
		c.queue_free()

	var st := SaveManager.get_stats()
	var play_sec := int(float(st.get("total_playtime", 0.0)))
	var fastest := float(st.get("fastest_level_time", 0.0))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_list_box.add_child(grid)

	var tiles := [
		["WORLDS", "%d / 20" % SaveManager.get_completed_world_count(), Color("#E0F4FF"), UITheme.FUN_BLUE_DARK],
		["LEVELS", "%d / 200" % SaveManager.get_completed_level_count(), Color("#E2FCEB"), UITheme.FUN_GREEN_DARK],
		["STARS", "%d / 600" % SaveManager.get_total_stars(), Color("#FFF6CC"), UITheme.FUN_YELLOW_DARK],
		["SKINS", "%d / 50" % SaveManager.get_owned_skin_count(), Color("#FFE6F2"), UITheme.FUN_PINK_DARK],
		["COINS WON", str(int(st.get("total_coins_collected", 0))), Color("#FFF6CC"), UITheme.FUN_ORANGE_DARK],
		["BEST TIME", ("%.1fs" % fastest) if fastest > 0.0 else "—", Color("#F3E8FF"), UITheme.FUN_PURPLE_DARK],
		["PLAYTIME", "%dm %02ds" % [play_sec / 60, play_sec % 60], Color("#E0F4FF"), UITheme.FUN_CYAN_DARK],
		["PERFECT!", str(int(st.get("perfect_runs", 0))), Color("#E2FCEB"), UITheme.FUN_GREEN_DARK],
		["POWER-UPS", str(SaveManager.get_total_powerups_used()), Color("#FFE6F2"), UITheme.FUN_PINK_DARK],
		["BADGES", "%d / %d" % [AchievementManager.get_unlocked_count(), AchievementManager.get_all_definitions().size()], Color("#F3E8FF"), UITheme.FUN_PURPLE_DARK],
	]
	for t in tiles:
		var tc := PanelContainer.new()
		tc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tc.add_theme_stylebox_override("panel", UITheme.make_toy_card(t[2], t[3], 18, 2, 5, 10, 14))
		grid.add_child(tc)
		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 3)
		tc.add_child(vb)
		var val := Label.new()
		val.text = str(t[1])
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UITheme.apply_fun_font(val, 24, UITheme.FUN_NAVY, true)
		vb.add_child(val)
		var lbl := Label.new()
		lbl.text = str(t[0])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UITheme.apply_fun_font(lbl, 13, t[3], true)
		vb.add_child(lbl)
