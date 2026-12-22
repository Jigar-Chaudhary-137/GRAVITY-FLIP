# GRAVITY FLIP — Google Play Store Release Checklist

**Studio:** NextBuildX  
**Game:** GRAVITY FLIP  
**Permanent Package ID:** `com.nextbuildx.gravityflip`  
**Version:** `1.0.0` (`versionCode = 1`)  
**Engine:** Godot 4.8 (`GL Compatibility`)  
**Target API:** Android 16 (`target_sdk = 36`), `min_sdk = 24`, ARM64 + ARMv7  
**Release Deliverables Folder:** `exports/GRAVITY_FLIP_PlayStore_Release/`

---

## 1. Completed by Antigravity

- [x] Full project, source, scene, plugin, SDK, and permissions audit.
- [x] Official studio branding standardized to **`NextBuildX`** across the project (0 remaining mismatches).
- [x] Static rounded **Nunito** fonts (`ExtraBold`, `Bold`, `SemiBold`) bundled with high-contrast WCAG AA/AAA readability across all screens.
- [x] Android export presets configured in `export_presets.cfg`:
  - `Android Play Store (AAB)` (`gradle_build/export_format=1`, `target_sdk=36`, `min_sdk=24`, `arm64-v8a` + `armeabi-v7a`, `internet=false`, `vibrate=true`)
  - `Android Testing (APK)` (`gradle_build/export_format=0`, same permissions & SDK settings)
  - `Windows Desktop` preserved intact
- [x] Android lifecycle hardened: `config/quit_on_go_back=false`, `keep_screen_on=true`, `NOTIFICATION_APPLICATION_PAUSED` / `RESUMED` music & save safety, `NOTIFICATION_WM_GO_BACK_REQUEST` modal/pause handling.
- [x] `.gitignore` fixed to strictly exclude `*.keystore`, `*.jks`, `signing.properties`, `*.aab`, `*.apk`, `exports/`, `.tmp`, `.env`.
- [x] In-app offline **Privacy Policy** viewer added under **Settings → Privacy Policy**.
- [x] `AdService` confirmed passive (`ADS_ENABLED = false`), zero network/analytics/crash SDKs.
- [x] Play Store graphics generated from actual game artwork:
  - `store_assets/app_icon_512x512.png` (512×512)
  - `assets/store/icon_192.png` (192×192 launcher icon)
  - `assets/store/adaptive_fg_432.png` + `adaptive_bg_432.png` (432×432 adaptive icon)
  - `store_assets/feature_graphic_1024x500.png` (1024×500)
  - 7 real phone screenshots (`1080×1920`, exact 9:16)
- [x] Complete compliance & listing package written inside `exports/GRAVITY_FLIP_PlayStore_Release/`:
  - `PRIVACY_POLICY.md` & `PRIVACY_POLICY.html`
  - `DATA_SAFETY_WORKSHEET.md`
  - `PERMISSIONS_AND_SDK_REPORT.md`
  - `STORE_LISTING.md`
  - `RELEASE_SIGNING_GUIDE.md`
  - `TESTING_REPORT.md`
- [x] Automated QA (`40 PASSED, 0 FAILED`) + 200-level physics validator (`200/200 SOLVABLE | 0 ISSUE(S)`).
- [x] Verified Windows standalone build copied to `exports/GRAVITY_FLIP_PlayStore_Release/windows/`.

---

## 2. Blocked by Missing Dependencies (On This PC)

- [ ] **OpenJDK 17** is NOT installed (only Java 25 is present; Godot 4.8 Android Gradle builds require OpenJDK 17).
- [ ] **Android SDK** is NOT installed (`platforms;android-36`, `build-tools`, `platform-tools` / `adb`, `cmdline-tools`).
- [ ] **Private Android Release Keystore** (`.jks`) is NOT created or configured yet.
- [ ] Because of the above, **`GRAVITY_FLIP.aab`** and **`GRAVITY_FLIP_Test.apk`** have **NOT** been generated yet. Follow `RELEASE_SIGNING_GUIDE.md` after installing OpenJDK 17 + Android SDK.

---

## 3. Requires Your Action

- [ ] Install **OpenJDK 17** (`winget install EclipseAdoptium.Temurin.17.JDK`) and **Android SDK** (API 36 + build-tools + platform-tools), and set both paths in **Godot 4.8 → Editor Settings → Export → Android**.
- [ ] Generate your private upload keystore locally using `keytool` (see `RELEASE_SIGNING_GUIDE.md`) and back it up in two safe offline locations. Never share or commit the keystore or passwords.
- [ ] Export the signed **`GRAVITY_FLIP.aab`** and **`GRAVITY_FLIP_Test.apk`** locally using environment variables.
- [ ] Inspect the merged `AndroidManifest.xml` inside the exported `.aab` to confirm zero unexpected permissions.
- [ ] Fill in `[INSERT SUPPORT EMAIL]`, `[INSERT EFFECTIVE DATE]`, and `[INSERT DEVELOPER COUNTRY / ADDRESS]` inside `PRIVACY_POLICY.html` / `PRIVACY_POLICY.md`.
- [ ] Host `PRIVACY_POLICY.html` at a public **HTTPS** URL (e.g., GitHub Pages, Cloudflare Pages, or your domain) and verify it opens without login.
- [ ] Create your support email address and add it to the Play Store listing.

---

## 4. Requires Google Play Console (Account-Level — Cannot Be Done by Antigravity)

- [ ] Create the app entry in Google Play Console with package ID **`com.nextbuildx.gravityflip`**.
- [ ] Opt into **Google Play App Signing**.
- [ ] Complete **App Content** declarations:
  - Privacy Policy URL (your hosted HTTPS page)
  - Ads declaration (`No, my app does not contain ads` for v1.0.0)
  - App access (`All functionality available without special access / no login`)
  - Content Rating questionnaire (IARC)
  - Target Audience & Content (review Families Policy carefully before checking under-13!)
  - Data Safety form (use `DATA_SAFETY_WORKSHEET.md` as your starting guide)
- [ ] Upload Store Listing graphics (`app_icon_512x512.png`, `feature_graphic_1024x500.png`, 7 phone screenshots) and descriptions from `STORE_LISTING.md`.
- [ ] Upload signed `GRAVITY_FLIP.aab` to **Internal testing** first.
- [ ] Check whether your Play Console account type (new personal developer account) requires a **12-tester / 14-day closed test** before applying for Production access.
- [ ] Review Google Play **Pre-launch report**, crashes, and ANRs before promoting to Production.

---

## 5. Not Yet Tested

- [ ] Real physical Android device install & playtest on **4 GB / 6 GB / 8 GB RAM** devices.
- [ ] Real Android lifecycle testing (backgrounding, incoming call audio interruption, lock/unlock, gesture back).
- [ ] Android emulator install & smoke test of signed `.apk` / `.aab`.
- [ ] Manual human start-to-finish playthrough of all 200 levels (automated solver verified 200/200 solvable).
- [ ] Google Play Console Pre-launch report and review approval.
