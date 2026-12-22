class_name HowToPlayMenu
extends CanvasLayer

## Interactive How to Play tutorial featuring a genuine 7-scene in-engine animated
## demonstration (auto-forward, hold-to-rise, release-to-fall, obstacle dodge,
## coin pickup, Shield/Magnet/Time Warp power-ups, and finish portal -> Level Complete).
## Sound defaults to OFF and respects global SFX settings.

signal closed
signal start_playing_requested

const DEMO_DURATION := 25.0

var _card: PanelContainer
var _stage: _DemoStage
var _play_pause_btn: Button
var _sound_btn: Button
var _progress_fill: ColorRect
var _scene_lbl: Label
var _is_playing: bool = true
var _sound_on: bool = false # Explicitly OFF by default per spec!
var _demo_time: float = 0.0
var _last_scene_idx: int = -1

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.11, 0.86)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(486, 824)
	var style := UITheme.make_panel_style(Color(0.052, 0.080, 0.21, 0.98), UITheme.CYAN, 26, 2, 0.62)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 18
	style.content_margin_bottom = 16
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_card.add_child(v)

	# Header
	var hdr := HBoxContainer.new()
	v.add_child(hdr)

	var back_btn := Button.new()
	back_btn.text = "< BACK"
	back_btn.custom_minimum_size = Vector2(88, 38)
	back_btn.add_theme_font_size_override("font_size", 13)
	UITheme.apply_secondary_button(back_btn, Color("#8ea3cc"))
	back_btn.pressed.connect(func():
		_is_playing = false
		hide()
		closed.emit()
	)
	hdr.add_child(back_btn)

	var title := Label.new()
	title.text = "HOW TO PLAY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	hdr.add_child(title)

	var pad_sp := Control.new()
	pad_sp.custom_minimum_size = Vector2(88, 0)
	hdr.add_child(pad_sp)

	# Animated In-Engine Demo Stage
	var stage_frame := PanelContainer.new()
	stage_frame.custom_minimum_size = Vector2(0, 276)
	var sf_s := UITheme.make_panel_style(Color(0.024, 0.038, 0.11, 1.0), Color(0.0, 0.88, 1.0, 0.55), 18, 2, 0.25)
	sf_s.content_margin_left = 2
	sf_s.content_margin_right = 2
	sf_s.content_margin_top = 2
	sf_s.content_margin_bottom = 2
	stage_frame.add_theme_stylebox_override("panel", sf_s)
	v.add_child(stage_frame)

	_stage = _DemoStage.new()
	_stage.custom_minimum_size = Vector2(440, 272)
	_stage.clip_contents = true
	stage_frame.add_child(_stage)

	# Demo Progress Bar
	var pb_track := ColorRect.new()
	pb_track.custom_minimum_size = Vector2(0, 6)
	pb_track.color = Color(0.11, 0.17, 0.36, 1.0)
	v.add_child(pb_track)

	_progress_fill = ColorRect.new()
	_progress_fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_progress_fill.anchor_right = 0.0
	_progress_fill.color = UITheme.CYAN
	pb_track.add_child(_progress_fill)

	# Transport Controls (Play/Pause, Replay, Sound) + Scene caption
	var ctrl_row := HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 8)
	v.add_child(ctrl_row)

	_play_pause_btn = Button.new()
	_play_pause_btn.text = "PAUSE"
	_play_pause_btn.custom_minimum_size = Vector2(88, 36)
	_play_pause_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_secondary_button(_play_pause_btn, UITheme.CYAN)
	_play_pause_btn.pressed.connect(toggle_play_pause)
	ctrl_row.add_child(_play_pause_btn)

	var replay_btn := Button.new()
	replay_btn.text = "REPLAY"
	replay_btn.custom_minimum_size = Vector2(86, 36)
	replay_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_secondary_button(replay_btn, UITheme.PURPLE)
	replay_btn.pressed.connect(replay_demo)
	ctrl_row.add_child(replay_btn)

	_sound_btn = Button.new()
	_sound_btn.text = "SFX: OFF"
	_sound_btn.custom_minimum_size = Vector2(96, 36)
	_sound_btn.add_theme_font_size_override("font_size", 12)
	UITheme.apply_secondary_button(_sound_btn, Color("#8ea3cc"))
	_sound_btn.pressed.connect(toggle_sound)
	ctrl_row.add_child(_sound_btn)

	_scene_lbl = Label.new()
	_scene_lbl.text = "SCENE 1/7"
	_scene_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scene_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_scene_lbl.add_theme_font_size_override("font_size", 12)
	_scene_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	ctrl_row.add_child(_scene_lbl)

	# Controls Explanation (Windows & Android side-by-side)
	var ctrl_hdr := Label.new()
	ctrl_hdr.text = "CONTROLS  (ONE-TOUCH ARCADE)"
	ctrl_hdr.add_theme_font_size_override("font_size", 12)
	ctrl_hdr.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(ctrl_hdr)

	var ctrl_grid := HBoxContainer.new()
	ctrl_grid.add_theme_constant_override("separation", 10)
	v.add_child(ctrl_grid)

	ctrl_grid.add_child(_make_info_card(
		"WINDOWS PC",
		"• HOLD Space / W / Up / Mouse\n  to rise • RELEASE to fall\n• Collect coins & 3 Energy Stars\n• ESC / P: Pause  •  R: Restart",
		UITheme.CYAN
	))
	ctrl_grid.add_child(_make_info_card(
		"ANDROID",
		"• TOUCH & HOLD anywhere\n  to rise • RELEASE to fall\n• Dodge upper & lower spikes\n• Reach portal • II to pause",
		Color("#c084fc")
	))

	# Power-Ups Explanation Row
	var pu_hdr := Label.new()
	pu_hdr.text = "POWER-UPS"
	pu_hdr.add_theme_font_size_override("font_size", 12)
	pu_hdr.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	v.add_child(pu_hdr)

	var pu_row := HBoxContainer.new()
	pu_row.add_theme_constant_override("separation", 8)
	v.add_child(pu_row)

	pu_row.add_child(_make_powerup_card("SHIELD", "5s protection\nrefreshes timer", Color("#00e5ff")))
	pu_row.add_child(_make_powerup_card("MAGNET", "7s auto-pull\nnearby coins", Color("#ff5ec4")))
	pu_row.add_child(_make_powerup_card("TIME WARP", "5.5s slows\nhazards only", Color("#c084fc")))

	# Footnote clarity (honest label: interactive in-engine animation!)
	var demo_note := Label.new()
	demo_note.text = "Interactive in-engine animated demo (no external video stream needed)."
	demo_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	demo_note.add_theme_font_size_override("font_size", 10)
	demo_note.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	v.add_child(demo_note)

	var start_btn := Button.new()
	start_btn.text = "START PLAYING"
	start_btn.custom_minimum_size = Vector2(0, 56)
	start_btn.add_theme_font_size_override("font_size", 21)
	UITheme.apply_hero_play_button(start_btn)
	start_btn.pressed.connect(func():
		_is_playing = false
		hide()
		start_playing_requested.emit()
	)
	v.add_child(start_btn)

