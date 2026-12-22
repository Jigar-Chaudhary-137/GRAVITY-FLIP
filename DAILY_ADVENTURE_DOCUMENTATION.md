# GRAVITY FLIP — 365 Daily Adventures Documentation

**Studio:** NextBuildX  
**Mode:** Daily Adventure (`DAY 001` – `DAY 365`)  
**Independence:** Completely separate from the 200-level campaign. Completing or replaying a Daily Adventure never alters campaign unlocks, stars, or records.

---

## Architecture Overview

| File | Responsibility |
| --- | --- |
| `levels/daily_adventure_layouts.gd` | Deterministic layout builder producing 365 unique names, environments, multi-section obstacle choreography, 3 stars, bonus routes, gravity gates, and power-ups. |
| `systems/daily_adventure_manager.gd` | Autoload handling calendar-date rotation, single-grant reward protection, streak calculation, milestone badges, history records, and clock-rollback guard. |
| `obstacles/gravity_gate.gd/.tscn` | Directional boost/pull gate mechanic used in Daily Adventures. |
| `ui/daily_adventure_menu.gd/.tscn` | Dedicated Dashboard screen with live environment preview, difficulty badge, reward breakdown, streak counters, countdown timer, and recent history list. |
| `scenes/game.gd` & `levels/world_1/base_level.gd` | Loads daily layouts when `GameManager.is_daily_adventure` is active and routes completions strictly to `DailyAdventureManager`. |
| `ui/level_complete.gd` | Displays a dedicated `DAY XXX COMPLETE!` screen with reward breakdown, streak count, and optional Robot Dance celebration. |

---

## Level Structure & Difficulty Groups

Every Daily Adventure level uses a multi-section layout designed to feel longer and more special than a standard campaign level:
1. **Opening Warm-Up** — Safe runway, guiding coin arc, optional gravity gate.
2. **Main Obstacle Challenge** — 2 to 3 non-repeating obstacle modules scaled by difficulty group.
3. **Collectible Section** — High-value coin arc wave and optional power-up spawn (`shield`, `magnet`, `time_warp`).
4. **Special Hazard Section** — Rotating hazards, arrival-synced partial lasers, moving walls, or spike tunnels.
5. **Optional Bonus Route** — Split island routing players to a high-reward coin vault with a gravity gate.
6. **Final Challenge** — Multi-stage closing sequence.
7. **Finish Portal** — Clean runway and theme-matched exit portal.

### Five Difficulty Groups
- **Days 001–073:** Beginner & Easy (speeds ~218–228 px/s)
- **Days 074–146:** Easy & Medium (speeds ~226–237 px/s)
- **Days 147–219:** Medium & Hard (speeds ~235–245 px/s)
- **Days 220–292:** Hard & Expert (speeds ~243–254 px/s)
- **Days 293–365:** Expert & Master (speeds ~252–262 px/s)

---

## Date Rotation & Offline-First Sync Policy

- Each calendar day deterministically maps to `DAY 001`–`DAY 365` using day-of-year modulo 365 (`Jan 1 = DAY 001`, leap-year day wraps safely into `1..365`).
- All players on the same calendar date receive the same level.
- **Anti-abuse & future server seam:**
  - `claimed_rewards` dictionary locks each reward tier (`completion`, `three_stars`, `bonus`, `perfect`) per `YYYY-MM-DD` date key so replaying never grants coins twice.
  - `max_seen_date` resists simple backwards-clock rollback exploits offline.
  - `DailyAdventureManager.set_date_override_for_testing()` provides a clean injection seam for future trusted server time and cloud validation.

---

## Reward Structure & Streaks

- **Daily Completion:** 100 coins (once per date)
- **Three Stars Bonus:** +75 coins (once per date)
- **Bonus Route / Coin Target:** +50 coins (once per date)
- **Perfect Completion (3★ + Bonus + No Death):** +25 coins (once per date)
- **Maximum Daily Reward (before milestone & picked-up coins):** 250 coins

Streak milestones (single-grant): 3d (50c), 7d (150c), 14d (250c), 30d (500c), 60d (750c), 100d (1,200c), 180d (2,000c), 365d (5,000c). Missing a day preserves all previous records and `longest_streak` without harsh punishment.
