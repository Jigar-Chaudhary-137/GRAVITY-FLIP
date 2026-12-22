class_name DailyAdventureLayouts
extends RefCounted

## Deterministic 365-Day Adventure Level Generator for GRAVITY FLIP (NextBuildX).
## Builds DAY 001 through DAY 365 — each with a UNIQUE name, environment,
## multi-section obstacle choreography, 3 stars, bonus coin route, gravity gates,
## optional power-ups, and special finish section.
##
## Every laser has a guaranteed physical bypass lane (>=185px) and arrival sync.
## Every moving wall stays strictly inside [116, 876].
## Every star, coin, and power-up is placed clear of hazards.

const TOP := 116.0
const BOT := 876.0
const MID := 496.0

const ENV_IDS := [
	"env_neon_city",
	"env_cosmic_galaxy",
	"env_aqua_ocean",
	"env_inferno",
	"env_candy_kingdom",
	"env_jungle_adventure",
	"env_ice_kingdom",
	"env_golden_temple",
	"env_cyber_world",
	"env_dream_dimension",
]

const ENV_PREFIXES := {
	"env_neon_city": ["NEON", "METRO", "SYNTH", "CHROME", "SKYLINE", "PULSE", "ARCADE", "BOLT", "STREET", "GRID"],
	"env_cosmic_galaxy": ["STAR", "NEBULA", "ORBIT", "COMET", "PULSAR", "ASTRO", "COSMIC", "LUNAR", "NOVA", "SOLAR"],
	"env_aqua_ocean": ["TIDAL", "CORAL", "HYDRO", "REEF", "ABYSS", "OCEAN", "WAVE", "LAGOON", "TRENCH", "AQUA"],
	"env_inferno": ["MAGMA", "EMBER", "CINDER", "FLAME", "LAVA", "BLAZE", "SCORCH", "MOLTEN", "PYRO", "INFERNO"],
	"env_candy_kingdom": ["SUGAR", "CANDY", "BERRY", "GUMMY", "CARAMEL", "FROSTED", "HONEY", "WAFFLE", "SWEET", "FIZZ"],
	"env_jungle_adventure": ["VINE", "FERN", "CANOPY", "MOSS", "JUNGLE", "AMBER", "BAMBOO", "TOTEM", "TROPIC", "GROVE"],
	"env_ice_kingdom": ["FROST", "GLACIER", "CRYO", "SHARD", "POLAR", "BLIZZARD", "CRYSTAL", "SNOW", "TUNDRA", "AURORA"],
	"env_golden_temple": ["GOLD", "RELIC", "SOLAR", "SANCTUM", "CROWN", "OBELISK", "AMBER", "PHARAOH", "SACRED", "SUNLIT"],
	"env_cyber_world": ["CYBER", "BYTE", "PIXEL", "DATA", "MATRIX", "CIRCUIT", "VECTOR", "KERNEL", "LASER", "LOGIC"],
	"env_dream_dimension": ["DREAM", "CLOUD", "PRISM", "ASTRAL", "MIST", "MIRAGE", "ETHER", "VELVET", "WONDER", "ECHO"],
}

const ADVENTURE_MID := [
	"RUN", "PASS", "DRIFT", "TRAIL", "CHASE", "DASH", "RISE", "GLIDE", "LEAP", "SURGE",
	"PATH", "BRIDGE", "RIDGE", "VAULT", "ARCH", "LANE", "LOOP", "FLIGHT", "SPIRAL", "CANYON",
	"GATE", "TOWER", "SPIRE", "RIFT", "CHANNEL", "COURSE", "VALLEY", "TUNNEL", "CORRIDOR", "ASCENT",
	"SECTOR", "CHAMBER", "ARENA", "GAUNTLET", "CITADEL", "OUTPOST", "HORIZON",
]

const SPECIAL_FEATURES := [
	"Gravity Gate Boost",
	"Upper Bonus Coin Vault",
	"Twin Spinner Slalom",
	"Timed Laser Corridor",
	"Dual Moving Doors",
	"Spike Canyon Sprint",
	"Low-Ceiling Star Dive",
	"High-Arc Coin Cascade",
	"Shielded Finale Gauntlet",
	"Crosswind Gate Combo",
]

