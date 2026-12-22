# GRAVITY FLIP — Coin Shop & Customization Documentation

**Studio:** NextBuildX  
**Engine:** Godot 4.8 (GL Compatibility)  
**Save Schema:** Version 6 (`user://gravity_flip_save.json`)  
**Monetization Policy:** 100% Free — zero real-money purchases, zero ads, earned in-game coins only.

---

## Architecture Overview

| File | Responsibility |
| --- | --- |
| `systems/cosmetic_catalog.gd` | Autoload defining all 7 cosmetic categories, pricing tiers, default owned/equipped items, and lookup APIs. |
| `systems/environment_catalog.gd` | Autoload defining all 10 cosmetic environments and theme override helpers (visual only). |
| `systems/save_manager.gd` | Persistent v6 save system with atomic `.tmp` + `.bak` writes, duplicate purchase guards, and migration from v1–v5. |
| `ui/coin_shop_menu.gd/.tscn` | Mobile-friendly Coin Shop UI with live previews, category/sub-slot tabs, purchase confirmation, and status badges. |
| `ui/environments_menu.gd/.tscn` | Separate Environment Collection UI with live parallax preview and `World Default` toggle. |
| `player/robot_visual.gd` | Renders equipped hats, glasses, antennas, face expressions, shoulder decorations, and ornaments (preview-capable). |
| `player/motion_trail.gd` | Renders all 8 movement trails and 6 gravity-flip visual effects (respects `trail_intensity` & `reduced_motion`). |
| `obstacles/exit_portal.gd` | Applies equipped portal theme colors while preserving identical capture collider radii. |
| `ui/confetti_burst.gd` | Renders all 5 victory celebrations including fireworks, mega confetti, golden gala, and grand finale. |
| `ui/fun_backdrop.gd` | Applies equipped Menu Themes across the Home, Shop, Environments, and Daily Adventure screens. |
| `ui/profile_menu.gd` | Applies equipped profile frame, nameplate, player badge, and profile background. |

---

## Cosmetic Categories

1. **Robot Accessories** (`accessory`) — Sub-slots: `hat`, `glasses`, `antenna`, `face`, `shoulder`, `ornament`.
   - Hats: Pilot Cap, Star Beanie, Cosmic Wizard, Dapper Top Hat, Royal Crown.
   - Glasses: Retro Specs, Cool Shades, Neon Visor, Star Goggles, Holo Lenses.
   - Antennas: Bouncy Coil, Heart Signal, Astro Dish, Tesla Spire.
   - Face Expressions: Sunny Smile, Cheeky Wink, Smirk Mode, Rosy Cheeks, 8-Bit Eyes, Starstruck.
   - Shoulder Decorations: Turbo Fins, Mecha Pauldrons, Angel Wings, Plasma Jets.
   - Special Ornaments: Bow Tie, Gold Medal, Solar Halo, Mini Saturn.
2. **Movement Effects** (`trail`): Skin Trail (default), Pixel, Ice, Fire, Electric, Shadow, Rainbow, Galaxy, Golden.
3. **Gravity Flip Effects** (`flip`): Classic Pulse (default), Bubble Burst, Energy Burst, Electric Flip, Star Explosion, Lightning Strike, Cosmic Distortion.
4. **Portal Collection** (`portal`): World Portal (default), Aqua, Neon, Crystal, Fire, Galaxy, Golden.
5. **Victory Celebrations** (`victory`): Classic Pop (default), Mega Confetti, Robot Dance, Sky Fireworks, Golden Gala, Grand Finale.
6. **Player Profile Customization** (`profile`) — Sub-slots: `profile_frame`, `profile_nameplate`, `profile_badge`, `profile_bg`.
7. **Menu Themes** (`menu_theme`): Sunny Sky (default), Ocean, Candy, Jungle, Cyber, Space, Galaxy.

---

## Separate Environment Collection

10 visual environments (`systems/environment_catalog.gd`) plus `campaign_default` ("World Default") so players can always restore each campaign world's original identity:
1. Neon City (Default Owned — 0c)
2. Aqua Ocean (400c)
3. Cosmic Galaxy (450c)
4. Inferno (650c)
5. Candy Kingdom (850c)
6. Jungle Adventure (900c)
7. Ice Kingdom (1,150c)
8. Golden Temple (1,800c)
9. Cyber World (2,200c)
10. Dream Dimension (3,900c)

All environments strictly modify visual rendering (`sky_top/mid/bot`, parallax layers, palette, particles, and portal glow) and never alter obstacle collisions, speeds, or level difficulty.

---

## Shop Integrity & Safety Guards

- **Duplicate purchase protection:** `SaveManager.purchase_cosmetic()` and `SaveManager.purchase_environment()` immediately return `false` if the item is already owned, never deducting coins twice.
- **Insufficient coins check:** Both the UI and `SaveManager.spend_coins()` reject negative or over-balance spends.
- **Confirmation dialog:** Every purchase requires explicit confirmation displaying item name, price, and post-purchase balance.
- **Immediate persistence:** Purchases, equips, and unequips write immediately via atomic temp-file swap with `.bak` backup copy.
- **Preservation guarantee:** Existing 50 robot skins remain untouched in `ui/skins_menu.gd` and `GameManager.SKINS`.
