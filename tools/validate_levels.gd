extends Node

## Automated Fairness & Physics-Trajectory Reachability Validator for GRAVITY FLIP.
## Runs real hold-to-rise / release-to-fall physics dynamics (matching player.gd exactly)
## forward from spawn (x=150, y=496) to the ExitPortal for ALL 10 levels, accounting for:
## - exact EnergyBlock rectangles
## - exact EnergySpikes inset hitboxes
## - exact LaserGate ON/OFF states at arrival time t
## - exact MovingWall sinusoidal position at arrival time t
## - exact RotatingTrap blade angle & line-segment collision at arrival time t
## - exact player hitbox radius (15px) plus safety margin!

const TOP := 116.0
const BOT := 876.0
const MIN_Y := TOP + 18.0
const MAX_Y := BOT - 18.0
const PLAYER_R := 15.0
const GRAVITY := 1380.0
const THRUST := 1520.0
const TURN_ASSIST := 1.38
const MAX_UP := -450.0
const MAX_DOWN := 490.0

func _ready() -> void:
	print("=== GRAVITY FLIP 50-LEVEL PHYSICS & FAIRNESS VALIDATOR ===")
	var total_issues := 0
	var all_solvable := true

	for lvl in range(1, 51):
		var info := LevelManager.get_level_info(lvl)
		var spd := float(info["speed"])
		var layout: Dictionary = World1Layouts.build_level(lvl) if lvl <= 10 else WorldExpansionLayouts.build_level(lvl)
		var length := float(layout["length"])
		var obs: Array = layout["obstacles"]

		var static_issues := _check_static_fairness(lvl, spd, layout)
		total_issues += static_issues.size()
		for msg in static_issues:
			print("  [STATIC] %s" % msg)

		var sim := _simulate_reachability(lvl, spd, length, obs, 6.0)
		var status := "SOLVABLE" if bool(sim["solved"]) else "BLOCKED!"
		if not bool(sim["solved"]):
			all_solvable = false
			total_issues += 1
		print("[LEVEL %02d - %-17s] %s | reached=%.1f%% (x=%.0f/%.0f) | tightest=%.0fpx at x=%.0f (%.0f%%) | path_pts=%d" % [
			lvl,
			str(WorldThemes.get_theme(lvl)["title"]),
			status,
			float(sim["max_pct"]),
			float(sim["max_x"]),
			length,
			float(sim["min_safe_span"]),
			float(sim["choke_x"]),
			(float(sim["choke_x"]) - 150.0) / (length - 150.0) * 100.0,
			int(sim["path_len"]),
		])
		if float(sim["min_safe_span"]) < 36.0 and bool(sim["solved"]):
			print("    [WARN] Narrow corridor (<36px surviving y-band) at x=%.0f!" % float(sim["choke_x"]))

	print("=== VALIDATOR SUMMARY: %s | %d ISSUE(S) ===" % [("ALL 50 LEVELS PHYSICALLY SOLVABLE" if all_solvable else "UNSOLVABLE LEVEL DETECTED"), total_issues])
	get_tree().quit(0 if (all_solvable and total_issues == 0) else 1)