func _make_info_card(title_text: String, body_text: String, accent: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ps := UITheme.make_panel_style(Color(0.036, 0.056, 0.16, 0.94), Color(accent.r, accent.g, accent.b, 0.45), 14, 1, 0.14)
	ps.content_margin_left = 11
	ps.content_margin_right = 11
	ps.content_margin_top = 10
	ps.content_margin_bottom = 10
	pc.add_theme_stylebox_override("panel", ps)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	pc.add_child(vb)

	var t := Label.new()
	t.text = title_text
	t.add_theme_font_size_override("font_size", 13)
	t.add_theme_color_override("font_color", accent.lightened(0.2))
	vb.add_child(t)

	var b := Label.new()
	b.text = body_text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	vb.add_child(b)
	return pc

func _make_powerup_card(title_text: String, desc_text: String, accent: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ps := UITheme.make_panel_style(Color(0.036, 0.056, 0.16, 0.94), Color(accent.r, accent.g, accent.b, 0.55), 14, 1, 0.16)
	ps.content_margin_left = 8
	ps.content_margin_right = 8
	ps.content_margin_top = 8
	ps.content_margin_bottom = 8
	pc.add_theme_stylebox_override("panel", ps)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	pc.add_child(vb)

	var t := Label.new()
	t.text = title_text
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 12)
	t.add_theme_color_override("font_color", accent.lightened(0.2))
	vb.add_child(t)

	var d := Label.new()
	d.text = desc_text
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.add_theme_font_size_override("font_size", 10)
	d.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	vb.add_child(d)
	return pc

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		_is_playing = false
		hide()
		closed.emit()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	_demo_time = 0.0
	_last_scene_idx = -1
	_is_playing = true
	_sound_on = false # Always silent by default on open
	_refresh_controls()
	_stage.set_demo_time(_demo_time)
	show()
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.90, 0.90)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.16)

