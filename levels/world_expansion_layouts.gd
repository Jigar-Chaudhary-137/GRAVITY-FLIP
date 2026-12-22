class_name WorldExpansionLayouts
extends RefCounted

## Non-repetitive level choreography engine for Worlds 02–20 (Levels 011–200).
## Combines 18 distinct obstacle pattern modules (upper/lower spike tunnels, zigzag gates,
## alternating spikes, narrow ducts, staircases, twin moving doors, rotating hazards,
## synchronized partial lasers, split islands, breather-to-challenge waves, and Level 200 finale).
## Every laser uses arrival-sync + >=184px physical bypass lane; moving walls stay strictly in [116, 876].

const TOP := 116.0
const BOT := 876.0
const MID := 496.0

# 18 distinct choreography modules
const WORLD_SIGNATURES := {
	2: ["wide_gate_up", "rot_single", "laser_high", "split_island", "stair_up", "mwall_single", "rot_twin", "diamond_wave"],
	3: ["duct_mid", "spike_alt", "mwall_twin", "duct_low", "laser_low", "split_spiked", "zigzag_triple", "spike_tunnel"],
	4: ["spike_tunnel", "spike_alt", "laser_mid_pair", "rot_single", "stair_down", "mwall_single", "spike_lower_run", "rot_twin"],
	5: ["zigzag_triple", "laser_mid_pair", "mwall_twin", "rot_quad", "stair_up", "spike_upper_run", "split_spiked", "diamond_wave"],
	6: ["wide_gate_low", "stair_up", "duct_mid", "laser_high", "mwall_single", "spike_lower_run", "zigzag_triple", "split_island"],
	7: ["duct_high", "spike_upper_run", "rot_single", "laser_low", "spike_alt", "duct_low", "diamond_wave", "mwall_twin"],
	8: ["spike_tunnel", "split_spiked", "laser_mid_pair", "mwall_single", "spike_lower_run", "stair_down", "rot_single", "zigzag_triple"],
	9: ["rot_single", "laser_high", "duct_mid", "rot_twin", "spike_alt", "mwall_twin", "laser_low", "rot_quad"],
	10: ["stair_up", "diamond_wave", "split_island", "laser_mid_pair", "duct_high", "rot_twin", "spike_tunnel", "stair_down"],
	11: ["laser_high", "laser_low", "rot_quad", "zigzag_triple", "laser_mid_pair", "spike_alt", "mwall_single", "rot_twin"],
	12: ["mwall_single", "mwall_twin", "duct_low", "stair_down", "rot_single", "spike_tunnel", "split_spiked", "mwall_twin"],
	13: ["diamond_wave", "split_island", "stair_up", "rot_single", "duct_mid", "laser_high", "spike_upper_run", "rot_twin"],
	14: ["spike_tunnel", "spike_lower_run", "rot_quad", "laser_mid_pair", "stair_up", "mwall_twin", "spike_alt", "rot_twin"],
	15: ["zigzag_triple", "stair_down", "stair_up", "rot_twin", "laser_low", "mwall_single", "diamond_wave", "duct_high"],
	16: ["duct_mid", "laser_mid_pair", "mwall_twin", "zigzag_triple", "split_spiked", "laser_high", "rot_quad", "diamond_wave"],
	17: ["rot_twin", "rot_quad", "laser_mid_pair", "split_island", "mwall_single", "spike_alt", "diamond_wave", "duct_low"],
	18: ["spike_tunnel", "rot_quad", "mwall_twin", "stair_down", "spike_upper_run", "laser_mid_pair", "rot_twin", "zigzag_triple"],
	19: ["mwall_twin", "laser_high", "laser_low", "rot_quad", "duct_mid", "zigzag_triple", "mwall_single", "stair_up"],
	20: ["zigzag_triple", "rot_quad", "mwall_twin", "laser_mid_pair", "spike_tunnel", "split_spiked", "stair_down", "diamond_wave"],
}

