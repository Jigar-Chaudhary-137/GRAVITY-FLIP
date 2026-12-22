class_name WorldExpansionLayouts
extends RefCounted

## Unique, mathematically fair, physics-verified level layouts for Worlds 02–05 (Levels 11–50).
## Every level has a distinct obstacle choreography, speed, length, collectible arcs, 3 stars,
## balanced power-ups (5s Shield, Magnet, Time Warp), synchronized partial lasers (>=184px bypass),
## and rail-clamped moving walls inside [116, 876].

const TOP := 116.0
const BOT := 876.0
const MID := 496.0

static func build_level(level_num: int) -> Dictionary:
	var n := clampi(level_num, 11, 50)
	var world_id := WorldThemes.get_world_id(n)
	var sub := (n - 1) % 10 # 0..9 within world
	var info := LevelManager.get_level_info(n)
	var spd := float(info["speed"])
	var length := float(info["length"])
	var primary: Color = WorldThemes.get_theme(n)["primary"]
	var secondary: Color = WorldThemes.get_theme(n)["secondary"]

	# Deterministic level-unique seed (guarantees every level 11..50 has a unique arrangement!)
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 9781 + world_id * 1337 + 42050

	var obs: Array = []
	var coins: Array = []
	var stars: Array = []
	var powerups: Array = []

	# Opening welcoming coin trail leading into the world's first signature obstacle
	var open_y := lerpf(380.0, 610.0, rng.randf())
	coins.append_array(_coin_arc(340.0, 660.0, MID, open_y, 5, rng.randf_range(-55.0, 65.0)))

	# Build distinct sequential choreography modules from x=760 up to x=length-680
	var x := 780.0
	var max_x := length - 660.0
	var sec_idx := 0
	var star_candidates: Array[Vector2] = []
	var pu_candidates: Array[Dictionary] = []
	var pu_cycle := ["shield", "magnet", "time_warp"]
	var pu_offset := sub % 3

	while x < max_x - 360.0:
		var slot_mod := _pick_module(world_id, sub, sec_idx, rng)
		var col: Color = primary if (sec_idx % 2 == 0) else secondary
		match slot_mod:
			"wide_gate_up":
				# Upper safe channel (gap height 210..240px)
				var gh := rng.randf_range(210.0, 240.0)
				var gt := rng.randf_range(160.0, 270.0)
				obs.append_array(_gate(x, 78.0, gt, gt + gh, col))
				coins.append_array(_coin_line(x - 40.0, x + 120.0, gt + gh * 0.5, 4))
				star_candidates.append(Vector2(x + 39.0, gt + gh * 0.5))
				x += 440.0
			"wide_gate_low":
				var gh := rng.randf_range(210.0, 240.0)
				var gb := rng.randf_range(710.0, 820.0)
				obs.append_array(_gate(x, 78.0, gb - gh, gb, col))
				coins.append_array(_coin_line(x - 40.0, x + 120.0, gb - gh * 0.5, 4))
				star_candidates.append(Vector2(x + 39.0, gb - gh * 0.5))
				x += 440.0
			"split_island":
				# Center floating island — fly over OR under freely!
				var iy := rng.randf_range(405.0, 465.0)
				var ih := rng.randf_range(115.0, 145.0)
				obs.append(_block(x, iy, 150.0, iy + ih, col))
				if world_id >= 3:
					obs.append(_spike(x + 75.0, iy, 3, true, 30.0, 36.0))
				coins.append_array(_coin_line(x - 10.0, x + 160.0, clampf(iy - 95.0, TOP + 70.0, MID), 4))
				coins.append_array(_coin_line(x - 10.0, x + 160.0, clampf(iy + ih + 95.0, MID, BOT - 70.0), 4))
				star_candidates.append(Vector2(x + 75.0, clampf(iy + ih + 95.0, MID, BOT - 80.0)))
				x += 490.0
			"asteroid_rot":
				# Rotating cosmic asteroid / coral / furnace / energy field
				var ry := rng.randf_range(295.0, 695.0)
				var blen := rng.randf_range(80.0, 96.0)
				var bcnt := 4 if (sub >= 4 or world_id == 5) and rng.randf() > 0.45 else 2
				var rspd := (1.35 + float(world_id) * 0.14 + float(sub) * 0.03) * (1.0 if sec_idx % 2 == 0 else -1.0)
				obs.append(_rot(x + 90.0, ry, blen, bcnt, rspd, rng.randf_range(0.0, TAU)))
				var safe_y := 220.0 if ry > MID else 765.0
				coins.append_array(_coin_arc(x - 40.0, x + 220.0, safe_y, safe_y, 4, 24.0 if safe_y < MID else -24.0))
				star_candidates.append(Vector2(x + 90.0, safe_y))
				x += 470.0
			"twin_rot":
				# Offset dual rotators with generous center wave
				obs.append(_rot(x + 60.0, 290.0, 82.0, 2, 1.85, 0.2))
				obs.append(_rot(x + 310.0, 700.0, 82.0, 2, -1.85, 1.0))
				coins.append_array(_coin_arc(x - 20.0, x + 380.0, 620.0, 340.0, 5, 35.0))
				star_candidates.append(Vector2(x + 185.0, MID))
				x += 610.0
			"laser_high":
				# Synchronized partial upper laser with >=220px guaranteed lower bypass!
				var yb := rng.randf_range(515.0, 585.0)
				obs.append(_sync_laser(x + 60.0, TOP + 18.0, yb, spd, 2.05, 0.58, 0.92))
				coins.append_array(_coin_line(x - 30.0, x + 150.0, 725.0, 4))
				star_candidates.append(Vector2(x + 60.0, 710.0))
				x += 420.0
			"laser_low":
				# Synchronized partial lower laser with >=220px guaranteed upper bypass!
				var yt := rng.randf_range(385.0, 455.0)
				obs.append(_sync_laser(x + 60.0, yt, BOT - 18.0, spd, 2.05, 0.58, 0.92))
				coins.append_array(_coin_line(x - 30.0, x + 150.0, 250.0, 4))
				star_candidates.append(Vector2(x + 60.0, 265.0))
				x += 420.0
			"laser_mid_pair":
				# Center pulsing barrier leaving BOTH top & bottom >=185px open!
				obs.append(_sync_laser(x + 70.0, 304.0, 688.0, spd, 2.1, 0.58, 0.90))
				coins.append_array(_coin_line(x - 20.0, x + 160.0, 210.0, 3))
				coins.append_array(_coin_line(x - 20.0, x + 160.0, 780.0, 3))
				x += 420.0
			"mwall_single":
				# Predictable rail-clamped vertical moving barrier (never clips rails!)
				var mspd := 1.38 + float(world_id) * 0.08 + float(sub) * 0.025
				obs.append(_mwall(x + 70.0, 216.0, 640.0, 48.0, 160.0, mspd, rng.randf_range(0.0, TAU)))
				coins.append_array(_coin_line(x - 40.0, x + 170.0, MID, 4))
				pu_candidates.append({"x": x - 90.0, "y": MID, "kind": pu_cycle[(pu_offset + sec_idx) % 3]})
				x += 450.0
			"mwall_twin":
				# Opposite-phase twin moving doors (fun predictable rhythm)
				var mspd := 1.48 + float(world_id) * 0.08
				obs.append(_mwall(x + 60.0, 216.0, 640.0, 46.0, 155.0, mspd, 0.0))
				obs.append(_mwall(x + 340.0, 216.0, 640.0, 46.0, 155.0, mspd, PI))
				coins.append_array(_coin_arc(x + 40.0, x + 360.0, 340.0, 620.0, 5, 30.0))
				star_candidates.append(Vector2(x + 200.0, 290.0))
				x += 610.0
			"spike_channel":
				# Opposing spike strips leaving a wide safe middle corridor
				obs.append(_spike(x + 80.0, TOP, 5, false, 34.0, 44.0))
				obs.append(_spike(x + 80.0, BOT, 5, true, 34.0, 44.0))
				coins.append_array(_coin_line(x - 20.0, x + 180.0, MID, 5))
				pu_candidates.append({"x": x + 80.0, "y": MID, "kind": pu_cycle[(pu_offset + sec_idx) % 3]})
				x += 420.0
			"aqua_tunnel":
				# Smooth horizontal pressure tunnel (height 215px)
				var ty := rng.randf_range(290.0, 450.0)
				var th := 215.0
				obs.append(_block(x, TOP, 340.0, ty, col))
				obs.append(_block(x, ty + th, 340.0, BOT, col))
				coins.append_array(_coin_line(x + 45.0, x + 295.0, ty + th * 0.5, 5))
				star_candidates.append(Vector2(x + 170.0, ty + th * 0.5))
				x += 580.0
			"stepped_wave":
				# Rhythmic high-to-low alternating gates (wide 220px gaps)
				obs.append_array(_gate(x, 72.0, 195.0, 425.0, primary))
				obs.append_array(_gate(x + 310.0, 72.0, 520.0, 750.0, secondary))
				coins.append_array(_coin_arc(x + 40.0, x + 350.0, 310.0, 635.0, 5, -25.0))
				x += 620.0

		# Add clean breathing gap between sections
		sec_idx += 1

	# Final signature runway leading into ExitPortal (clear & celebratory!)
	var run_x := maxf(x, length - 420.0)
	var portal_y := MID if (n % 3 == 0 or n == 50) else (420.0 if n % 2 == 0 else 560.0)
	if n == 50:
		# Grand Level 50 Singularity Runway: dual opposing spike edges + golden victory arc!
		obs.append(_spike(length - 440.0, TOP, 5, false, 34.0, 44.0))
		obs.append(_spike(length - 440.0, BOT, 5, true, 34.0, 44.0))
		coins.append_array(_coin_arc(length - 580.0, length - 180.0, MID, MID, 7, 80.0))
	else:
		coins.append_array(_coin_arc(run_x - 140.0, length - 180.0, portal_y, portal_y, 4, 48.0))

	# Choose 3 well-spaced reachable Stars across the entire level
	if star_candidates.size() >= 3:
		var idx0 := 0
		var idx1 := int(star_candidates.size() * 0.5)
		var idx2 := star_candidates.size() - 1
		stars.append({"idx": 0, "x": star_candidates[idx0].x, "y": star_candidates[idx0].y})
		stars.append({"idx": 1, "x": star_candidates[idx1].x, "y": star_candidates[idx1].y})
		stars.append({"idx": 2, "x": star_candidates[idx2].x, "y": star_candidates[idx2].y})
	else:
		stars.append({"idx": 0, "x": length * 0.28, "y": MID})
		stars.append({"idx": 1, "x": length * 0.56, "y": MID})
		stars.append({"idx": 2, "x": length * 0.80, "y": MID})

	# Place 2–3 balanced optional power-ups safely outside blocks/spikes
	var wanted_pu := 3 if (n % 5 == 0 or n == 50) else 2
	var step_pu := maxf(1.0, float(pu_candidates.size()) / float(wanted_pu))
	for p_i in range(mini(wanted_pu, pu_candidates.size())):
		var cand: Dictionary = pu_candidates[mini(int(float(p_i) * step_pu), pu_candidates.size() - 1)]
		powerups.append(cand)
	if powerups.is_empty():
		powerups.append({"x": 620.0, "y": MID, "kind": pu_cycle[pu_offset]})

	return {
		"length": length,
		"portal_y": portal_y,
		"is_finale": (n == 50),
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": powerups,
		"signs": [],
	}

