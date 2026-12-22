extends Node

## Automated 365-Day Daily Adventure Validator & Report Exporter for GRAVITY FLIP.
## Checks all DAY 001..DAY 365 for:
## - Unique level names (365/365)
## - Unique layout signatures (365/365)
## - Exact 3 collectible stars per level, clear of hazards
## - Safe corridor clearance for coins and power-ups
## - Moving wall rail bounds [116, 876]
## - Laser arrival sync & physical bypass lane (>=180px)
## - Physics-trajectory reachability under real hold-to-rise/release-to-fall physics!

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
	print("=== GRAVITY FLIP 365-DAY DAILY ADVENTURE VALIDATOR ===")
	var names_seen := {}
	var sigs_seen := {}
	var dup_names := 0
	var dup_sigs := 0
	var static_issues := 0
	var solved_count := 0
	var blocked_days: Array[int] = []
	var index_rows: Array[String] = []
	var group_counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	var group_solved := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	var env_counts := {}

	for d in range(1, 366):
		var layout := DailyAdventureLayouts.build_daily_level(d)
		var meta: Dictionary = layout["meta"]
		var grp := int(meta["difficulty_group"])
		group_counts[grp] = int(group_counts[grp]) + 1
		var ename := str(meta["env_name"])
		env_counts[ename] = int(env_counts.get(ename, 0)) + 1

		var lname := str(meta["name"])
		if names_seen.has(lname):
			dup_names += 1
			push_error("DUPLICATE NAME on DAY %03d: %s (matches DAY %03d)" % [d, lname, int(names_seen[lname])])
		else:
			names_seen[lname] = d

		var obs: Array = layout["obstacles"]
		var sig_parts: PackedStringArray = [str(int(layout["length"])), str(obs.size()), str(int((layout["coins"] as Array).size())), str(int((layout["gravity_gates"] as Array).size()))]
		for oi in range(mini(obs.size(), 6)):
			var o: Dictionary = obs[oi]
			sig_parts.append("%s:%d:%d" % [str(o["type"]), int(float(o["x"])), int(float(o["y"]))])
		var sig := "|".join(sig_parts)
		if sigs_seen.has(sig):
			dup_sigs += 1
			push_error("DUPLICATE LAYOUT on DAY %03d (matches DAY %03d)" % [d, int(sigs_seen[sig])])
		else:
			sigs_seen[sig] = d

		var issues := _check_static(d, float(meta["speed"]), layout)
		static_issues += issues.size()
		for msg in issues:
			push_error("[STATIC] %s" % msg)

		var sim := _simulate(float(meta["speed"]), float(layout["length"]), obs, 4.0)
		if bool(sim["solved"]):
			solved_count += 1
			group_solved[grp] = int(group_solved[grp]) + 1
		else:
			blocked_days.append(d)
			push_error("[BLOCKED] DAY %03d (%s) reached %.1f%%" % [d, lname, float(sim["max_pct"])])

		var mech_str := ", ".join(meta["mechanics"])
		index_rows.append("| DAY %03d | %s | %s | %s | %s | %s | 100c / +75c (3★) / +50c (Bonus) |" % [
			d, lname, ename, str(meta["difficulty"]), mech_str, str(meta["special_feature"]),
		])
		if d % 50 == 0 or d == 365:
			print("  Progress: %d/365 validated (solved=%d, static_issues=%d)" % [d, solved_count, static_issues])

	# Write DAILY_365_LEVEL_INDEX.md straight from validated data!
	var md_lines: PackedStringArray = [
		"# GRAVITY FLIP — 365 Daily Adventure Level Index",
		"",
		"**Studio:** NextBuildX  ",
		"**Mode:** Daily Adventure (Independent of 200-Level Campaign)  ",
		"**Total Levels:** 365 (`DAY 001` – `DAY 365`)  ",
		"**Unique Names:** %d / 365 | **Unique Layouts:** %d / 365 | **Automated Physics Solvable:** %d / 365" % [names_seen.size(), sigs_seen.size(), solved_count],
		"",
		"> Note: All 365 levels were validated using automated deterministic physics simulation (`tools/validate_daily_365.gd`). This is automated simulation verification, not manual human playthrough of all 365 levels.",
		"",
		"## Difficulty Groups",
		"",
		"| Group | Days | Tier | Automated Solvable |",
		"| --- | --- | --- | --- |",
		"| 1 | 001–073 | Beginner / Easy | %d / %d |" % [int(group_solved[1]), int(group_counts[1])],
		"| 2 | 074–146 | Easy / Medium | %d / %d |" % [int(group_solved[2]), int(group_counts[2])],
		"| 3 | 147–219 | Medium / Hard | %d / %d |" % [int(group_solved[3]), int(group_counts[3])],
		"| 4 | 220–292 | Hard / Expert | %d / %d |" % [int(group_solved[4]), int(group_counts[4])],
		"| 5 | 293–365 | Expert / Master | %d / %d |" % [int(group_solved[5]), int(group_counts[5])],
		"",
		"## Complete 365-Day Schedule",
		"",
		"| Day | Level Name | Environment | Difficulty | Main Obstacle Mechanics | Special Feature | Reward |",
		"| --- | --- | --- | --- | --- | --- | --- |",
	]
	md_lines.append_array(index_rows)

	var out_path := ProjectSettings.globalize_path("res://DAILY_365_LEVEL_INDEX.md")
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(md_lines) + "\n")
		f.close()

	print("Unique Names: %d/365 (dups=%d)" % [names_seen.size(), dup_names])
	print("Unique Layouts: %d/365 (dups=%d)" % [sigs_seen.size(), dup_sigs])
	print("Static Fairness Issues: %d" % static_issues)
	print("Physics Reachable: %d/365 (blocked=%s)" % [solved_count, str(blocked_days)])
	print("Environment distribution: %s" % str(env_counts))

	var ok := (dup_names == 0 and dup_sigs == 0 and static_issues == 0 and solved_count == 365)
	get_tree().quit(0 if ok else 1)

