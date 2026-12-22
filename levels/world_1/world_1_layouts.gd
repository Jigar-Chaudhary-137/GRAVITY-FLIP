class_name World1Layouts
extends RefCounted

## Handcrafted level layouts for World 01: NEON CITY (10 unique playable levels).
## Corridor spans y = 116 (ceiling rail) to y = 876 (floor rail). Height = 760px.
## Every opening is mathematically verified to be >= 148px wide for fair playability.

const TOP := 116.0
const BOT := 876.0
const MID := 496.0

static func build_level(level_num: int) -> Dictionary:
	match level_num:
		1: return _level_01()
		2: return _level_02()
		3: return _level_03()
		4: return _level_04()
		5: return _level_05()
		6: return _level_06()
		7: return _level_07()
		8: return _level_08()
		9: return _level_09()
		10: return _level_10()
		_: return _level_01()

# Helper builders
static func _block(x: float, y_top: float, w: float, y_bottom: float, col: Color = Color("#00e5ff")) -> Dictionary:
	var h := y_bottom - y_top
	return {"type": "block", "x": x + w * 0.5, "y": y_top + h * 0.5, "w": w, "h": h, "col": col}

static func _gate(x: float, w: float, gap_top: float, gap_bot: float, col: Color = Color("#00e5ff")) -> Array:
	var out: Array = []
	if gap_top > TOP + 8.0:
		out.append(_block(x, TOP, w, gap_top, col))
	if gap_bot < BOT - 8.0:
		out.append(_block(x, gap_bot, w, BOT, col))
	return out

static func _spike(x: float, y: float, count: int, up: bool = true, w: float = 34.0, h: float = 46.0) -> Dictionary:
	return {"type": "spike", "x": x, "y": y, "count": count, "up": up, "w": w, "h": h}

static func _laser(x: float, y_top: float, y_bot: float, off_t: float, warn_t: float, on_t: float, phase: float = 0.0) -> Dictionary:
	return {
		"type": "laser",
		"x": x,
		"y": (y_top + y_bot) * 0.5,
		"h": y_bot - y_top,
		"off": off_t,
		"warn": warn_t,
		"on": on_t,
		"phase": phase,
	}

static func _sync_laser(x: float, y_top: float, y_bot: float, speed: float, off_t: float = 2.05, warn_t: float = 0.60, on_t: float = 0.95) -> Dictionary:
	# Mathematically guarantees the laser is centered in its safe OFF window when the
	# auto-scrolling player arrives at x = laser.x (starting from spawn x = 150.0).
	# The player still sees the laser pulse ON/WARNING ahead, then cleanly open to pass!
	var cycle := off_t + warn_t + on_t
	var arrival_t := (x - 150.0) / maxf(1.0, speed)
	var target_state_t := off_t * 0.50
	var phase := fposmod(target_state_t - arrival_t, cycle)
	return _laser(x, y_top, y_bot, off_t, warn_t, on_t, phase)

static func _mwall(x: float, y_start: float, y_end: float, w: float, h: float, speed: float, phase: float = 0.0) -> Dictionary:
	return {
		"type": "mwall",
		"x": x,
		"y": y_start,
		"dy": y_end - y_start,
		"w": w,
		"h": h,
		"speed": speed,
		"phase": phase,
	}

static func _rot(x: float, y: float, b_len: float, count: int, speed: float, phase: float = 0.0) -> Dictionary:
	return {"type": "rot", "x": x, "y": y, "len": b_len, "count": count, "speed": speed, "phase": phase}

static func _star(idx: int, x: float, y: float) -> Dictionary:
	return {"idx": idx, "x": x, "y": y}

static func _powerup(x: float, y: float, kind: String) -> Dictionary:
	return {"x": x, "y": y, "kind": kind}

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