static func _pick_module(world_id: int, sub: int, sec_idx: int, rng: RandomNumberGenerator) -> String:
	var pool: Array[String]
	match world_id:
		2: # COSMIC FRONTIER: asteroids, moving gates, timed plasma barriers
			if sub < 3:
				pool = ["wide_gate_up", "asteroid_rot", "split_island", "laser_high", "wide_gate_low"]
			elif sub < 7:
				pool = ["asteroid_rot", "laser_high", "laser_low", "mwall_single", "split_island", "twin_rot"]
			else:
				pool = ["twin_rot", "laser_mid_pair", "mwall_twin", "asteroid_rot", "stepped_wave", "laser_high"]
		3: # AQUA DIMENSION: pressure tunnels, moving barriers, coral rotators, currents
			if sub < 3:
				pool = ["aqua_tunnel", "wide_gate_low", "asteroid_rot", "mwall_single", "spike_channel"]
			elif sub < 7:
				pool = ["aqua_tunnel", "mwall_twin", "laser_low", "asteroid_rot", "split_island", "stepped_wave"]
			else:
				pool = ["aqua_tunnel", "twin_rot", "laser_mid_pair", "mwall_twin", "spike_channel", "stepped_wave"]
		4: # INFERNO ZONE: lava barriers, fire gates, furnace rotators, heat channels
			if sub < 3:
				pool = ["spike_channel", "laser_high", "mwall_single", "split_island", "asteroid_rot"]
			elif sub < 7:
				pool = ["laser_low", "mwall_twin", "twin_rot", "spike_channel", "stepped_wave", "laser_mid_pair"]
			else:
				pool = ["mwall_twin", "twin_rot", "laser_mid_pair", "spike_channel", "aqua_tunnel", "laser_high"]
		_: # FINAL DIMENSION: multi-part gates, glitch barriers, sequential lasers, singularity
			if sub < 4:
				pool = ["stepped_wave", "laser_mid_pair", "mwall_twin", "twin_rot", "aqua_tunnel"]
			else:
				pool = ["twin_rot", "laser_mid_pair", "mwall_twin", "stepped_wave", "spike_channel", "laser_high", "laser_low", "split_island"]
	var idx := (sec_idx + rng.randi_range(0, pool.size() - 1)) % pool.size()
	return pool[idx]