func _check_static_fairness(lvl: int, spd: float, layout: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var length := float(layout["length"])
	var obs: Array = layout["obstacles"]
	var stars: Array = layout["stars"]
	var coins: Array = layout["coins"]
	var blocks: Array[Rect2] = []
	var spikes: Array[Rect2] = []

	for item in obs:
		var t := str(item["type"])
		var ox := float(item["x"])
		if ox < 500.0:
			out.append("L%02d early obstacle x=%.0f (<500px)" % [lvl, ox])
		match t:
			"block":
				var r := Rect2(ox - float(item["w"]) * 0.5, float(item["y"]) - float(item["h"]) * 0.5, float(item["w"]), float(item["h"]))
				if r.position.y < TOP - 1.0 or r.end.y > BOT + 1.0:
					out.append("L%02d block outside rail bounds x=%.0f" % [lvl, ox])
				blocks.append(r)
			"spike":
				var tw := float(item["count"]) * float(item["w"])
				var sh := float(item["h"])
				var sy := float(item["y"]) - (sh if bool(item["up"]) else 0.0)
				spikes.append(Rect2(ox - tw * 0.5 + 7.0, sy, maxf(10.0, tw - 14.0), sh * 0.85))
			"laser":
				var lh := float(item["h"])
				var yt := float(item["y"]) - lh * 0.5
				var yb := float(item["y"]) + lh * 0.5
				var off_t := float(item["off"])
				var warn_t := float(item["warn"])
				var on_t := float(item["on"])
				var phase := float(item["phase"])
				var cyc := off_t + warn_t + on_t
				var arr_t := (ox - 150.0) / spd
				var st := fposmod(phase + arr_t, cyc)
				var side_gap := (yt - TOP >= 175.0) or (BOT - yb >= 175.0)
				var safe_off := (st >= 0.55 and st <= off_t - 0.55)
				if not (safe_off or side_gap):
					out.append("L%02d unfair laser x=%.0f (state_t=%.2f/%.2f)" % [lvl, ox, st, off_t])
				if not side_gap:
					out.append("L%02d FULL-HEIGHT laser x=%.0f (no physical bypass if timing drifts!)" % [lvl, ox])
			"mwall":
				var mh := float(item["h"])
				var y0 := float(item["y"])
				var y1 := y0 + float(item["dy"])
				if y0 - mh * 0.5 < TOP - 1.0 or y1 + mh * 0.5 > BOT + 1.0:
					out.append("L%02d mwall clips rails x=%.0f" % [lvl, ox])
			"rot":
				var ry := float(item["y"])
				var rl := float(item["len"])
				if (ry - rl - TOP < 120.0) and (BOT - (ry + rl) < 120.0):
					out.append("L%02d rot tight around blades x=%.0f" % [lvl, ox])

	# Vertical block gap check
	for i in range(blocks.size()):
		for j in range(i + 1, blocks.size()):
			var a := blocks[i]
			var b := blocks[j]
			if a.position.x < b.end.x and a.end.x > b.position.x:
				var gap := maxf(b.position.y - a.end.y, a.position.y - b.end.y)
				if gap >= 0.0 and gap < 150.0:
					out.append("L%02d narrow block gap=%.0fpx at x=%.0f" % [lvl, gap, a.position.x])

	# Check collectibles clear of blocks & spikes
	for st in stars:
		var p := Vector2(float(st["x"]), float(st["y"]))
		for r in blocks:
			if r.grow(4.0).has_point(p):
				out.append("L%02d star %d inside block %s" % [lvl, int(st["idx"]), str(p)])
		for r in spikes:
			if r.grow(4.0).has_point(p):
				out.append("L%02d star %d inside spike %s" % [lvl, int(st["idx"]), str(p)])
	for cp in coins:
		for r in blocks:
			if r.grow(4.0).has_point(cp):
				out.append("L%02d coin inside block %s" % [lvl, str(cp)])
		for r in spikes:
			if r.grow(4.0).has_point(cp):
				out.append("L%02d coin inside spike %s" % [lvl, str(cp)])

	# Check power-up spawns are clear of blocks & spikes and inside safe corridor
	for pu in layout.get("powerups", []):
		var pp := Vector2(float(pu["x"]), float(pu["y"]))
		if pp.y < TOP + 60.0 or pp.y > BOT - 60.0:
			out.append("L%02d powerup %s too close to rail %s" % [lvl, str(pu["kind"]), str(pp)])
		for r in blocks:
			if r.grow(24.0).has_point(pp):
				out.append("L%02d powerup %s too close to block %s" % [lvl, str(pu["kind"]), str(pp)])
		for r in spikes:
			if r.grow(24.0).has_point(pp):
				out.append("L%02d powerup %s too close to spike %s" % [lvl, str(pu["kind"]), str(pp)])

	# Portal reachability
	var portal_y := float(layout["portal_y"])
	if portal_y < TOP + 70.0 or portal_y > BOT - 70.0:
		out.append("L%02d portal y=%.0f too close to rail" % [lvl, portal_y])
	if length < 3500.0:
		out.append("L%02d unexpectedly short length %.0f" % [lvl, length])

	return out

func _step_vy(vy: float, hold: bool, dt: float) -> float:
	if hold:
		var a := THRUST * (TURN_ASSIST if vy > 0.0 else 1.0)
		vy -= a * dt
	else:
		var a := GRAVITY * (TURN_ASSIST if vy < 0.0 else 1.0)
		vy += a * dt
	return clampf(vy, MAX_UP, MAX_DOWN)

func _collides(x: float, y: float, t: float, obs: Array, pad: float) -> bool:
	var r := PLAYER_R + pad
	var pos := Vector2(x, y)

	for item in obs:
		var ox := float(item["x"])
		# Fast broadphase X reject
		if absf(x - ox) > 520.0:
			continue
		var type := str(item["type"])
		match type:
			"block":
				var hw := float(item["w"]) * 0.5
				var hh := float(item["h"]) * 0.5
				var oy := float(item["y"])
				var rect := Rect2(ox - hw, oy - hh, hw * 2.0, hh * 2.0)
				var closest := Vector2(clampf(x, rect.position.x, rect.end.x), clampf(y, rect.position.y, rect.end.y))
				if pos.distance_to(closest) < r:
					return true
			"spike":
				var tw := float(item["count"]) * float(item["w"])
				var sh := float(item["h"])
				var rect_w := maxf(12.0, tw - 14.0)
				var rect_h := maxf(14.0, sh * 0.72)
				var sy := float(item["y"]) + (-1.0 if bool(item["up"]) else 1.0) * (sh * 0.36)
				var rect := Rect2(ox - rect_w * 0.5, sy - rect_h * 0.5, rect_w, rect_h)
				var closest := Vector2(clampf(x, rect.position.x, rect.end.x), clampf(y, rect.position.y, rect.end.y))
				if pos.distance_to(closest) < r:
					return true
			"laser":
				var off_t := float(item["off"])
				var warn_t := float(item["warn"])
				var on_t := float(item["on"])
				var phase := float(item["phase"])
				var cyc := off_t + warn_t + on_t
				var st := fposmod(phase + t, cyc)
				if st >= off_t + warn_t:
					var lh := maxf(24.0, float(item["h"]) - 20.0)
					var oy := float(item["y"])
					var rect := Rect2(ox - 6.0, oy - lh * 0.5, 12.0, lh)
					var closest := Vector2(clampf(x, rect.position.x, rect.end.x), clampf(y, rect.position.y, rect.end.y))
					if pos.distance_to(closest) < r:
						return true
			"mwall":
				var hw := float(item["w"]) * 0.5
				var hh := float(item["h"]) * 0.5
				var u := 0.5 + 0.5 * sin(t * float(item["speed"]) + float(item["phase"]))
				var oy := float(item["y"]) + float(item["dy"]) * u
				var rect := Rect2(ox - hw, oy - hh, hw * 2.0, hh * 2.0)
				var closest := Vector2(clampf(x, rect.position.x, rect.end.x), clampf(y, rect.position.y, rect.end.y))
				if pos.distance_to(closest) < r:
					return true
			"rot":
				var oy := float(item["y"])
				var bl := float(item["len"])
				var dist_c := pos.distance_to(Vector2(ox, oy))
				if dist_c > bl + r + 8.0:
					continue
				if dist_c < 14.0 + r:
					return true
				var ang := float(item["phase"]) + t * float(item["speed"])
				var arms := 2 if int(item["count"]) == 4 else 1
				for i in range(arms):
					var a := ang + float(i) * (PI * 0.5)
					var dir := Vector2(cos(a), sin(a)) * (bl - 10.0)
					var p0 := Vector2(ox, oy) - dir
					var p1 := Vector2(ox, oy) + dir
					var seg_d := _dist_to_segment(pos, p0, p1)
					if seg_d < 6.0 + r:
						return true
	return false

func _dist_to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var len_sq := ab.length_squared()
	if len_sq < 0.001:
		return p.distance_to(a)
	var u := clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * u)