# ==============================================================================
# LEVEL 01: FIRST LIGHT — Wide, welcoming tutorial level teaching Hold & Release
# ==============================================================================
static func _level_01() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	# Gentle guiding coin wave right from start
	coins.append_array(_coin_arc(360, 820, 560, 360, 5, 65))

	# Wide bottom tower (forces gentle rise)
	obs.append(_block(960, 620, 84, BOT))
	coins.append_array(_coin_arc(940, 1220, 420, 420, 3, 70))
	stars.append(_star(0, 1002, 330))

	# Wide ceiling overhang (forces gentle release/fall)
	obs.append(_block(1520, TOP, 84, 380, Color("#8b5cf6")))
	coins.append_array(_coin_arc(1460, 1780, 540, 640, 4, -55))

	# Gentle gate pair (huge 340px opening)
	obs.append_array(_gate(2120, 82, 260, 600))
	coins.append_array(_coin_line(2060, 2280, 430, 3))

	# Rising then dipping pair
	obs.append(_block(2640, 560, 86, BOT))
	obs.append(_block(3060, TOP, 86, 400, Color("#8b5cf6")))
	coins.append_array(_coin_arc(2580, 2860, 390, 320, 4, 45))
	stars.append(_star(1, 2683, 300))
	coins.append_array(_coin_arc(2980, 3260, 540, 620, 4, -30))

	# Wide center-island flyover or underpass
	obs.append(_block(3560, 430, 160, 560, Color("#38bdf8")))
	coins.append_array(_coin_line(3540, 3740, 300, 3))
	coins.append_array(_coin_line(3540, 3740, 690, 3))
	stars.append(_star(2, 3640, 260))

	# Final celebratory wide gate
	obs.append_array(_gate(4180, 76, 300, 650))
	coins.append_array(_coin_arc(4120, 4640, 480, 496, 5, 50))

	return {
		"length": 4900.0,
		"portal_y": MID,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"signs": [
			{"x": 190.0, "y": 215.0, "text": "HOLD TO RISE", "dir": -1},
			{"x": 1320.0, "y": 715.0, "text": "RELEASE TO FALL", "dir": 1},
		],
	}

# ==============================================================================
# LEVEL 02: SKY DRIFT — Flowing sine-wave rhythm with alternating towers
# ==============================================================================
static func _level_02() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	coins.append_array(_coin_arc(340, 760, 496, 320, 5, 40))

	obs.append_array(_gate(840, 78, 220, 510))
	obs.append_array(_gate(1260, 78, 460, 750, Color("#8b5cf6")))
	coins.append_array(_coin_arc(880, 1260, 365, 605, 5, -30))
	stars.append(_star(0, 1300, 605))

	obs.append_array(_gate(1680, 78, 210, 500))
	obs.append_array(_gate(2100, 78, 480, 765, Color("#8b5cf6")))
	coins.append_array(_coin_arc(1720, 2100, 355, 620, 5, -20))

	# Dual floating monoliths — wave between them!
	obs.append(_block(2560, 370, 96, 560, Color("#38bdf8")))
	stars.append(_star(1, 2608, 235))
	coins.append_array(_coin_line(2500, 2740, 700, 3))

	obs.append(_block(2980, TOP, 86, 420, Color("#8b5cf6")))
	obs.append(_block(3360, 540, 86, BOT))
	coins.append_array(_coin_arc(2940, 3440, 590, 340, 6, 30))

	# Rhythmic triple wave
	obs.append_array(_gate(3820, 72, 340, 620))
	obs.append_array(_gate(4240, 72, 200, 470, Color("#8b5cf6")))
	obs.append_array(_gate(4640, 72, 390, 670))
	stars.append(_star(2, 4276, 315))
	coins.append_array(_coin_arc(3860, 4640, 480, 530, 7, 80))

	return {
		"length": 5300.0,
		"portal_y": 510.0,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [_powerup(1520, 480, "magnet")],
		"signs": [],
	}

