class_name BaseLevel
extends Node2D

## Base scene controller for all World 01: NEON CITY levels.
## Spawns handcrafted obstacles, stars, coins, exit portal, and sleek glowing corridor rails.

signal star_collected(star_index: int)
signal coin_collected(amount: int)
signal powerup_collected(kind: String)
signal portal_reached(portal_center: Vector2)

@export var level_number: int = 1
var is_daily_mode: bool = false
var daily_day_number: int = 1

var level_length: float = 4900.0
var portal_position: Vector2 = Vector2(4900.0, 496.0)
var _time: float = 0.0
var _signs: Array = []
var _theme: Dictionary = {}

const SPIKES_SCENE := preload("res://obstacles/spikes.tscn")
const LASER_SCENE := preload("res://obstacles/laser.tscn")
const MWALL_SCENE := preload("res://obstacles/moving_wall.tscn")
const ROT_SCENE := preload("res://obstacles/rotating_trap.tscn")
const BLOCK_SCENE := preload("res://obstacles/energy_block.tscn")
const GATE_SCENE := preload("res://obstacles/gravity_gate.tscn")
const PORTAL_SCENE := preload("res://obstacles/exit_portal.tscn")
const STAR_SCENE := preload("res://collectibles/star.tscn")
const COIN_SCENE := preload("res://collectibles/coin.tscn")
const POWERUP_SCENE := preload("res://collectibles/powerup.tscn")

var _coins_list: Array[CollectibleCoin] = []

func get_coins_list() -> Array[CollectibleCoin]:
	return _coins_list

func _ready() -> void:
	_build_level()