func _simulate_reachability(_lvl: int, spd: float, length: float, obs: Array, safety_pad: float) -> Dictionary:
	# Grid over (y_bin, vy_bin), advancing dt = 0.05s (3 physics frames at 60Hz)
	var dt := 0.05
	var y_step := 18.0
	var vy_step := 90.0
	var y_bins := int((MAX_Y - MIN_Y) / y_step) + 1
	var vy_bins := int((MAX_DOWN - MAX_UP) / vy_step) + 1

	var states := {} # Vector2i -> Vector2(y, vy)
	var start_yb := clampi(int(round((496.0 - MIN_Y) / y_step)), 0, y_bins - 1)
	var start_vb := clampi(int(round((0.0 - MAX_UP) / vy_step)), 0, vy_bins - 1)
	states[Vector2i(start_yb, start_vb)] = Vector2(496.0, 0.0)

	var x := 150.0
	var t := 0.0
	var max_x := x
	var min_safe_span := 999.0
	var choke_x := x
	var steps := 0

	while x < length and not states.is_empty():
		var next_states := {}
		var nt := t + dt
		var nx := x + spd * dt
		var min_y_alive := 9999.0
		var max_y_alive := -1.0

		for k in states.keys():
			var sv: Vector2 = states[k]
			for hold in [false, true]:
				var nvy := _step_vy(sv.y, hold, dt)
				var ny := clampf(sv.x + nvy * dt, MIN_Y, MAX_Y)
				if ny == MIN_Y and nvy < 0.0:
					nvy = 0.0
				elif ny == MAX_Y and nvy > 0.0:
					nvy = 0.0
				if not _collides(nx, ny, nt, obs, safety_pad):
					var yb := clampi(int(round((ny - MIN_Y) / y_step)), 0, y_bins - 1)
					var vb := clampi(int(round((nvy - MAX_UP) / vy_step)), 0, vy_bins - 1)
					var nk := Vector2i(yb, vb)
					if not next_states.has(nk):
						next_states[nk] = Vector2(ny, nvy)
						if ny < min_y_alive:
							min_y_alive = ny
						if ny > max_y_alive:
							max_y_alive = ny

		states = next_states
		x = nx
		t = nt
		steps += 1
		if not states.is_empty():
			max_x = x
			if x >= 450.0:
				var span := max_y_alive - min_y_alive
				if span < min_safe_span:
					min_safe_span = span
					choke_x = x

	return {
		"solved": (x >= length and not states.is_empty()),
		"max_x": max_x,
		"max_pct": clampf((max_x - 150.0) / maxf(1.0, length - 150.0) * 100.0, 0.0, 100.0),
		"min_safe_span": min_safe_span if min_safe_span < 999.0 else 0.0,
		"choke_x": choke_x,
		"path_len": steps,
	}