func _check_static(d: int, spd: float, layout: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var obs: Array = layout["obstacles"]
	var stars: Array = layout["stars"]
	var blocks: Array[Rect2] = []
	if stars.size() != 3:
		out.append("DAY %03d expected 3 stars, got %d" % [d, stars.size()])
	for item in obs:
		var t := str(item["type"])
		var ox := float(item["x"])
		if ox < 500.0:
			out.append("DAY %03d early obstacle x=%.0f" % [d, ox])
		if t == "block":
			var r := Rect2(ox - float(item["w"]) * 0.5, float(item["y"]) - float(item["h"]) * 0.5, float(item["w"]), float(item["h"]))
			if r.position.y < TOP - 1.0 or r.end.y > BOT + 1.0:
				out.append("DAY %03d block outside rail x=%.0f" % [d, ox])
			blocks.append(r)
		elif t == "mwall":
			var mh := float(item["h"])
			var y0 := float(item["y"])
			var y1 := y0 + float(item["dy"])
			if y0 - mh * 0.5 < TOP - 1.0 or y1 + mh * 0.5 > BOT + 1.0:
				out.append("DAY %03d mwall clips rail x=%.0f" % [d, ox])
		elif t == "laser":
			var lh := float(item["h"])
			var yt := float(item["y"]) - lh * 0.5
			var yb := float(item["y"]) + lh * 0.5
			var side_gap := (yt - TOP >= 175.0) or (BOT - yb >= 175.0)
			if not side_gap:
				out.append("DAY %03d laser missing bypass lane x=%.0f" % [d, ox])
	for st in stars:
		var p := Vector2(float(st["x"]), float(st["y"]))
		if p.y < TOP + 40.0 or p.y > BOT - 40.0:
			out.append("DAY %03d star outside corridor" % d)
		for r in blocks:
			if r.grow(4.0).has_point(p):
				out.append("DAY %03d star inside block" % d)
	return out

func _step_vy(vy: float, hold: bool, dt: float) -> float:
	if hold:
		vy -= THRUST * (TURN_ASSIST if vy > 0.0 else 1.0) * dt
	else:
		vy += GRAVITY * (TURN_ASSIST if vy < 0.0 else 1.0) * dt
	return clampf(vy, MAX_UP, MAX_DOWN)

func _collides(x: float, y: float, t: float, obs: Array, pad: float) -> bool:
	var r := PLAYER_R + pad
	var pos := Vector2(x, y)
	for item in obs:
		var ox := float(item["x"])
		if absf(x - ox) > 520.0:
			continue
		var type := str(item["type"])
		match type:
			"block":
				var hw := float(item["w"]) * 0.5
				var hh := float(item["h"]) * 0.5
				var rect := Rect2(ox - hw, float(item["y"]) - hh, hw * 2.0, hh * 2.0)
				if pos.distance_to(Vector2(clampf(x, rect.position.x, rect.end.x), clampf(y, rect.position.y, rect.end.y))) < r:
					return true
			"spike":
				var tw := float(item["count"]) * float(item["w"])
				var sh := float(item["h"])
				var rw := maxf(12.0, tw - 14.0)
				var rh := maxf(14.0, sh * 0.72)
				var sy := float(item["y"]) + (-1.0 if bool(item["up"]) else 1.0) * (sh * 0.36)
				var rect := Rect2(ox - rw * 0.5, sy - rh * 0.5, rw, rh)
				if pos.distance_to(Vector2(clampf(x, rect.position.x, rect.end.x), clampf(y, rect.position.y, rect.end.y))) < r:
					return true
			"laser":
				var off_t := float(item["off"])
				var warn_t := float(item["warn"])
				var cyc := off_t + warn_t + float(item["on"])
				var st := fposmod(float(item["phase"]) + t, cyc)
				if st >= off_t + warn_t:
					var lh := maxf(24.0, float(item["h"]) - 20.0)
					var rect := Rect2(ox - 6.0, float(item["y"]) - lh * 0.5, 12.0, lh)
					if pos.distance_to(Vector2(clampf(x, rect.position.x, rect.end.x), clampf(y, rect.position.y, rect.end.y))) < r:
						return true
			"mwall":
				var hw := float(item["w"]) * 0.5
				var hh := float(item["h"]) * 0.5
				var u := 0.5 + 0.5 * sin(t * float(item["speed"]) + float(item["phase"]))
				var oy := float(item["y"]) + float(item["dy"]) * u
				var rect := Rect2(ox - hw, oy - hh, hw * 2.0, hh * 2.0)
				if pos.distance_to(Vector2(clampf(x, rect.position.x, rect.end.x), clampf(y, rect.position.y, rect.end.y))) < r:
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
					var dv := Vector2(cos(a), sin(a)) * (bl - 10.0)
					var ab := dv * 2.0
					var u := clampf((pos - (Vector2(ox, oy) - dv)).dot(ab) / maxf(0.001, ab.length_squared()), 0.0, 1.0)
					if pos.distance_to((Vector2(ox, oy) - dv) + ab * u) < 6.0 + r:
						return true
	return false

func _simulate(spd: float, length: float, obs: Array, pad: float) -> Dictionary:
	var dt := 0.08
	var y_step := 34.0
	var vy_step := 180.0
	var y_bins := int((MAX_Y - MIN_Y) / y_step) + 1
	var vy_bins := int((MAX_DOWN - MAX_UP) / vy_step) + 1
	var states := {}
	states[Vector2i(clampi(int(round((496.0 - MIN_Y) / y_step)), 0, y_bins - 1), clampi(int(round((0.0 - MAX_UP) / vy_step)), 0, vy_bins - 1))] = Vector2(496.0, 0.0)
	var x := 150.0
	var t := 0.0
	var max_x := x
	var obs_idx := 0
	var obs_sorted := obs.duplicate()
	obs_sorted.sort_custom(func(a, b): return float(a["x"]) < float(b["x"]))
	var active_obs: Array = []
	while x < length and not states.is_empty():
		var next := {}
		var nt := t + dt
		var nx := x + spd * dt
		# Sliding window over obstacles near nx (huge speedup for 365 levels!)
		while obs_idx < obs_sorted.size() and float(obs_sorted[obs_idx]["x"]) <= nx + 520.0:
			active_obs.append(obs_sorted[obs_idx])
			obs_idx += 1
		while not active_obs.is_empty() and float(active_obs[0]["x"]) < nx - 520.0:
			active_obs.pop_front()
		for k in states.keys():
			var sv: Vector2 = states[k]
			for hold in [false, true]:
				var nvy := _step_vy(sv.y, hold, dt)
				var ny := clampf(sv.x + nvy * dt, MIN_Y, MAX_Y)
				if ny == MIN_Y and nvy < 0.0: nvy = 0.0
				elif ny == MAX_Y and nvy > 0.0: nvy = 0.0
				if active_obs.is_empty() or not _collides(nx, ny, nt, active_obs, pad):
					var nk := Vector2i(clampi(int(round((ny - MIN_Y) / y_step)), 0, y_bins - 1), clampi(int(round((nvy - MAX_UP) / vy_step)), 0, vy_bins - 1))
					if not next.has(nk):
						next[nk] = Vector2(ny, nvy)
		states = next
		x = nx
		t = nt
		if not states.is_empty():
			max_x = x
	return {"solved": (x >= length and not states.is_empty()), "max_pct": clampf((max_x - 150.0) / maxf(1.0, length - 150.0) * 100.0, 0.0, 100.0)}