# ==============================================================================
# LEVEL 03: CITY GATES — High/low altitude shifts and rewarding split routes
# ==============================================================================
static func _level_03() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	obs.append(_block(760, 480, 96, BOT))
	coins.append_array(_coin_arc(520, 840, 560, 290, 5, 65))

	# Tall skyline gate — upper slot
	obs.append_array(_gate(1160, 92, 185, 430, Color("#8b5cf6")))
	stars.append(_star(0, 1206, 295))

	# Drop dive gate — lower slot
	obs.append_array(_gate(1620, 92, 570, 815))
	coins.append_array(_coin_arc(1280, 1620, 310, 690, 5, -20))

	# Split lane twin pillar
	obs.append(_block(2080, 360, 140, 620, Color("#38bdf8")))
	coins.append_array(_coin_line(2040, 2260, 235, 3))
	coins.append_array(_coin_line(2040, 2260, 745, 3))

	# Stepped staircase down then up
	obs.append_array(_gate(2620, 76, 220, 470))
	obs.append_array(_gate(3020, 76, 360, 610, Color("#8b5cf6")))
	obs.append_array(_gate(3420, 76, 510, 760))
	stars.append(_star(1, 3458, 635))

	# Big rebound climb
	obs.append(_block(3880, 450, 90, BOT))
	obs.append(_block(4240, 310, 90, 500, Color("#38bdf8")))
	coins.append_array(_coin_arc(3700, 4240, 650, 210, 6, 40))

	# Final double arch
	obs.append_array(_gate(4680, 82, 230, 490))
	obs.append_array(_gate(5060, 82, 420, 680, Color("#8b5cf6")))
	stars.append(_star(2, 4721, 340))
	coins.append_array(_coin_arc(4700, 5360, 360, 510, 5, -20))

	return {
		"length": 5600.0,
		"portal_y": 530.0,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [_powerup(1860, 480, "shield")],
		"signs": [],
	}

# ==============================================================================
# LEVEL 04: SPARK RIDGE — Introduces Energy Spikes on rails & platforms
# ==============================================================================
static func _level_04() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	# Safe opening spike ridge on floor (easy to glide above)
	obs.append(_spike(780, BOT, 5, true))
	coins.append_array(_coin_arc(620, 940, 650, 650, 5, 130))

	# Ceiling spike cluster
	obs.append(_spike(1260, TOP, 5, false))
	coins.append_array(_coin_arc(1100, 1420, 360, 360, 5, -130))

	# Gate with floor spikes ahead of it
	obs.append(_spike(1680, BOT, 4, true))
	obs.append_array(_gate(1960, 80, 230, 490))
	stars.append(_star(0, 1680, 640))

	# Island with spikes on top — fly low safely or high daringly!
	obs.append(_block(2420, 520, 168, 600, Color("#38bdf8")))
	obs.append(_spike(2504, 520, 4, true, 32.0, 44.0))
	coins.append_array(_coin_line(2400, 2600, 730, 4))
	stars.append(_star(1, 2504, 310))

	# Alternating spiked columns
	obs.append(_block(3020, 610, 108, BOT))
	obs.append(_spike(3074, 610, 3, true, 32.0, 44.0))
	obs.append(_block(3480, TOP, 108, 370, Color("#8b5cf6")))
	obs.append(_spike(3534, 370, 3, false, 32.0, 44.0))
	coins.append_array(_coin_arc(2980, 3580, 410, 560, 6, 40))

	# Spike gauntlet floor + ceiling with big middle channel
	obs.append(_spike(4060, BOT, 6, true))
	obs.append(_spike(4060, TOP, 6, false))
	coins.append_array(_coin_line(3920, 4220, MID, 5))

	# Split block with spiked lower roof
	obs.append(_block(4620, 320, 140, 420, Color("#38bdf8")))
	obs.append(_spike(4690, 420, 3, false, 32.0, 42.0))
	stars.append(_star(2, 4690, 215))

	# Closing spike gate
	obs.append_array(_gate(5220, 80, 330, 610))
	obs.append(_spike(5460, BOT, 4, true))
	coins.append_array(_coin_arc(5180, 5700, 470, 460, 5, 50))

	return {
		"length": 6000.0,
		"portal_y": 460.0,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [_powerup(2240, 470, "shield")],
		"signs": [],
	}