func _build_level() -> void:
	var layout: Dictionary
	var owned_stars: Array = [false, false, false]
	if is_daily_mode:
		layout = DailyAdventureLayouts.build_daily_level(daily_day_number)
		var env_id := str((layout["meta"] as Dictionary)["env_id"])
		_theme = EnvironmentCatalog.build_theme_override(env_id, WorldThemes.get_theme(1))
	else:
		_theme = WorldThemes.get_theme(level_number)
		var sel_env := SaveManager.get_selected_environment()
		if sel_env != "campaign_default" and EnvironmentCatalog != null:
			_theme = EnvironmentCatalog.build_theme_override(sel_env, _theme)
		layout = World1Layouts.build_level(level_number) if level_number <= 10 else WorldExpansionLayouts.build_level(level_number)
		owned_stars = SaveManager.get_level_collected_stars(level_number)

	level_length = float(layout["length"])
	var py := float(layout["portal_y"])
	portal_position = Vector2(level_length, py)
	_signs = layout.get("signs", [])

	# Obstacles container
	var obs_root := Node2D.new()
	obs_root.name = "Obstacles"
	add_child(obs_root)

	var p_col: Color = _theme["primary"]
	var s_col: Color = _theme["secondary"]
	var alt_flip := false
	for item in layout["obstacles"]:
		var t := str(item["type"])
		match t:
			"block":
				var b: EnergyBlock = BLOCK_SCENE.instantiate()
				b.position = Vector2(float(item["x"]), float(item["y"]))
				obs_root.add_child(b)
				b.configure(Vector2(float(item["w"]), float(item["h"])), p_col if not alt_flip else s_col)
				b.apply_theme(_theme)
				alt_flip = not alt_flip
			"spike":
				var s: EnergySpikes = SPIKES_SCENE.instantiate()
				s.position = Vector2(float(item["x"]), float(item["y"]))
				obs_root.add_child(s)
				s.configure(int(item["count"]), bool(item["up"]), float(item["w"]), float(item["h"]))
				s.apply_theme(_theme)
			"laser":
				var l: LaserGate = LASER_SCENE.instantiate()
				l.position = Vector2(float(item["x"]), float(item["y"]))
				obs_root.add_child(l)
				l.configure(float(item["h"]), float(item["off"]), float(item["warn"]), float(item["on"]), float(item["phase"]))
				l.apply_theme(_theme)
			"mwall":
				var m: MovingWall = MWALL_SCENE.instantiate()
				m.position = Vector2(float(item["x"]), float(item["y"]))
				obs_root.add_child(m)
				m.configure(Vector2(float(item["w"]), float(item["h"])), Vector2(0.0, float(item["dy"])), float(item["speed"]), float(item["phase"]))
				m.apply_theme(_theme)
			"rot":
				var r: RotatingTrap = ROT_SCENE.instantiate()
				r.position = Vector2(float(item["x"]), float(item["y"]))
				obs_root.add_child(r)
				r.configure(float(item["len"]), int(item["count"]), float(item["speed"]), float(item["phase"]))
				r.apply_theme(_theme)

	# Gravity Gates (Daily Adventure specialty)
	for g_info in layout.get("gravity_gates", []):
		var gg: GravityGate = GATE_SCENE.instantiate()
		gg.position = Vector2(float(g_info["x"]), float(g_info["y"]))
		obs_root.add_child(gg)
		gg.configure(float(g_info["h"]), float(g_info["dir"]), float(g_info["impulse"]))
		gg.apply_theme(_theme)

	# Stars container
	var col_root := Node2D.new()
	col_root.name = "Collectibles"
	add_child(col_root)

	for st in layout["stars"]:
		var idx := int(st["idx"])
		var star: CollectibleStar = STAR_SCENE.instantiate()
		star.position = Vector2(float(st["x"]), float(st["y"]))
		star.star_index = idx
		star.already_owned = (idx < owned_stars.size() and bool(owned_stars[idx]))
		col_root.add_child(star)
		star.collected.connect(func(i: int): star_collected.emit(i))

	# Coins
	_coins_list.clear()
	for c_pos in layout["coins"]:
		var coin: CollectibleCoin = COIN_SCENE.instantiate()
		coin.position = c_pos
		col_root.add_child(coin)
		_coins_list.append(coin)
		coin.collected.connect(func(val: int): coin_collected.emit(val))

	# Optional balanced Power-Ups
	for pu_info in layout.get("powerups", []):
		var pu: PowerUpItem = POWERUP_SCENE.instantiate()
		pu.position = Vector2(float(pu_info["x"]), float(pu_info["y"]))
		pu.configure(str(pu_info["kind"]))
		col_root.add_child(pu)
		pu.collected.connect(func(kind: String): powerup_collected.emit(kind))

	# In-world diegetic hint badges (Level 01 first-time experience)
	for s_info in _signs:
		var badge := PanelContainer.new()
		badge.position = Vector2(float(s_info["x"]), float(s_info["y"]))
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color(0.04, 0.09, 0.24, 0.72)
		bs.border_color = Color(0.0, 0.88, 1.0, 0.45)
		bs.set_border_width_all(2)
		bs.set_corner_radius_all(18)
		bs.content_margin_left = 16
		bs.content_margin_right = 16
		bs.content_margin_top = 8
		bs.content_margin_bottom = 8
		badge.add_theme_stylebox_override("panel", bs)
		add_child(badge)

		var lbl := Label.new()
		var dir_i := int(s_info.get("dir", 0))
		var arrow := "▲ " if dir_i < 0 else ("▼ " if dir_i > 0 else "")
		lbl.text = arrow + str(s_info["text"])
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color(0.75, 0.96, 1.0, 0.92))
		badge.add_child(lbl)

	# Exit Portal
	var portal: ExitPortal = PORTAL_SCENE.instantiate()
	portal.position = portal_position
	portal.is_finale = bool(layout.get("is_finale", false))
	add_child(portal)
	portal.apply_theme(_theme)
	portal.portal_entered.connect(func(pos: Vector2): portal_reached.emit(pos))

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	if _theme.is_empty():
		_theme = WorldThemes.get_theme(level_number)
	var x_start := -320.0
	var x_end := level_length + 600.0
	var top := GameManager.PLAYFIELD_TOP
	var bot := GameManager.PLAYFIELD_BOTTOM
	var p_col: Color = _theme["primary"]
	var s_col: Color = _theme["secondary"]
	var rail_bg: Color = _theme["rail_bg"]
	var rail_trim: Color = _theme["rail_trim"]

	# Ceiling & Floor solid metallic rails
	draw_rect(Rect2(x_start, 0.0, x_end - x_start, top), rail_bg)
	draw_rect(Rect2(x_start, bot, x_end - x_start, 960.0 - bot), rail_bg)

	# Subtle animated theme rail trim
	var pulse := 0.8 + 0.2 * sin(_time * 3.5)
	draw_rect(Rect2(x_start, top - 10.0, x_end - x_start, 10.0), rail_trim)
	draw_rect(Rect2(x_start, bot, x_end - x_start, 10.0), rail_trim)
	draw_line(Vector2(x_start, top), Vector2(x_end, top), Color(p_col.r, p_col.g, p_col.b, 0.24 * pulse), 10.0)
	draw_line(Vector2(x_start, top), Vector2(x_end, top), p_col, 2.6)
	draw_line(Vector2(x_start, bot), Vector2(x_end, bot), Color(s_col.r, s_col.g, s_col.b, 0.24 * pulse), 10.0)
	draw_line(Vector2(x_start, bot), Vector2(x_end, bot), s_col, 2.6)

	# Animated flowing energy pulses along BOTH glowing boundaries
	var eff_q := str(SaveManager.data.get("effects_quality", "high"))
	var flow_off := fposmod(_time * 180.0, 220.0)
	var fx := flow_off - 220.0
	if eff_q != "low":
		while fx < x_end:
			draw_line(Vector2(fx, top), Vector2(fx + 54.0, top), Color(1.0, 1.0, 1.0, 0.55), 2.4)
			draw_line(Vector2(fx + 110.0, bot), Vector2(fx + 164.0, bot), Color(1.0, 1.0, 1.0, 0.50), 2.4)
			fx += 220.0

	# Repeating rail lights, hanging neon diamonds & subtle speed chevrons (purely decorative)
	var step := 140.0
	var x := 0.0
	while x < x_end:
		draw_rect(Rect2(x, bot + 14.0, 48.0, 4.0), Color(p_col.r, p_col.g, p_col.b, 0.30))
		draw_rect(Rect2(x + 70.0, top - 16.0, 36.0, 3.0), Color(s_col.r, s_col.g, s_col.b, 0.28))
		if eff_q != "low" and fmod(x, 420.0) < 1.0 and x > 280.0 and x < level_length - 260.0:
			var dy := 44.0 + sin(_time * 2.4 + x * 0.01) * 6.0
			var dpos := Vector2(x + 40.0, top + dy)
			draw_line(Vector2(dpos.x, top), dpos, Color(p_col.r, p_col.g, p_col.b, 0.22), 1.4)
			var dm := PackedVector2Array([
				dpos + Vector2(0, -10),
				dpos + Vector2(8, 0),
				dpos + Vector2(0, 10),
				dpos + Vector2(-8, 0),
			])
			draw_colored_polygon(dm, Color(p_col.r, p_col.g, p_col.b, 0.16))
			dm.append(dm[0])
			draw_polyline(dm, Color(p_col.r, p_col.g, p_col.b, 0.42), 1.4, true)
		# Subtle sector tick
		if fmod(x, 980.0) < 1.0 and x > 100.0 and x < level_length - 200.0:
			draw_line(Vector2(x, top + 2.0), Vector2(x, top + 16.0), Color(p_col.r, p_col.g, p_col.b, 0.38), 2.0)
			draw_line(Vector2(x, bot - 16.0), Vector2(x, bot - 2.0), Color(s_col.r, s_col.g, s_col.b, 0.38), 2.0)
		x += step

	# Start launch pad marker behind spawn
	draw_line(Vector2(150.0, top + 22.0), Vector2(150.0, bot - 22.0), Color(p_col.r, p_col.g, p_col.b, 0.16), 2.0)
	draw_circle(Vector2(150.0, 496.0), 34.0, Color(p_col.r, p_col.g, p_col.b, 0.07))
	draw_arc(Vector2(150.0, 496.0), 34.0, 0.0, TAU, 32, Color(p_col.r, p_col.g, p_col.b, 0.26), 1.6, true)