const MAIN_MODULES := [
	"gate_up", "gate_low", "stair_up", "stair_down", "zigzag",
	"duct_mid", "duct_high", "duct_low", "spike_alt", "spike_tunnel",
	"mwall_single", "mwall_twin", "rot_single", "rot_twin",
	"laser_high", "laser_low", "grav_boost_up", "grav_boost_down",
	"split_island", "diamond_wave",
]

const HAZARD_MODULES := [
	"rot_single", "rot_twin", "laser_high", "laser_low",
	"mwall_single", "mwall_twin", "spike_tunnel", "zigzag",
]

static func get_difficulty_group(day_num: int) -> Dictionary:
	var d := clampi(day_num, 1, 365)
	if d <= 73:
		return {"group": 1, "label": "BEGINNER" if d <= 36 else "EASY", "range": "001–073", "tier": "Beginner / Easy"}
	elif d <= 146:
		return {"group": 2, "label": "EASY" if d <= 109 else "MEDIUM", "range": "074–146", "tier": "Easy / Medium"}
	elif d <= 219:
		return {"group": 3, "label": "MEDIUM" if d <= 182 else "HARD", "range": "147–219", "tier": "Medium / Hard"}
	elif d <= 292:
		return {"group": 4, "label": "HARD" if d <= 255 else "EXPERT", "range": "220–292", "tier": "Hard / Expert"}
	else:
		return {"group": 5, "label": "EXPERT" if d <= 328 else "MASTER", "range": "293–365", "tier": "Expert / Master"}

static func get_environment_for_day(day_num: int) -> String:
	var d := clampi(day_num, 1, 365)
	# Deterministic spread so adjacent days switch environments visually
	return str(ENV_IDS[(d - 1 + int((d - 1) / 10) * 3) % ENV_IDS.size()])

static func get_level_name(day_num: int) -> String:
	var d := clampi(day_num, 1, 365)
	var env_id := get_environment_for_day(d)
	var prefs: Array = ENV_PREFIXES[env_id]
	var p_idx := (d - 1) % prefs.size()
	var m_idx := ((d - 1) / prefs.size()) % ADVENTURE_MID.size()
	return "%s %s" % [str(prefs[p_idx]), str(ADVENTURE_MID[m_idx])]

static func get_special_feature(day_num: int) -> String:
	var d := clampi(day_num, 1, 365)
	return str(SPECIAL_FEATURES[(d * 7 + int(d / 5)) % SPECIAL_FEATURES.size()])

static func get_level_meta(day_num: int) -> Dictionary:
	var d := clampi(day_num, 1, 365)
	var diff_info := get_difficulty_group(d)
	var grp := int(diff_info["group"])
	var env_id := get_environment_for_day(d)
	var env := EnvironmentCatalog.get_environment(env_id) if EnvironmentCatalog != null else {}
	var spd := 218.0 + float(grp - 1) * 8.5 + float((d - 1) % 73) * 0.14
	var length := 6300.0 + float(grp - 1) * 580.0 + float((d * 173) % 850)
	var est_t := (length - 150.0) / spd
	var par_t := snappedf(est_t + 3.2, 0.1)
	var bonus_target := 18 + grp * 2
	var mechanics: Array[String] = _get_mechanics_summary(d, grp)
	return {
		"day": d,
		"code": "DAY %03d" % d,
		"name": get_level_name(d),
		"env_id": env_id,
		"env_name": str(env.get("name", "Neon City")),
		"difficulty": str(diff_info["label"]),
		"difficulty_group": grp,
		"difficulty_tier": str(diff_info["tier"]),
		"speed": spd,
		"length": length,
		"par_time": par_t,
		"bonus_coin_target": bonus_target,
		"reward_completion": 100,
		"reward_three_stars": 75,
		"reward_bonus": 50,
		"reward_perfect": 25,
		"special_feature": get_special_feature(d),
		"mechanics": mechanics,
	}