# ==============================================================================
# LEVEL 05: TIGHT CORRIDOR — Narrow horizontal tunnels and precise altitude control
# ==============================================================================
static func _level_05() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	# Entry wide funnel
	obs.append(_block(660, TOP, 120, 310))
	obs.append(_block(660, 670, 120, BOT))

	# Tunnel 1: middle sleek corridor (210px height)
	obs.append(_block(1060, TOP, 460, 390, Color("#38bdf8")))
	obs.append(_block(1060, 600, 460, BOT, Color("#38bdf8")))
	coins.append_array(_coin_line(1120, 1460, 495, 5))

	# Step UP to high corridor (196px height)
	obs.append(_block(1840, TOP, 440, 230, Color("#8b5cf6")))
	obs.append(_block(1840, 426, 440, BOT, Color("#8b5cf6")))
	stars.append(_star(0, 2060, 328))
	coins.append_array(_coin_line(1890, 2230, 328, 4))

	# Brief open drop zone with floor spikes
	obs.append(_spike(2620, BOT, 5, true))
	coins.append_array(_coin_arc(2360, 2760, 350, 660, 5, -20))

	# Tunnel 2: low corridor with spike teeth on ceiling entrance
	obs.append(_block(2940, TOP, 480, 535, Color("#00e5ff")))
	obs.append(_block(2940, 725, 480, BOT, Color("#00e5ff")))
	coins.append_array(_coin_line(3000, 3360, 630, 5))

	# Forked double tunnel! Upper = star route, Lower = coin route
	obs.append(_block(3820, 425, 380, 565, Color("#8b5cf6")))
	obs.append(_spike(4010, 425, 3, true, 30.0, 38.0))
	stars.append(_star(1, 4010, 260))
	coins.append_array(_coin_line(3860, 4160, 710, 5))

	# Dual precision narrow gates (176px openings)
	obs.append_array(_gate(4560, 82, 260, 440))
	obs.append_array(_gate(4960, 82, 480, 660, Color("#8b5cf6")))
	obs.append_array(_gate(5360, 82, 290, 470))
	stars.append(_star(2, 5001, 570))
	coins.append_array(_coin_arc(4600, 5400, 350, 380, 7, -205))

	return {
		"length": 6200.0,
		"portal_y": 380.0,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [_powerup(2480, 490, "magnet")],
		"signs": [],
	}

# ==============================================================================
# LEVEL 06: GOLDEN TEMPLE — Introduces fair, synchronized telegraphing Laser Gates
# ==============================================================================
static func _level_06() -> Dictionary:
	var spd := 236.0
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	# Intro partial laser gate (safe lower lane + ON/OFF cycle so new players learn immediately!)
	obs.append(_sync_laser(820, TOP + 20, 560, spd, 2.05, 0.60, 0.95))
	coins.append_array(_coin_line(600, 960, 680, 4))

	# Partial top laser + lower safe channel (star rewards daring timing!)
	obs.append(_block(1280, TOP, 74, 240, Color("#8b5cf6")))
	obs.append(_sync_laser(1317, 240, 540, spd, 2.0, 0.60, 1.0))
	stars.append(_star(0, 1317, 390))
	coins.append_array(_coin_line(1200, 1460, 700, 3))

	# Two staggered alternating Pulse Gates (high -> low rhythm + guaranteed bypass lanes!)
	obs.append(_sync_laser(1880, TOP + 16, 580, spd, 2.05, 0.60, 0.95))
	obs.append(_sync_laser(2340, 410, BOT - 16, spd, 2.05, 0.60, 0.95))
	coins.append_array(_coin_arc(1780, 2440, 690, 280, 6, -40))

	# Laser framed inside a wide Golden Arch (synchronized OFF + 200px upper safe lane!)
	obs.append(_block(2820, TOP, 130, 230))
	obs.append(_block(2820, 740, 130, BOT))
	obs.append(_sync_laser(2885, 430, 740, spd, 2.1, 0.60, 0.95))
	coins.append_array(_coin_line(2700, 3060, 330, 4))

	# Twin lane: upper open with spikes, lower guarded by pulsing laser
	obs.append(_block(3440, 430, 220, 510, Color("#38bdf8")))
	obs.append(_spike(3550, 430, 3, true, 32.0, 40.0))
	obs.append(_sync_laser(3550, 510, BOT - 16, spd, 1.95, 0.60, 0.95))
	stars.append(_star(1, 3550, 250))

	# Triple rhythm laser bridge (alternating HIGH -> LOW -> HIGH wave with safe bypass!)
	obs.append(_sync_laser(4180, TOP + 16, 590, spd, 2.05, 0.60, 0.95))
	obs.append(_sync_laser(4640, 390, BOT - 16, spd, 2.05, 0.60, 0.95))
	obs.append(_sync_laser(5100, TOP + 16, 590, spd, 2.05, 0.60, 0.95))
	coins.append_array(_coin_arc(4120, 5160, 680, 680, 8, 420))

	# Final laser arch + star (center pulse with 184px+ top & bottom lanes)
	obs.append_array(_gate(5660, 84, 300, 620))
	obs.append(_sync_laser(5920, 300, 690, spd, 2.05, 0.60, 0.95))
	stars.append(_star(2, 5702, 460))
	coins.append_array(_coin_line(5780, 6180, 220, 4))

	return {
		"length": 6500.0,
		"portal_y": 460.0,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [
			_powerup(1600, 500, "shield"),
			_powerup(3880, 480, "time_warp"),
		],
		"signs": [],
	}