static func build_level(level_num: int) -> Dictionary:
	var n := clampi(level_num, 11, 200)
	var world_id := WorldThemes.get_world_id(n)
	var sub := (n - 1) % 10
	var info := LevelManager.get_level_info(n)
	var spd := float(info["speed"])
	var length := float(info["length"])
	var theme := WorldThemes.get_theme(n)
	var primary: Color = theme["primary"]
	var secondary: Color = theme["secondary"]

	var rng := RandomNumberGenerator.new()
	rng.seed = n * 16411 + world_id * 3571 + 91873

	var obs: Array = []
	var coins: Array = []
	var stars: Array = []
	var powerups: Array = []
	var star_candidates: Array[Vector2] = []
	var pu_candidates: Array[Dictionary] = []

	# Opening guiding wave + optional decorative upper/lower spike preview
	var entry_y := lerpf(360.0, 620.0, rng.randf())
	coins.append_array(_coin_arc(340.0, 680.0, MID, entry_y, 5, rng.randf_range(-60.0, 70.0)))
	if n >= 15 and n % 2 == 1:
		obs.append(_spike(560.0, BOT, 3, true, 34.0, 42.0))
	elif n >= 20:
		obs.append(_spike(560.0, TOP, 3, false, 34.0, 42.0))

	var sig_pool: Array = WORLD_SIGNATURES.get(world_id, WORLD_SIGNATURES[2])
	var x := 790.0
	var max_x := length - (920.0 if n == 200 else 650.0)
	var sec_idx := 0
	var last_mod := ""
	var pu_cycle := ["shield", "magnet", "time_warp"]
	var pu_off := (n + world_id) % 3

	while x < max_x - 360.0:
		# Pick a genuinely varied module (never repeating the exact same pattern back-to-back!)
		var mod_name := str(sig_pool[(sec_idx * 3 + sub + rng.randi_range(0, sig_pool.size() - 1)) % sig_pool.size()])
		if mod_name == last_mod:
			mod_name = str(sig_pool[(sec_idx + sub + 1) % sig_pool.size()])
		last_mod = mod_name

		var col: Color = primary if (sec_idx % 2 == 0) else secondary
		match mod_name:
			"wide_gate_up":
				var gh := rng.randf_range(205.0, 238.0)
				var gt := rng.randf_range(155.0, 265.0)
				obs.append_array(_gate(x, 78.0, gt, gt + gh, col))
				coins.append_array(_coin_line(x - 35.0, x + 115.0, gt + gh * 0.5, 4))
				star_candidates.append(Vector2(x + 39.0, gt + gh * 0.5))
				x += 430.0
			"wide_gate_low":
				var gh := rng.randf_range(205.0, 238.0)
				var gb := rng.randf_range(715.0, 825.0)
				obs.append_array(_gate(x, 78.0, gb - gh, gb, col))
				coins.append_array(_coin_line(x - 35.0, x + 115.0, gb - gh * 0.5, 4))
				star_candidates.append(Vector2(x + 39.0, gb - gh * 0.5))
				x += 430.0
			"zigzag_triple":
				obs.append_array(_gate(x, 70.0, 175.0, 405.0, primary))
				obs.append(_spike(x + 35.0, BOT, 3, true, 32.0, 38.0))
				obs.append_array(_gate(x + 300.0, 70.0, 560.0, 795.0, secondary))
				obs.append(_spike(x + 335.0, TOP, 3, false, 32.0, 38.0))
				obs.append_array(_gate(x + 600.0, 70.0, 285.0, 520.0, primary))
				coins.append_array(_coin_line(x - 10.0, x + 80.0, 290.0, 3))
				coins.append_array(_coin_line(x + 290.0, x + 380.0, 675.0, 3))
				coins.append_array(_coin_line(x + 590.0, x + 680.0, 402.0, 3))
				star_candidates.append(Vector2(x + 335.0, 675.0))
				x += 880.0
			"stair_up":
				obs.append_array(_gate(x, 68.0, 560.0, 795.0, primary))
				obs.append_array(_gate(x + 290.0, 68.0, 390.0, 625.0, secondary))
				obs.append_array(_gate(x + 580.0, 68.0, 210.0, 445.0, primary))
				coins.append_array(_coin_arc(x + 34.0, x + 614.0, 675.0, 325.0, 6, 35.0))
				star_candidates.append(Vector2(x + 614.0, 325.0))
				x += 860.0
			"stair_down":
				obs.append_array(_gate(x, 68.0, 210.0, 445.0, secondary))
				obs.append_array(_gate(x + 290.0, 68.0, 390.0, 625.0, primary))
				obs.append_array(_gate(x + 580.0, 68.0, 560.0, 795.0, secondary))
				coins.append_array(_coin_arc(x + 34.0, x + 614.0, 325.0, 675.0, 6, -35.0))
				star_candidates.append(Vector2(x + 324.0, 505.0))
				x += 860.0
			"spike_tunnel":
				obs.append(_spike(x + 90.0, TOP, 6, false, 34.0, 44.0))
				obs.append(_spike(x + 90.0, BOT, 6, true, 34.0, 44.0))
				coins.append_array(_coin_line(x - 10.0, x + 190.0, MID, 5))
				pu_candidates.append({"x": x + 90.0, "y": MID, "kind": pu_cycle[(pu_off + sec_idx) % 3]})
				x += 430.0
			"spike_alt":
				obs.append(_spike(x + 40.0, BOT, 4, true, 34.0, 46.0))
				obs.append(_spike(x + 260.0, TOP, 4, false, 34.0, 46.0))
				obs.append(_spike(x + 480.0, BOT, 4, true, 34.0, 46.0))
				coins.append_array(_coin_arc(x + 40.0, x + 480.0, 540.0, 540.0, 5, 160.0))
				star_candidates.append(Vector2(x + 260.0, 640.0))
				x += 720.0
			"spike_upper_run":
				obs.append(_spike(x + 110.0, TOP, 7, false, 34.0, 48.0))
				obs.append(_block(x + 20.0, 580.0, 180.0, BOT, col))
				coins.append_array(_coin_line(x + 20.0, x + 200.0, 410.0, 4))
				x += 440.0
			"spike_lower_run":
				obs.append(_spike(x + 110.0, BOT, 7, true, 34.0, 48.0))
				obs.append(_block(x + 20.0, TOP, 180.0, 390.0, col))
				coins.append_array(_coin_line(x + 20.0, x + 200.0, 575.0, 4))
				x += 440.0
			"split_island":
				var iy := rng.randf_range(410.0, 470.0)
				obs.append(_block(x, iy, 160.0, iy + 120.0, col))
				coins.append_array(_coin_line(x, x + 160.0, clampf(iy - 95.0, TOP + 70.0, MID), 4))
				coins.append_array(_coin_line(x, x + 160.0, clampf(iy + 215.0, MID, BOT - 70.0), 4))
				star_candidates.append(Vector2(x + 80.0, clampf(iy - 95.0, TOP + 70.0, MID)))
				x += 480.0
			"split_spiked":
				var iy := 420.0
				obs.append(_block(x, iy, 165.0, iy + 125.0, col))
				obs.append(_spike(x + 82.0, iy, 3, true, 32.0, 38.0))
				obs.append(_spike(x + 82.0, iy + 125.0, 3, false, 32.0, 38.0))
				coins.append_array(_coin_line(x - 10.0, x + 175.0, 235.0, 4))
				coins.append_array(_coin_line(x - 10.0, x + 175.0, 745.0, 4))
				star_candidates.append(Vector2(x + 82.0, 235.0))
				x += 500.0
			"duct_mid":
				obs.append(_block(x, TOP, 330.0, 382.0, col))
				obs.append(_block(x, 606.0, 330.0, BOT, col))
				coins.append_array(_coin_line(x + 40.0, x + 290.0, 494.0, 5))
				star_candidates.append(Vector2(x + 165.0, 494.0))
				x += 570.0
			"duct_high":
				obs.append(_block(x, TOP, 320.0, 210.0, col))
				obs.append(_block(x, 428.0, 320.0, BOT, col))
				coins.append_array(_coin_line(x + 35.0, x + 285.0, 319.0, 5))
				star_candidates.append(Vector2(x + 160.0, 319.0))
				x += 560.0
			"duct_low":
				obs.append(_block(x, TOP, 320.0, 558.0, col))
				obs.append(_block(x, 774.0, 320.0, BOT, col))
				coins.append_array(_coin_line(x + 35.0, x + 285.0, 666.0, 5))
				star_candidates.append(Vector2(x + 160.0, 666.0))
				x += 560.0
			"rot_single":
				var ry := rng.randf_range(310.0, 680.0)
				obs.append(_rot(x + 95.0, ry, rng.randf_range(82.0, 96.0), 2, (1.7 + float(sub) * 0.05) * (1.0 if sec_idx % 2 == 0 else -1.0), rng.randf_range(0.0, TAU)))
				var sy := 220.0 if ry > MID else 770.0
				coins.append_array(_coin_arc(x - 30.0, x + 220.0, sy, sy, 4, 24.0 if sy < MID else -24.0))
				star_candidates.append(Vector2(x + 95.0, sy))
				x += 460.0
			"rot_twin":
				obs.append(_rot(x + 60.0, 290.0, 82.0, 2, 1.95, 0.2))
				obs.append(_rot(x + 320.0, 700.0, 82.0, 2, -1.95, 1.0))
				coins.append_array(_coin_arc(x - 10.0, x + 390.0, 630.0, 340.0, 5, 35.0))
				star_candidates.append(Vector2(x + 190.0, MID))
				x += 620.0
			"rot_quad":
				obs.append(_rot(x + 110.0, MID, 90.0, 4, 1.48 * (1.0 if sec_idx % 2 == 0 else -1.0), rng.randf_range(0.0, TAU)))
				coins.append_array(_coin_line(x, x + 220.0, 225.0, 4))
				coins.append_array(_coin_line(x, x + 220.0, 765.0, 4))
				star_candidates.append(Vector2(x + 110.0, 225.0))
				x += 490.0
			"laser_high":
				obs.append(_sync_laser(x + 65.0, TOP + 18.0, rng.randf_range(520.0, 575.0), spd, 2.05, 0.58, 0.92))
				coins.append_array(_coin_line(x - 25.0, x + 155.0, 725.0, 4))
				x += 420.0
			"laser_low":
				obs.append(_sync_laser(x + 65.0, rng.randf_range(395.0, 455.0), BOT - 18.0, spd, 2.05, 0.58, 0.92))
				coins.append_array(_coin_line(x - 25.0, x + 155.0, 245.0, 4))
				x += 420.0
			"laser_mid_pair":
				obs.append(_sync_laser(x + 70.0, 304.0, 688.0, spd, 2.1, 0.58, 0.90))
				coins.append_array(_coin_line(x - 15.0, x + 160.0, 210.0, 3))
				coins.append_array(_coin_line(x - 15.0, x + 160.0, 780.0, 3))
				x += 420.0
			"mwall_single":
				obs.append(_mwall(x + 70.0, 216.0, 640.0, 48.0, 158.0, 1.48 + float(sub) * 0.03, rng.randf_range(0.0, TAU)))
				coins.append_array(_coin_line(x - 35.0, x + 170.0, MID, 4))
				pu_candidates.append({"x": x - 85.0, "y": MID, "kind": pu_cycle[(pu_off + sec_idx) % 3]})
				x += 450.0
			"mwall_twin":
				obs.append(_mwall(x + 60.0, 216.0, 640.0, 46.0, 154.0, 1.58, 0.0))
				obs.append(_mwall(x + 340.0, 216.0, 640.0, 46.0, 154.0, 1.58, PI))
				coins.append_array(_coin_arc(x + 40.0, x + 360.0, 340.0, 620.0, 5, 30.0))
				star_candidates.append(Vector2(x + 200.0, 285.0))
				x += 610.0
			"diamond_wave":
				# Floating neon diamond-style coin arc between two alternating half-pillars
				obs.append(_block(x, TOP, 64.0, 340.0, primary))
				obs.append(_block(x + 240.0, 645.0, 64.0, BOT, secondary))
				obs.append(_spike(x + 32.0, 340.0, 2, false, 30.0, 34.0))
				obs.append(_spike(x + 272.0, 645.0, 2, true, 30.0, 34.0))
				coins.append_array(_coin_line(x - 10.0, x + 80.0, 560.0, 3))
				coins.append_array(_coin_line(x + 220.0, x + 310.0, 360.0, 3))
				star_candidates.append(Vector2(x + 150.0, 490.0))
				x += 560.0
		sec_idx += 1

	# Final Portal Approach (Grand 200 Finale Runway!)
	var portal_y := MID if (n == 200 or n % 3 == 0) else (415.0 if n % 2 == 0 else 565.0)
	if n == 200:
		obs.append(_sync_laser(length - 780.0, 304.0, 688.0, spd, 2.1, 0.56, 0.88))
		obs.append(_spike(length - 440.0, TOP, 6, false, 34.0, 44.0))
		obs.append(_spike(length - 440.0, BOT, 6, true, 34.0, 44.0))
		coins.append_array(_coin_arc(length - 640.0, length - 180.0, MID, MID, 9, 90.0))
	else:
		coins.append_array(_coin_arc(maxf(x, length - 520.0), length - 180.0, portal_y, portal_y, 5, 48.0))

	if star_candidates.size() >= 3:
		stars.append({"idx": 0, "x": star_candidates[0].x, "y": star_candidates[0].y})
		var mid_i := int(star_candidates.size() * 0.5)
		stars.append({"idx": 1, "x": star_candidates[mid_i].x, "y": star_candidates[mid_i].y})
		stars.append({"idx": 2, "x": star_candidates[star_candidates.size() - 1].x, "y": star_candidates[star_candidates.size() - 1].y})
	else:
		stars.append({"idx": 0, "x": length * 0.28, "y": MID})
		stars.append({"idx": 1, "x": length * 0.56, "y": MID})
		stars.append({"idx": 2, "x": length * 0.80, "y": MID})

	var wanted_pu := 3 if (n % 5 == 0 or n == 200) else 2
	for p_i in range(mini(wanted_pu, pu_candidates.size())):
		var idx_p := mini(int(float(p_i) * float(pu_candidates.size()) / float(wanted_pu)), pu_candidates.size() - 1)
		powerups.append(pu_candidates[idx_p])
	if powerups.is_empty():
		powerups.append({"x": 620.0, "y": MID, "kind": pu_cycle[pu_off]})

	return {
		"length": length,
		"portal_y": portal_y,
		"is_finale": (n % 10 == 0),
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": powerups,
		"signs": [],
	}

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