func toggle_play_pause() -> void:
	_is_playing = not _is_playing
	_refresh_controls()

func replay_demo() -> void:
	_demo_time = 0.0
	_last_scene_idx = -1
	_is_playing = true
	_stage.set_demo_time(0.0)
	_refresh_controls()

func toggle_sound() -> void:
	_sound_on = not _sound_on
	_refresh_controls()

func _refresh_controls() -> void:
	_play_pause_btn.text = "PAUSE" if _is_playing else "PLAY"
	_sound_btn.text = "SFX: ON" if (_sound_on and bool(SaveManager.data["sfx_enabled"])) else "SFX: OFF"

func _process(delta: float) -> void:
	if not visible:
		return
	if _is_playing:
		_demo_time = fposmod(_demo_time + delta, DEMO_DURATION)
	_stage.set_demo_time(_demo_time)
	_progress_fill.anchor_right = clampf(_demo_time / DEMO_DURATION, 0.0, 1.0)
	_progress_fill.offset_right = 0.0

	var s_idx := _stage.get_scene_index(_demo_time)
	_scene_lbl.text = "SCENE %d/7" % (s_idx + 1)
	if s_idx != _last_scene_idx:
		_last_scene_idx = s_idx
		if _is_playing and _sound_on and bool(SaveManager.data["sfx_enabled"]):
			match s_idx:
				4: AudioManager.play_sfx("coin", 0.04, 0.55)
				5: AudioManager.play_sfx("shield_up", 0.02, 0.55)
				6: AudioManager.play_sfx("complete", 0.0, 0.50)
				_: AudioManager.play_sfx("click", 0.0, 0.35)