# ==============================================================================
# LEVEL 07: SHIFTING DECK — Introduces predictable Moving Walls
# ==============================================================================
static func _level_07() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	# Intro single moving wall with clear track line
	obs.append(_mwall(880, 230, 620, 50, 170, 1.35, 0.0))
	coins.append_array(_coin_line(660, 1080, MID, 4))

	# Opposite-phase twin moving walls
	obs.append(_mwall(1440, 210, 630, 48, 165, 1.55, 0.0))
	obs.append(_mwall(1880, 210, 630, 48, 165, 1.55, PI))
	stars.append(_star(0, 1660, 280))
	coins.append_array(_coin_arc(1400, 1940, 600, 380, 5, -50))

	# Spiked floor + high sliding wall
	obs.append(_spike(2440, BOT, 5, true))
	obs.append(_mwall(2440, 220, 470, 56, 150, 1.7, 1.0))
	coins.append_array(_coin_line(2280, 2620, 680, 4))

	# Gate into moving wall + laser combo (upper safe bypass lane!)
	obs.append_array(_gate(2980, 80, 300, 590, Color("#8b5cf6")))
	obs.append(_mwall(3420, 220, 660, 50, 180, 1.5, 0.5))
	obs.append(_sync_laser(3860, 380, BOT - 16, 240.0, 2.0, 0.60, 0.95))
	stars.append(_star(1, 3860, 240))

	# Horizontal sliding piston barrier followed by fair two-beat floating block
	obs.append(_mwall(4320, 210, 740, 46, 130, 1.75, 0.2))
	obs.append(_block(4640, 360, 48, 580, Color("#38bdf8")))
	coins.append_array(_coin_arc(4160, 4880, 660, 300, 6, 65))

	# Trio cascade walls
	obs.append(_mwall(5060, 215, 650, 46, 165, 1.65, 0.0))
	obs.append(_mwall(5460, 215, 650, 46, 165, 1.65, 1.3))
	obs.append(_mwall(5860, 215, 650, 46, 165, 1.65, 2.6))
	stars.append(_star(2, 5460, 710))
	coins.append_array(_coin_arc(5000, 5920, 480, 480, 7, 130))

	return {
		"length": 6800.0,
		"portal_y": MID,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [
			_powerup(1200, 490, "time_warp"),
			_powerup(4850, 480, "magnet"),
		],
		"signs": [],
	}