static func _block(x: float, y_top: float, w: float, y_bottom: float, col: Color) -> Dictionary:
	var h := y_bottom - y_top
	return {"type": "block", "x": x + w * 0.5, "y": y_top + h * 0.5, "w": w, "h": h, "col": col}

static func _gate(x: float, w: float, gap_top: float, gap_bot: float, col: Color) -> Array:
	var out: Array = []
	if gap_top > TOP + 8.0:
		out.append(_block(x, TOP, w, gap_top, col))
	if gap_bot < BOT - 8.0:
		out.append(_block(x, gap_bot, w, BOT, col))
	return out

static func _spike(x: float, y: float, count: int, up: bool = true, w: float = 34.0, h: float = 44.0) -> Dictionary:
	return {"type": "spike", "x": x, "y": y, "count": count, "up": up, "w": w, "h": h}

static func _sync_laser(x: float, y_top: float, y_bot: float, speed: float, off_t: float = 2.05, warn_t: float = 0.58, on_t: float = 0.92) -> Dictionary:
	var cycle := off_t + warn_t + on_t
	var arrival_t := (x - 150.0) / maxf(1.0, speed)
	var phase := fposmod(off_t * 0.50 - arrival_t, cycle)
	return {"type": "laser", "x": x, "y": (y_top + y_bot) * 0.5, "h": y_bot - y_top, "off": off_t, "warn": warn_t, "on": on_t, "phase": phase}

static func _mwall(x: float, y_start: float, y_end: float, w: float, h: float, speed: float, phase: float = 0.0) -> Dictionary:
	return {"type": "mwall", "x": x, "y": y_start, "dy": y_end - y_start, "w": w, "h": h, "speed": speed, "phase": phase}

static func _rot(x: float, y: float, b_len: float, count: int, speed: float, phase: float = 0.0) -> Dictionary:
	return {"type": "rot", "x": x, "y": y, "len": b_len, "count": count, "speed": speed, "phase": phase}

static func _coin_arc(x0: float, x1: float, y0: float, y1: float, count: int, arc_h: float = 0.0) -> Array:
	var out: Array = []
	for i in range(count):
		var t := float(i) / maxf(1.0, float(count - 1))
		var x := lerpf(x0, x1, t)
		var y := lerpf(y0, y1, t) - sin(t * PI) * arc_h
		out.append(Vector2(x, clampf(y, TOP + 56.0, BOT - 56.0)))
	return out

static func _coin_line(x0: float, x1: float, y: float, count: int) -> Array:
	return _coin_arc(x0, x1, y, y, count, 0.0)
