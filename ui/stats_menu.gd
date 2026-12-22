class_name StatsMenu
extends CanvasLayer

## GRAVITY FLIP 4.0 — Personal Records & Lifetime Statistics dashboard
## with real saved progress bars and responsive Android portrait cards.

signal closed

var _card: PanelContainer
var _list_box: VBoxContainer

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.09, 0.88)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", int(maxf(18.0, UITheme.get_safe_top_offset() * 0.6)))
	margin.add_theme_constant_override("margin_bottom", int(maxf(18.0, UITheme.get_safe_bottom_offset() * 0.6)))
	add_child(margin)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_BG, UITheme.DASH_BORDER, 22, 1, 16, 16))
	margin.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	var title := Label.new()
	title.text = "STATISTICS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22 + UITheme.get_ui_scale_delta())
	title.add_theme_color_override("font_color", UITheme.DASH_TEXT)
	v.add_child(title)

	var sub := Label.new()
	sub.text = "REAL LIFETIME RECORDS  •  OFFLINE SAVE"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", UITheme.DASH_CYAN)
	v.add_child(sub)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 9)
	scroll.add_child(_list_box)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(0, 44)
	close_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_dash_button(close_btn, UITheme.DASH_CARD, UITheme.DASH_CARD_HOV, UITheme.DASH_BORDER, 12, UITheme.DASH_TEXT)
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
	if not bool(SaveManager.data.get("reduced_motion", false)):
		_card.modulate.a = 0.0
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func _rebuild() -> void:
	for c in _list_box.get_children():
		c.queue_free()

	var st := SaveManager.get_stats()
	var play_sec := int(float(st.get("total_playtime", 0.0)))
	var mins := play_sec / 60
	var secs := play_sec % 60
	var fastest := float(st.get("fastest_level_time", 0.0))
	var dist_m := int(float(st.get("total_distance", 0.0)) / 32.0)

	var bars := [
		["WORLDS COMPLETED", SaveManager.get_completed_world_count(), 20, UITheme.DASH_CYAN],
		["LEVELS COMPLETED", SaveManager.get_completed_level_count(), 200, UITheme.DASH_GREEN],
		["STARS COLLECTED", SaveManager.get_total_stars(), 600, UITheme.DASH_GOLD],
		["SKINS OWNED", SaveManager.get_owned_skin_count(), 50, Color("#C084FC")],
		["ACHIEVEMENTS", AchievementManager.get_unlocked_count(), AchievementManager.get_all_definitions().size(), UITheme.DASH_CYAN],
	]

	for b in bars:
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_CARD, UITheme.DASH_BORDER, 14, 1, 14, 10))
		_list_box.add_child(pc)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 5)
		pc.add_child(vb)
		var top := HBoxContainer.new()
		vb.add_child(top)
		var ll := Label.new()
		ll.text = str(b[0])
		ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ll.add_theme_font_size_override("font_size", 11)
		ll.add_theme_color_override("font_color", UITheme.DASH_MUTED)
		top.add_child(ll)
		var vl := Label.new()
		vl.text = "%d / %d" % [int(b[1]), int(b[2])]
		vl.add_theme_font_size_override("font_size", 12)
		vl.add_theme_color_override("font_color", b[3])
		top.add_child(vl)
		var track := ColorRect.new()
		track.custom_minimum_size = Vector2(0, 7)
		track.color = Color("#1B2A48")
		vb.add_child(track)
		var fill := ColorRect.new()
		fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		fill.anchor_right = clampf(float(b[1]) / maxf(1.0, float(b[2])), 0.0, 1.0)
		fill.color = b[3]
		track.add_child(fill)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_list_box.add_child(grid)

	var tiles := [
		["TOTAL ATTEMPTS", str(int(st.get("total_attempts", 0))), UITheme.DASH_TEXT],
		["TOTAL DEATHS", str(int(st.get("total_deaths", 0))), UITheme.DASH_RED],
		["COINS COLLECTED", str(int(st.get("total_coins_collected", 0))), UITheme.DASH_GOLD],
		["PERFECT RUNS", str(int(st.get("perfect_runs", 0))), UITheme.DASH_GREEN],
		["POWER-UPS USED", str(SaveManager.get_total_powerups_used()), UITheme.DASH_CYAN],
		["DISTANCE FLOWN", "%dm" % dist_m, UITheme.DASH_CYAN],
		["TOTAL PLAYTIME", "%dm %02ds" % [mins, secs], UITheme.DASH_TEXT],
		["FASTEST CLEAR", ("%.1fs" % fastest) if fastest > 0.0 else "—", UITheme.DASH_GOLD],
		["DAILIES DONE", str(int(st.get("daily_completed", 0))), UITheme.DASH_GREEN],
		["WEEKLIES DONE", str(int(st.get("weekly_completed", 0))), UITheme.DASH_GOLD],
	]
	for t in tiles:
		var tc := PanelContainer.new()
		tc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tc.add_theme_stylebox_override("panel", UITheme.make_dash_card(UITheme.DASH_SEC, UITheme.DASH_BORDER, 12, 1, 10, 10))
		grid.add_child(tc)
		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		tc.add_child(vb)
		var val := Label.new()
		val.text = str(t[1])
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val.add_theme_font_size_override("font_size", 18)
		val.add_theme_color_override("font_color", t[2])
		vb.add_child(val)
		var lbl := Label.new()
		lbl.text = str(t[0])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 9)
		lbl.add_theme_color_override("font_color", UITheme.DASH_MUTED)
		vb.add_child(lbl)