# ==============================================================================
# Live 7-Scene In-Engine Animated Demonstration Renderer
# ==============================================================================
class _DemoStage extends Control:
	var _t: float = 0.0
	var _robot: RobotVisual

	func _ready() -> void:
		_robot = RobotVisual.new()
		_robot.scale = Vector2(1.05, 1.05)
		_robot.set_skin(SaveManager.get_selected_skin())
		add_child(_robot)

	func get_scene_index(t: float) -> int:
		if t < 3.0: return 0
		if t < 6.5: return 1
		if t < 10.0: return 2
		if t < 14.0: return 3
		if t < 17.5: return 4
		if t < 21.0: return 5
		return 6

	func set_demo_time(t: float) -> void:
		_t = t
		if _robot != null:
			_robot.set_skin(SaveManager.get_selected_skin())
		queue_redraw()

	func _draw() -> void:
		var w := size.x if size.x > 10.0 else 440.0
		var h := size.y if size.y > 10.0 else 272.0
		var s_idx := get_scene_index(_t)

		# Deep neon sky backdrop & subtle grid
		draw_rect(Rect2(0, 0, w, h), Color("#070d24"))
		var scroll := fposmod(_t * 115.0, 44.0)
		var gx := -scroll
		while gx < w:
			draw_line(Vector2(gx, 28), Vector2(gx, h - 28), Color(0.0, 0.85, 1.0, 0.07), 1.0)
			gx += 44.0

		# Ceiling & floor rails
		draw_rect(Rect2(0, 0, w, 28), Color("#0c1433"))
		draw_rect(Rect2(0, h - 28, w, 28), Color("#0c1433"))
		draw_line(Vector2(0, 28), Vector2(w, 28), Color("#00e5ff"), 2.0)
		draw_line(Vector2(0, h - 28), Vector2(w, h - 28), Color("#a855f7"), 2.0)

		var rx := 118.0
		var ry := h * 0.52
		var holding := false
		var badge_txt := ""
		var badge_col := Color("#00e5ff")
		_robot.shield_active = false
		_robot.magnet_active = false
		_robot.warp_active = false
		_robot.set_state(RobotVisual.AnimState.FLYING)
		_robot.rotation = 0.0

		match s_idx:
			0: # Auto forward
				var p := _t / 3.0
				rx = lerpf(70.0, 200.0, p)
				ry = h * 0.52 + sin(_t * 3.0) * 6.0
				badge_txt = "1. AUTO FORWARD"
				badge_col = Color("#38bdf8")
			1: # Hold to rise
				var p := (_t - 3.0) / 3.5
				holding = true
				rx = 130.0 + p * 35.0
				ry = lerpf(h * 0.68, h * 0.28, smoothstep(0.0, 1.0, p))
				_robot.set_state(RobotVisual.AnimState.THRUST)
				_robot.thrust_amount = 1.0
				_robot.rotation = -0.22
				badge_txt = "2. HOLD TO RISE"
				badge_col = Color("#00f0ff")
			2: # Release to fall
				var p := (_t - 6.5) / 3.5
				holding = false
				rx = 155.0 + p * 35.0
				ry = lerpf(h * 0.28, h * 0.72, smoothstep(0.0, 1.0, p))
				_robot.set_state(RobotVisual.AnimState.FALLING)
				_robot.thrust_amount = 0.0
				_robot.rotation = 0.24
				badge_txt = "3. RELEASE TO FALL"
				badge_col = Color("#c084fc")
			3: # Avoid obstacle
				var p := (_t - 10.0) / 4.0
				var bx := lerpf(w + 30.0, -60.0, p)
				var block_rect := Rect2(bx, h - 134.0, 48.0, 106.0)
				draw_rect(block_rect, Color("#111b3d"))
				draw_rect(block_rect, Color("#00e5ff"), false, 2.2)
				draw_rect(Rect2(bx + 150.0, 28.0, 48.0, 96.0), Color("#1e1036"))
				draw_rect(Rect2(bx + 150.0, 28.0, 48.0, 96.0), Color("#a855f7"), false, 2.2)
				holding = (p > 0.15 and p < 0.52)
				ry = h * 0.52 - sin(p * PI) * 58.0 + (sin((p - 0.5) * PI) * 48.0 if p > 0.5 else 0.0)
				_robot.rotation = -0.20 if holding else 0.14
				badge_txt = "4. DODGE OBSTACLES"
				badge_col = Color("#ff5ec4")
			4: # Collect coins
				var p := (_t - 14.0) / 3.5
				rx = 115.0
				ry = h * 0.50 - sin(p * PI) * 32.0
				for i in range(5):
					var cx := 120.0 + float(i) * 56.0 - p * 260.0 + 140.0
					var cy := h * 0.50 - sin(float(i) * 0.7) * 32.0
					if cx > rx + 10.0:
						draw_circle(Vector2(cx, cy), 12.0, Color(1.0, 0.82, 0.3, 0.25))
						draw_circle(Vector2(cx, cy), 8.5, Color("#ffd166"))
						draw_circle(Vector2(cx, cy), 3.0, Color("#00e5ff"))
					elif absf(cx - rx) < 28.0:
						draw_arc(Vector2(rx, ry), 28.0, 0.0, TAU, 20, Color("#ffd166"), 2.0, true)
				badge_txt = "5. COLLECT COINS"
				badge_col = Color("#ffd166")
			5: # Power-ups (Shield 5s / Magnet / Time Warp)
				var p := (_t - 17.5) / 3.5
				rx = 135.0
				ry = h * 0.52
				if p < 0.33:
					_robot.shield_active = true
					_robot.shield_remaining = lerpf(5.0, 2.0, p / 0.33)
					badge_txt = "6. SHIELD (5s TIMER)"
					badge_col = Color("#00e5ff")
				elif p < 0.66:
					_robot.magnet_active = true
					var pull := (p - 0.33) / 0.33
					for a in [0.4, -0.5, 1.1]:
						var dist := lerpf(96.0, 24.0, pull)
						draw_circle(Vector2(rx + cos(a) * dist, ry + sin(a) * dist), 7.5, Color("#ffd166"))
					badge_txt = "6. COIN MAGNET (7s)"
					badge_col = Color("#ff5ec4")
				else:
					_robot.warp_active = true
					var rot_c := Vector2(315.0, h * 0.52)
					draw_arc(rot_c, 42.0, 0.0, TAU, 28, Color("#c084fc", 0.35), 2.0, true)
					var ang := _t * 1.1
					draw_line(rot_c - Vector2(cos(ang), sin(ang)) * 38.0, rot_c + Vector2(cos(ang), sin(ang)) * 38.0, Color("#c084fc"), 6.0)
					badge_txt = "6. TIME WARP (0.48x)"
					badge_col = Color("#c084fc")
			6: # Finish Portal -> Level Complete!
				var p := (_t - 21.0) / 4.0
				var pc := Vector2(310.0, h * 0.52)
				draw_circle(pc, 48.0, Color(0.0, 0.9, 1.0, 0.16))
				draw_arc(pc, 40.0, _t * 2.5, _t * 2.5 + PI * 1.5, 24, Color("#00f0ff"), 4.0, true)
				draw_arc(pc, 28.0, -_t * 3.0, -_t * 3.0 + PI * 1.4, 20, Color("#ffd166"), 3.0, true)
				rx = lerpf(105.0, pc.x, clampf(p * 1.4, 0.0, 1.0))
				ry = pc.y
				_robot.set_state(RobotVisual.AnimState.VICTORY)
				badge_txt = "7. EXIT PORTAL!"
				badge_col = Color("#2dd4bf")
				if p > 0.62:
					draw_rect(Rect2(w * 0.5 - 122, h * 0.5 - 42, 244, 84), Color(0.04, 0.07, 0.22, 0.94))
					draw_rect(Rect2(w * 0.5 - 122, h * 0.5 - 42, 244, 84), Color("#ffd166"), false, 2.2)
					draw_string(ThemeDB.fallback_font, Vector2(w * 0.5 - 92, h * 0.5 - 6), "LEVEL COMPLETE!", HORIZONTAL_ALIGNMENT_CENTER, 184, 18, Color("#ffe58a"))
					draw_string(ThemeDB.fallback_font, Vector2(w * 0.5 - 70, h * 0.5 + 24), "★  ★  ★", HORIZONTAL_ALIGNMENT_CENTER, 140, 20, Color("#ffd166"))

		_robot.position = Vector2(rx, ry)
		_robot.visible = not (s_idx == 6 and ((_t - 21.0) / 4.0) > 0.62)

		# Top scene label pill
		draw_rect(Rect2(12, 38, 198, 26), Color(0.03, 0.06, 0.17, 0.90))
		draw_rect(Rect2(12, 38, 198, 26), badge_col, false, 1.6)
		draw_string(ThemeDB.fallback_font, Vector2(20, 56), badge_txt, HORIZONTAL_ALIGNMENT_LEFT, 186, 12, badge_col.lightened(0.25))

		# Visual Control Press/Release Indicator Pill (bottom-right)
		if s_idx <= 3:
			var ind_rect := Rect2(w - 152, h - 66, 140, 30)
			var ind_bg := Color(0.0, 0.85, 1.0, 0.28) if holding else Color(0.08, 0.12, 0.26, 0.88)
			var ind_col := Color("#00f0ff") if holding else Color("#94a3b8")
			draw_rect(ind_rect, ind_bg)
			draw_rect(ind_rect, ind_col, false, 1.8)
			var txt := "HOLD (RISING)" if holding else "RELEASE (FALL)"
			draw_string(ThemeDB.fallback_font, Vector2(ind_rect.position.x + 8, ind_rect.position.y + 19), txt, HORIZONTAL_ALIGNMENT_CENTER, 124, 11, Color.WHITE if holding else ind_col)