# ==============================================================================
# LEVEL 08: ARC REACTOR — Introduces Rotating Electric Traps
# ==============================================================================
static func _level_08() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	# Intro 2-blade reactor in center (generous room top & bottom)
	obs.append(_rot(900, MID, 96, 2, 1.8, 0.0))
	coins.append_array(_coin_arc(720, 1080, 310, 310, 5, 65))

	# Offset upper and lower reactors
	obs.append(_rot(1480, 310, 92, 2, -2.0, 0.5))
	obs.append(_rot(1940, 670, 92, 2, 2.0, 1.2))
	stars.append(_star(0, 1480, 700))
	coins.append_array(_coin_arc(1400, 2020, 600, 350, 6, 40))

	# Corridor gate feeding into a 4-blade hub
	obs.append_array(_gate(2440, 76, 330, 630))
	obs.append(_rot(2920, MID, 84, 4, 1.35, 0.0))
	coins.append_array(_coin_line(2740, 3120, 240, 4))
	coins.append_array(_coin_line(2740, 3120, 740, 4))

	# Moving wall guarding twin reactors
	obs.append(_mwall(3520, 210, 640, 46, 155, 1.65, 0.4))
	obs.append(_rot(4000, 280, 88, 2, 2.1, 0.3))
	obs.append(_rot(4000, 710, 88, 2, -2.1, 1.4))
	stars.append(_star(1, 4000, MID))

	# Spiked ceiling + laser + reactor finale sequence (184px+ top & bottom bypasses)
	obs.append(_spike(4620, TOP, 5, false))
	obs.append(_rot(4620, 630, 88, 2, 2.2, 0.8))
	obs.append(_sync_laser(5140, 300, 690, 244.0, 2.0, 0.60, 0.95))

	# Twin counter-rotating gates
	obs.append(_rot(5680, 330, 96, 2, 1.9, 0.0))
	obs.append(_rot(6180, 630, 96, 2, -1.9, 0.7))
	stars.append(_star(2, 6180, 260))
	coins.append_array(_coin_arc(5560, 6440, 650, 340, 7, 50))

	return {
		"length": 7100.0,
		"portal_y": 420.0,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [
			_powerup(2220, 480, "shield"),
			_powerup(3240, 480, "time_warp"),
		],
		"signs": [],
	}

# ==============================================================================
# LEVEL 09: HYPERLINE — High-speed precision combo of every mechanic
# ==============================================================================
static func _level_09() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	# Fast opening wave + spikes
	obs.append_array(_gate(780, 74, 240, 440))
	obs.append(_spike(1020, BOT, 4, true))
	obs.append_array(_gate(1260, 74, 520, 720, Color("#8b5cf6")))
	coins.append_array(_coin_arc(740, 1300, 340, 620, 6, 30))

	# Pulsing laser corridor
	obs.append(_block(1680, TOP, 520, 290, Color("#38bdf8")))
	obs.append(_block(1680, 690, 520, BOT, Color("#38bdf8")))
	obs.append(_sync_laser(1820, 290, 690, 250.0, 1.95, 0.58, 0.95))
	obs.append(_sync_laser(2080, 290, 690, 250.0, 1.95, 0.58, 0.95))
	stars.append(_star(0, 1950, 490))

	# Spinning gauntlet
	obs.append(_rot(2680, 340, 92, 2, 2.3, 0.0))
	obs.append(_rot(3120, 620, 92, 4, -1.45, 0.4))
	coins.append_array(_coin_arc(2580, 3260, 680, 260, 6, 40))

	# Moving walls with narrow staggered arches (strictly inside rail bounds)
	obs.append(_mwall(3640, 216, 640, 44, 175, 1.8, 0.0))
	obs.append_array(_gate(4040, 74, 250, 430, Color("#8b5cf6")))
	obs.append(_mwall(4440, 216, 640, 44, 175, 1.8, PI))
	stars.append(_star(1, 4080, 340))

	# Spiked island fork
	obs.append(_block(4920, 420, 180, 550))
	obs.append(_spike(5010, 420, 4, true, 32.0, 42.0))
	obs.append(_spike(5010, 550, 4, false, 32.0, 42.0))
	coins.append_array(_coin_line(4880, 5140, 230, 4))
	coins.append_array(_coin_line(4880, 5140, 760, 4))

	# Final adrenaline trio: synchronized Glitch Gate -> moving wall -> reactor
	# Laser is centered inside OFF on arrival AND leaves 180px upper/lower escape lanes
	# so lag or frame-rate drift can never cause an unavoidable death around 72-74%!
	obs.append(_sync_laser(5620, 296, 696, 250.0, 2.1, 0.55, 0.90))
	obs.append(_mwall(6060, 216, 640, 48, 160, 1.8, 0.7))
	obs.append(_rot(6560, MID, 96, 4, 1.55, 0.0))
	stars.append(_star(2, 6560, 225))
	# Guide coins cleanly over the moving wall & reactor through Star #2 into the portal
	coins.append_array(_coin_arc(5560, 6900, 420, 496, 8, 220))

	return {
		"length": 7500.0,
		"portal_y": MID,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [
			_powerup(2420, 480, "time_warp"),
			_powerup(4700, 490, "magnet"),
		],
		"signs": [],
	}

