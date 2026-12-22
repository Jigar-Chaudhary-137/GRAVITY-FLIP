# GRAVITY FLIP — QA Report: Coin Shop, Environments & 365 Daily Adventures

**Studio:** NextBuildX  
**Engine:** Godot 4.8.stable (GL Compatibility)  
**Verification Method:** Automated headless test suites (`tools/qa_verify.tscn`, `tools/validate_daily_365.tscn`, `tools/validate_levels.tscn`).

> **Important Distinction:** All 365 Daily Adventure levels and 200 campaign levels were validated through **automated deterministic physics simulation and static fairness checks**, **not** manual human playthrough of every individual level.

---

## 1. Automated QA Suite (`tools/qa_verify.tscn`)

**Result:** **43 PASSED, 0 FAILED** (Exit Code `0`)

Highlights verified in the new update:
- **Test 4 (Scene Loading):** `coin_shop_menu.tscn`, `environments_menu.tscn`, `daily_adventure_menu.tscn`, `gravity_gate.tscn` plus all existing core & UI scenes load cleanly.
- **Test 28 (Achievements):** All **28 achievements** (18 original preserved + 10 new Daily/Shop/Environment badges), 6 categories, unlock dates, single-reward guard, and reward skins verified.
- **Test 29 (Save Migration v1–v5 → v6):** Atomic migration preserves all 200 levels, 50 skins, coins, stars, achievements, settings, seeds XP, removes temp files, and initializes v6 fields (`purchased_cosmetics`, `equipped_cosmetics`, `owned_environments`, `selected_environment`, `daily_adventures`).
- **Test 35 (Coin Shop):** All 7 categories, purchase flow, duplicate-purchase block, insufficient-coin block, equip/unequip toggle, Legendary detection, and save/reload persistence verified.
- **Test 36 (Environment Collection):** All 10 environments verified, duplicate-purchase guard verified, `campaign_default` ("World Default") restore verified, and palette/background override verified.
- **Test 37 (Daily Adventure Manager):** Deterministic calendar mapping (`2026-01-01 → DAY 001`), single-grant rewards (`100 + 75 + 50 + 25 = 250c`, replay awards `0c`), clock-rollback guard (`2025-12-31` blocked), consecutive streak increment (`streak = 2`), and complete campaign isolation (`unlocked_level` remained `42`).

---

## 2. 365-Day Daily Adventure Validator (`tools/validate_daily_365.tscn`)

**Result:** **365 / 365 PASSED** (Exit Code `0`, duration `1m 11s`)

| Metric | Result |
| --- | --- |
| Unique Level Names | **365 / 365** (`0` duplicates) |
| Unique Layout Signatures | **365 / 365** (`0` duplicates) |
| Static Fairness Issues | **0** (all blocks, moving walls, lasers, stars checked) |
| Physics Trajectory Reachability | **365 / 365** (`0` blocked days) |
| Difficulty Groups | 5 balanced groups (`001–073`, `074–146`, `147–219`, `220–292`, `293–365`) |
| Environment Distribution | Neon City: 37, Cosmic Galaxy: 37, Aqua Ocean: 37, Inferno: 36, Candy Kingdom: 36, Jungle Adventure: 36, Ice Kingdom: 36, Golden Temple: 36, Cyber World: 37, Dream Dimension: 37 |

Generated level index saved to [DAILY_365_LEVEL_INDEX.md](file:///c:/Users/Jigar/OneDrive/Desktop/Documents/GRAVITY_FLIP/DAILY_365_LEVEL_INDEX.md).

---

## 3. Campaign Regression Check (`tools/validate_levels.tscn`)

**Result:** **200 / 200 SOLVABLE | 0 ISSUE(S)** (Exit Code `0`, duration `3m 12s`)

Confirmed zero regressions across all 200 existing campaign levels (including `LEVEL 001` tightest=283px, `LEVEL 199` tightest=94px, and `LEVEL 200` tightest=127px).

---

## 4. Recommended Manual Playtest Pass

Before publishing a release build, manually spot-check on a target Android phone (portrait, GL Compatibility):
- Home screen card readability & equipped Menu Theme switching.
- Coin Shop purchase confirmation popup, live previews (Accessories, Trails, Flip FX, Portals, Victory, Profile, Menu Themes), and insufficient-coin feedback.
- Switching between `World Default` and custom Environments in campaign gameplay.
- Playing today's Daily Adventure end-to-end: Gravity Gate nudge feel, Bonus Route coin pickup, Exit Portal completion screen, Robot Dance animation, and replay reward lock.