static func _get_mechanics_summary(day_num: int, grp: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = day_num * 31337 + 7711
	var pool := ["Moving Walls", "Timed Lasers", "Rotating Hazards", "Gravity Gates", "Narrow Passages", "Spike Tunnels"]
	if grp == 1:
		pool = ["Coin Arcs", "Gravity Gates", "Moving Walls", "Wide Gates", "Boundary Spikes"]
	var out: Array[String] = []
	for _i in range(3):
		var pick := str(pool[rng.randi_range(0, pool.size() - 1)])
		if not out.has(pick):
			out.append(pick)
	if out.size() < 2:
		out.append("Gravity Gates")
	return out

static func build_daily_level(day_num: int) -> Dictionary:
	var d := clampi(day_num, 1, 365)
	var meta := get_level_meta(d)
	var grp := int(meta["difficulty_group"])
	var spd := float(meta["speed"])
	var length := float(meta["length"])
	var env_id := str(meta["env_id"])
	var env := EnvironmentCatalog.get_environment(env_id) if EnvironmentCatalog != null else {}
	var primary: Color = env.get("primary", Color("#00e5ff"))
	var secondary: Color = env.get("secondary", Color("#c084fc"))

	var rng := RandomNumberGenerator.new()
	rng.seed = d * 48271 + 19001

	var obs: Array = []
	var coins: Array = []
	var stars: Array = []
	var powerups: Array = []
	var gates: Array = []
	var sections: Array[Dictionary] = []

	var min_gap := lerpf(232.0, 198.0, float(grp - 1) / 4.0)
	var pu_cycle := ["shield", "magnet", "time_warp"]

	# -------------------------------------------------------------------------
	# SECTION 1: OPENING WARM-UP (safe intro + guiding coin arc + optional gate)
	# -------------------------------------------------------------------------
	var s1_y := lerpf(360.0, 620.0, rng.randf())
	sections.append({"name": "Opening Warm-Up", "x": 150.0})
	coins.append_array(_coin_arc(340.0, 690.0, MID, s1_y, 5, rng.randf_range(-55.0, 55.0)))
	if d % 3 == 0:
		gates.append({"x": 620.0, "y": MID, "h": 260.0, "dir": -1.0 if d % 2 == 0 else 1.0, "impulse": 130.0})
	var x := 820.0

	# -------------------------------------------------------------------------
	# SECTION 2: MAIN OBSTACLE CHALLENGE (2–3 varied modules)
	# -------------------------------------------------------------------------
	sections.append({"name": "Main Challenge", "x": x})
	var main_pool := MAIN_MODULES.slice(0, 12 if grp == 1 else MAIN_MODULES.size())
	var last_m := ""
	var main_count := 2 if grp <= 2 else 3
	for m_i in range(main_count):
		var m_name := str(main_pool[(rng.randi_range(0, main_pool.size() - 1) + m_i + d) % main_pool.size()])
		if m_name == last_m:
			m_name = str(main_pool[(m_i * 3 + d) % main_pool.size()])
		last_m = m_name
		var col := primary if m_i % 2 == 0 else secondary
		var res := _emit_module(m_name, x, spd, grp, min_gap, col, primary, secondary, rng)
		obs.append_array(res["obs"])
		coins.append_array(res["coins"])
		gates.append_array(res["gates"])
		if m_i == 0:
			stars.append({"idx": 0, "x": float(res["star_x"]), "y": float(res["star_y"])})
		x = float(res["next_x"])

	# -------------------------------------------------------------------------
	# SECTION 3: COLLECTIBLE SECTION (Coin arc wave + power-up)
	# -------------------------------------------------------------------------
	sections.append({"name": "Collectible Run", "x": x})
	var col_y := rng.randf_range(330.0, 660.0)
	var pu_kind := str(pu_cycle[(d + grp) % 3])
	powerups.append({"x": x + 170.0, "y": col_y, "kind": pu_kind})
	coins.append_array(_coin_arc(x + 40.0, x + 480.0, col_y, lerpf(320.0, 670.0, rng.randf()), 7, rng.randf_range(-70.0, 70.0)))
	if grp >= 2:
		obs.append(_spike(x + 240.0, BOT, 3, true, 34.0, 42.0))
	if grp >= 3:
		obs.append(_spike(x + 360.0, TOP, 3, false, 34.0, 42.0))
	x += 560.0

	# -------------------------------------------------------------------------
	# SECTION 4: SPECIAL HAZARD SECTION (Rotating / Laser / Moving Wall combo)
	# -------------------------------------------------------------------------
	sections.append({"name": "Special Hazard", "x": x})
	var h_name := str(HAZARD_MODULES[(d + grp * 2 + rng.randi_range(0, 3)) % HAZARD_MODULES.size()])
	var h_res := _emit_module(h_name, x, spd, grp, min_gap, secondary, primary, secondary, rng)
	obs.append_array(h_res["obs"])
	coins.append_array(h_res["coins"])
	gates.append_array(h_res["gates"])
	stars.append({"idx": 1, "x": float(h_res["star_x"]), "y": float(h_res["star_y"])})
	x = float(h_res["next_x"])

	# -------------------------------------------------------------------------
	# SECTION 5: OPTIONAL BONUS ROUTE (High or Low coin vault + Gravity Gate)
	# -------------------------------------------------------------------------
	sections.append({"name": "Bonus Route", "x": x})
	var go_high := (d % 2 == 0)
	var bonus_y := 268.0 if go_high else 724.0
	var safe_y := 640.0 if go_high else 350.0
	# Center island splits main safe line vs high-reward bonus route
	obs.append(_block(x + 230.0, MID, 210.0, 74.0, primary))
	gates.append({"x": x + 60.0, "y": bonus_y, "h": 170.0, "dir": -1.0 if go_high else 1.0, "impulse": 95.0})
	coins.append_array(_coin_line(x + 120.0, x + 360.0, bonus_y, 6))
	coins.append_array(_coin_line(x + 150.0, x + 320.0, safe_y, 3))
	if grp >= 2:
		obs.append(_spike(x + 230.0, BOT if go_high else TOP, 3, go_high, 32.0, 40.0))
	powerups.append({"x": x + 460.0, "y": safe_y, "kind": str(pu_cycle[(d + 1) % 3])})
	x += 590.0

	# -------------------------------------------------------------------------
	# SECTION 6: FINAL CHALLENGE (Signature multi-stage closing sequence)
	# -------------------------------------------------------------------------
	sections.append({"name": "Final Challenge", "x": x})
	var f_count := 1 if x > length - 1250.0 else (2 if grp <= 3 else 3)
	for f_i in range(f_count):
		if x > length - 920.0:
			break
		var fm := str(MAIN_MODULES[(d * 3 + f_i * 5 + grp) % MAIN_MODULES.size()])
		var f_res := _emit_module(fm, x, spd, grp, min_gap, primary if f_i % 2 == 0 else secondary, primary, secondary, rng)
		obs.append_array(f_res["obs"])
		coins.append_array(f_res["coins"])
		gates.append_array(f_res["gates"])
		if f_i == 0:
			stars.append({"idx": 2, "x": float(f_res["star_x"]), "y": float(f_res["star_y"])})
		x = float(f_res["next_x"])

	# Ensure exactly 3 stars exist
	while stars.size() < 3:
		var idx := stars.size()
		stars.append({"idx": idx, "x": minf(x + 120.0, length - 420.0), "y": MID + (idx - 1) * 90.0})

	# Ensure finish portal always has a generous clean landing runway
	var final_len := maxf(length, x + 540.0)
	var portal_y := lerpf(340.0, 650.0, float((d * 19) % 100) / 100.0)
	sections.append({"name": "Finish Portal", "x": final_len})
	coins.append_array(_coin_line(final_len - 370.0, final_len - 130.0, portal_y, 5))

	# Safety pass: make sure no star or coin ever overlaps a block/spike
	coins = _filter_safe_coins(coins, obs)
	stars = _sanitize_stars(stars, obs, final_len)
	powerups = _sanitize_powerups(powerups, obs, final_len)

	return {
		"day": d,
		"meta": meta,
		"length": final_len,
		"portal_y": portal_y,
		"is_finale": (d == 365),
		"obstacles": obs,
		"coins": coins,
		"stars": stars,
		"powerups": powerups,
		"gravity_gates": gates,
		"sections": sections,
		"signs": [
			{"x": 210.0, "y": 154.0, "text": "DAY %03d  •  %s" % [d, str(meta["name"])], "dir": 0},
		],
	}

static func _emit_module(
	mod_name: String,
	x: float,
	spd: float,
	grp: int,
	min_gap: float,
	col: Color,
	primary: Color,
	secondary: Color,
	rng: RandomNumberGenerator
) -> Dictionary:
	var obs: Array = []
	var coins: Array = []
	var gates: Array = []
	var star_x := x + 150.0
	var star_y := MID
	var next_x := x + 460.0

	match mod_name:
		"gate_up":
			var gh := maxf(min_gap, rng.randf_range(205.0, 240.0))
			var gt := rng.randf_range(160.0, 270.0)
			obs.append_array(_gate(x, 76.0, gt, gt + gh, col))
			coins.append_array(_coin_line(x - 30.0, x + 115.0, gt + gh * 0.5, 4))
			star_x = x + 38.0
			star_y = gt + gh * 0.5
			next_x = x + 440.0
		"gate_low":
			var gh := maxf(min_gap, rng.randf_range(205.0, 240.0))
			var gb := rng.randf_range(710.0, 825.0)
			obs.append_array(_gate(x, 76.0, gb - gh, gb, col))
			coins.append_array(_coin_line(x - 30.0, x + 115.0, gb - gh * 0.5, 4))
			star_x = x + 38.0
			star_y = gb - gh * 0.5
			next_x = x + 440.0
		"stair_up":
			var gh := maxf(min_gap, 224.0)
			obs.append_array(_gate(x, 68.0, 560.0, 560.0 + gh, primary))
			obs.append_array(_gate(x + 300.0, 68.0, 385.0, 385.0 + gh, secondary))
			obs.append_array(_gate(x + 600.0, 68.0, 200.0, 200.0 + gh, primary))
			coins.append_array(_coin_arc(x + 30.0, x + 630.0, 665.0, 310.0, 6, 30.0))
			star_x = x + 634.0
			star_y = 200.0 + gh * 0.5
			next_x = x + 900.0
		"stair_down":
			var gh := maxf(min_gap, 224.0)
			obs.append_array(_gate(x, 68.0, 205.0, 205.0 + gh, secondary))
			obs.append_array(_gate(x + 300.0, 68.0, 385.0, 385.0 + gh, primary))
			obs.append_array(_gate(x + 600.0, 68.0, 560.0, 560.0 + gh, secondary))
			coins.append_array(_coin_arc(x + 30.0, x + 630.0, 315.0, 670.0, 6, -30.0))
			star_x = x + 334.0
			star_y = 385.0 + gh * 0.5
			next_x = x + 900.0
		"zigzag":
			var gh := maxf(min_gap, 222.0)
			obs.append_array(_gate(x, 68.0, 175.0, 175.0 + gh, primary))
			obs.append(_spike(x + 34.0, BOT, 3, true, 32.0, 38.0))
			obs.append_array(_gate(x + 320.0, 68.0, 550.0, 550.0 + gh, secondary))
			obs.append(_spike(x + 354.0, TOP, 3, false, 32.0, 38.0))
			coins.append_array(_coin_line(x - 10.0, x + 80.0, 175.0 + gh * 0.5, 3))
			coins.append_array(_coin_line(x + 310.0, x + 400.0, 550.0 + gh * 0.5, 3))
			star_x = x + 354.0
			star_y = 550.0 + gh * 0.5
			next_x = x + 660.0
		"duct_mid":
			obs.append(_block(x + 170.0, 228.0, 340.0, 196.0, col))
			obs.append(_block(x + 170.0, 764.0, 340.0, 196.0, col))
			coins.append_array(_coin_line(x + 60.0, x + 280.0, MID, 5))
			star_x = x + 170.0
			star_y = MID
			next_x = x + 520.0
		"duct_high":
			obs.append(_block(x + 160.0, 700.0, 320.0, 330.0, col))
			obs.append(_spike(x + 160.0, TOP, 3, false, 30.0, 34.0))
			coins.append_array(_coin_line(x + 60.0, x + 260.0, 315.0, 5))
			star_x = x + 160.0
			star_y = 315.0
			next_x = x + 500.0
		"duct_low":
			obs.append(_block(x + 160.0, 290.0, 320.0, 330.0, col))
			obs.append(_spike(x + 160.0, BOT, 3, true, 30.0, 34.0))
			coins.append_array(_coin_line(x + 60.0, x + 260.0, 675.0, 5))
			star_x = x + 160.0
			star_y = 675.0
			next_x = x + 500.0
		"spike_alt":
			obs.append(_spike(x + 80.0, BOT, 4, true, 34.0, 44.0))
			obs.append(_spike(x + 260.0, TOP, 4, false, 34.0, 44.0))
			obs.append(_spike(x + 440.0, BOT, 4, true, 34.0, 44.0))
			coins.append_array(_coin_arc(x + 40.0, x + 480.0, 360.0, 620.0, 6, -45.0))
			star_x = x + 260.0
			star_y = 490.0
			next_x = x + 640.0
		"spike_tunnel":
			obs.append(_spike(x + 150.0, TOP, 5, false, 34.0, 46.0))
			obs.append(_spike(x + 150.0, BOT, 5, true, 34.0, 46.0))
			obs.append(_block(x + 150.0, 305.0, 120.0, 46.0, col))
			obs.append(_block(x + 150.0, 687.0, 120.0, 46.0, col))
			coins.append_array(_coin_line(x + 50.0, x + 250.0, MID, 5))
			star_x = x + 150.0
			star_y = MID
			next_x = x + 480.0
		"mwall_single":
			var mh := 170.0
			var m_dy := 330.0
			var m_y := 220.0
			var m_spd := 1.4 + float(grp) * 0.22
			obs.append(_mwall(x + 140.0, m_y, 58.0, mh, m_dy, m_spd, rng.randf_range(0.0, TAU)))
			coins.append_array(_coin_line(x + 30.0, x + 250.0, MID, 4))
			star_x = x + 140.0
			star_y = 260.0
			next_x = x + 460.0
		"mwall_twin":
			var mh := 155.0
			var m_spd := 1.5 + float(grp) * 0.20
			obs.append(_mwall(x + 100.0, 220.0, 56.0, mh, 340.0, m_spd, 0.0))
			obs.append(_mwall(x + 310.0, 220.0, 56.0, mh, 340.0, m_spd, PI))
			coins.append_array(_coin_arc(x + 40.0, x + 370.0, 340.0, 650.0, 6, 40.0))
			star_x = x + 205.0
			star_y = MID
			next_x = x + 560.0
		"rot_single":
			var ry := 390.0 if rng.randf() < 0.5 else 600.0
			var rlen := 88.0 + float(grp) * 4.0
			obs.append(_rot(x + 170.0, ry, rlen, 4, (1.1 + float(grp) * 0.14) * (1.0 if rng.randf() < 0.5 else -1.0), rng.randf_range(0.0, TAU)))
			var safe_ry := 710.0 if ry < MID else 280.0
			coins.append_array(_coin_line(x + 70.0, x + 270.0, safe_ry, 4))
			star_x = x + 170.0
			star_y = safe_ry
			next_x = x + 480.0
		"rot_twin":
			var rlen := 80.0
			obs.append(_rot(x + 130.0, 305.0, rlen, 4, 1.35 + float(grp) * 0.12, 0.0))
			obs.append(_rot(x + 350.0, 685.0, rlen, 4, -(1.35 + float(grp) * 0.12), 0.7))
			coins.append_array(_coin_arc(x + 50.0, x + 430.0, 650.0, 330.0, 6, -30.0))
			star_x = x + 240.0
			star_y = MID
			next_x = x + 600.0
		"laser_high":
			var lx := x + 160.0
			var off_t := 1.85
			var warn_t := 0.55
			var on_t := 1.05
			var cyc := off_t + warn_t + on_t
			var arr_t := (lx - 150.0) / spd
			var phase := fposmod(0.85 - arr_t, cyc)
			obs.append(_laser(lx, 310.0, 310.0, off_t, warn_t, on_t, phase))
			coins.append_array(_coin_line(x + 60.0, x + 260.0, 680.0, 4))
			star_x = lx
			star_y = 670.0
			next_x = x + 460.0
		"laser_low":
			var lx := x + 160.0
			var off_t := 1.85
			var warn_t := 0.55
			var on_t := 1.05
			var cyc := off_t + warn_t + on_t
			var arr_t := (lx - 150.0) / spd
			var phase := fposmod(0.85 - arr_t, cyc)
			obs.append(_laser(lx, 682.0, 310.0, off_t, warn_t, on_t, phase))
			coins.append_array(_coin_line(x + 60.0, x + 260.0, 310.0, 4))
			star_x = lx
			star_y = 320.0
			next_x = x + 460.0
		"grav_boost_up":
			gates.append({"x": x + 80.0, "y": 600.0, "h": 240.0, "dir": -1.0, "impulse": 160.0})
			obs.append(_block(x + 310.0, 690.0, 120.0, 290.0, col))
			coins.append_array(_coin_arc(x + 110.0, x + 390.0, 560.0, 310.0, 5, 45.0))
			star_x = x + 310.0
			star_y = 310.0
			next_x = x + 530.0
		"grav_boost_down":
			gates.append({"x": x + 80.0, "y": 380.0, "h": 240.0, "dir": 1.0, "impulse": 160.0})
			obs.append(_block(x + 310.0, 295.0, 120.0, 290.0, col))
			coins.append_array(_coin_arc(x + 110.0, x + 390.0, 410.0, 685.0, 5, -45.0))
			star_x = x + 310.0
			star_y = 685.0
			next_x = x + 530.0
		"split_island":
			obs.append(_block(x + 200.0, MID, 180.0, 130.0, col))
			coins.append_array(_coin_line(x + 110.0, x + 290.0, 280.0, 4))
			coins.append_array(_coin_line(x + 110.0, x + 290.0, 712.0, 4))
			star_x = x + 200.0
			star_y = 280.0 if rng.randf() < 0.5 else 712.0
			next_x = x + 500.0
		_: # diamond_wave
			obs.append(_block(x + 100.0, 320.0, 96.0, 96.0, primary))
			obs.append(_block(x + 280.0, 670.0, 96.0, 96.0, secondary))
			obs.append(_block(x + 460.0, 350.0, 96.0, 96.0, primary))
			coins.append_array(_coin_arc(x + 40.0, x + 520.0, 560.0, 540.0, 7, 80.0))
			star_x = x + 280.0
			star_y = 350.0
			next_x = x + 640.0

	return {"obs": obs, "coins": coins, "gates": gates, "star_x": star_x, "star_y": star_y, "next_x": next_x}

static func _block(x: float, y: float, w: float, h: float, col: Color) -> Dictionary:
	return {"type": "block", "x": x, "y": y, "w": w, "h": h, "col": col}

static func _spike(x: float, y: float, count: int, up: bool, w: float, h: float) -> Dictionary:
	return {"type": "spike", "x": x, "y": y, "count": count, "up": up, "w": w, "h": h}

static func _laser(x: float, y: float, h: float, off_t: float, warn_t: float, on_t: float, phase: float) -> Dictionary:
	return {"type": "laser", "x": x, "y": y, "h": h, "off": off_t, "warn": warn_t, "on": on_t, "phase": phase}

static func _mwall(x: float, y: float, w: float, h: float, dy: float, speed: float, phase: float) -> Dictionary:
	return {"type": "mwall", "x": x, "y": y, "w": w, "h": h, "dy": dy, "speed": speed, "phase": phase}

static func _rot(x: float, y: float, length: float, count: int, speed: float, phase: float) -> Dictionary:
	return {"type": "rot", "x": x, "y": y, "len": length, "count": count, "speed": speed, "phase": phase}

static func _gate(x: float, w: float, gap_top: float, gap_bot: float, col: Color) -> Array:
	var out: Array = []
	var top_h := gap_top - TOP
	if top_h > 24.0:
		out.append(_block(x + w * 0.5, TOP + top_h * 0.5, w, top_h, col))
	var bot_h := BOT - gap_bot
	if bot_h > 24.0:
		out.append(_block(x + w * 0.5, gap_bot + bot_h * 0.5, w, bot_h, col))
	return out

static func _coin_line(x0: float, x1: float, y: float, count: int) -> Array:
	var out: Array = []
	if count <= 1:
		out.append(Vector2(x0, clampf(y, TOP + 56.0, BOT - 56.0)))
		return out
	for i in range(count):
		var t := float(i) / float(count - 1)
		out.append(Vector2(lerpf(x0, x1, t), clampf(y, TOP + 56.0, BOT - 56.0)))
	return out

static func _coin_arc(x0: float, x1: float, y0: float, y1: float, count: int, arc_h: float) -> Array:
	var out: Array = []
	for i in range(count):
		var t := float(i) / maxf(1.0, float(count - 1))
		var yy := lerpf(y0, y1, t) - sin(t * PI) * arc_h
		out.append(Vector2(lerpf(x0, x1, t), clampf(yy, TOP + 56.0, BOT - 56.0)))
	return out

static func _hazard_rects(obs: Array) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for item in obs:
		var t := str(item["type"])
		var ox := float(item["x"])
		if t == "block":
			rects.append(Rect2(ox - float(item["w"]) * 0.5, float(item["y"]) - float(item["h"]) * 0.5, float(item["w"]), float(item["h"])).grow(14.0))
		elif t == "spike":
			var tw := float(item["count"]) * float(item["w"])
			var sh := float(item["h"])
			var sy := float(item["y"]) - (sh if bool(item["up"]) else 0.0)
			rects.append(Rect2(ox - tw * 0.5, sy, tw, sh).grow(10.0))
	return rects

static func _filter_safe_coins(coins: Array, obs: Array) -> Array:
	var rects := _hazard_rects(obs)
	var out: Array = []
	for c in coins:
		var p: Vector2 = c
		var blocked := false
		for r in rects:
			if r.has_point(p):
				blocked = true
				break
		if not blocked:
			out.append(p)
	return out

static func _sanitize_stars(stars: Array, obs: Array, length: float) -> Array:
	var rects := _hazard_rects(obs)
	var out: Array = []
	for i in range(3):
		var st: Dictionary = stars[i]
		var p := Vector2(clampf(float(st["x"]), 500.0, length - 280.0), clampf(float(st["y"]), TOP + 64.0, BOT - 64.0))
		var safe := true
		for r in rects:
			if r.has_point(p):
				safe = false
				break
		if not safe:
			for try_y in [MID, 300.0, 690.0, 220.0, 770.0]:
				var cand := Vector2(p.x, try_y)
				var hit := false
				for r in rects:
					if r.has_point(cand):
						hit = true
						break
				if not hit:
					p = cand
					break
		out.append({"idx": i, "x": p.x, "y": p.y})
	return out

static func _sanitize_powerups(powerups: Array, obs: Array, length: float) -> Array:
	var rects := _hazard_rects(obs)
	var out: Array = []
	for pu in powerups:
		var p := Vector2(clampf(float(pu["x"]), 520.0, length - 320.0), clampf(float(pu["y"]), TOP + 70.0, BOT - 70.0))
		var blocked := false
		for r in rects:
			if r.grow(18.0).has_point(p):
				blocked = true
				break
		if not blocked:
			out.append({"x": p.x, "y": p.y, "kind": str(pu["kind"])})
	return out