# ==============================================================================
# LEVEL 10: NEON CORE — Grand World 01 Finale (4 cinematic escalating acts!)
# ==============================================================================
static func _level_10() -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var stars: Array = []

	# --- ACT 1: Neon Ascent ---
	obs.append_array(_gate(780, 82, 470, 680))
	obs.append(_spike(780 + 41, 680, 2, true, 30.0, 38.0))
	obs.append_array(_gate(1200, 82, 230, 430, Color("#8b5cf6")))
	obs.append(_spike(1620, BOT, 5, true))
	obs.append(_rot(1620, 370, 92, 2, 2.2, 0.0))
	coins.append_array(_coin_arc(720, 1300, 580, 320, 6, 40))

	# --- ACT 2: Laser Cathedral (alternating high/low beams with 190px+ lanes!) ---
	obs.append(_block(2120, TOP, 860, 210, Color("#8b5cf6")))
	obs.append(_block(2120, 770, 860, BOT, Color("#8b5cf6")))
	obs.append(_sync_laser(2280, 210, 570, 256.0, 2.05, 0.58, 0.92))
	obs.append(_sync_laser(2560, 400, 770, 256.0, 2.05, 0.58, 0.92))
	obs.append(_sync_laser(2840, 210, 570, 256.0, 2.05, 0.58, 0.92))
	stars.append(_star(0, 2560, 300))
	coins.append_array(_coin_line(2180, 2900, 665, 5))
	coins.append_array(_coin_line(2420, 2700, 300, 3))

	# --- ACT 3: Shifting Core ---
	obs.append(_mwall(3360, 216, 640, 48, 175, 1.8, 0.0))
	obs.append(_mwall(3760, 216, 640, 48, 175, 1.8, PI * 0.7))
	obs.append(_rot(4260, 290, 88, 2, 2.25, 0.2))
	obs.append(_rot(4260, 690, 88, 2, -2.25, 1.1))
	stars.append(_star(1, 4260, MID))
	coins.append_array(_coin_arc(3340, 4040, 496, 496, 5, 70))

	# Narrow precision sky-arch with spikes
	obs.append(_block(4780, TOP, 420, 355, Color("#38bdf8")))
	obs.append(_block(4780, 565, 420, BOT, Color("#38bdf8")))
	coins.append_array(_coin_line(4840, 5140, 460, 5))

	# --- ACT 4: Reactor Finale ---
	obs.append(_rot(5660, MID, 100, 4, 1.48, 0.0))
	obs.append(_sync_laser(6160, 300, 690, 256.0, 2.05, 0.58, 0.92))
	obs.append(_mwall(6620, 216, 640, 48, 160, 1.85, 0.4))
	obs.append(_rot(7120, 320, 88, 2, -2.25, 0.0))
	obs.append(_rot(7120, 660, 88, 2, 2.25, 0.8))
	stars.append(_star(2, 7120, MID))

	# Golden Victory Runway leading to Finale Exit Portal!
	obs.append(_spike(7560, BOT, 5, true))
	obs.append(_spike(7560, TOP, 5, false))
	coins.append_array(_coin_arc(7340, 7960, MID, MID, 9, 95))

	return {
		"length": 8200.0,
		"portal_y": MID,
		"is_finale": true,
		"obstacles": obs,
		"stars": stars,
		"coins": coins,
		"powerups": [
			_powerup(1920, 490, "shield"),
			_powerup(5360, 490, "time_warp"),
			_powerup(7340, 496, "magnet"),
		],
		"signs": [],
	}
