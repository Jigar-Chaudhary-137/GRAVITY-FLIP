# GRAVITY FLIP — Release Preparation Guide (Next BuildX)

## Current Environment Status
- **Godot Engine:** `4.8.stable.official.6b1d9928d` at `C:\Users\Jigar\Downloads\Godot_v4.8\Godot_v4.8-stable_win64.exe`
- **Export Templates:** Missing (`%APPDATA%\Godot\export_templates` not installed)
- **Java JDK:** Found `C:\Program Files\Java\jdk-25.0.2` (Note: Godot 4 Android Gradle builds typically require **OpenJDK 17**)
- **Android SDK:** Missing (`ANDROID_HOME` / `ANDROID_SDK_ROOT` not configured)

## 1. Install Godot 4.8 Export Templates (Required for both Windows & Android)
1. Open Godot 4.8 and load `GRAVITY_FLIP/project.godot`.
2. Go to **Editor → Manage Export Templates…**.
3. Click **Download and Install** for `4.8.stable`.

## 2. Export Windows Desktop (`exports/GRAVITY_FLIP.exe`)
1. Go to **Project → Export…**.
2. Select **Windows Desktop** (already configured in `export_presets.cfg`).
3. Click **Export Project…** → save to `exports/GRAVITY_FLIP.exe`.
4. Launch `exports/GRAVITY_FLIP.exe` standalone to confirm portrait resizing (`450×800` default, aspect kept), keyboard/mouse input, and offline save persistence.

## 3. Set Up & Export Android (`exports/GRAVITY_FLIP.apk` / `.aab`)
1. Install **OpenJDK 17** (e.g. Eclipse Temurin 17).
2. Install **Android SDK** (via Android Studio or command-line tools) with Platform Tools, Build Tools, and Android SDK Platform 34/35.
3. In Godot: **Editor → Editor Settings → Export → Android**, set:
   - **Java SDK Path** → JDK 17 folder
   - **Android SDK Path** → Android SDK folder
4. Generate a release keystore for production signing (never commit keystores or passwords):
   ```powershell
   keytool -genkey -v -keystore nextbuildx-release.jks -alias gravityflip -keyalg RSA -keysize 2048 -validity 10000
   ```
5. In **Project → Export… → Android**:
   - Package Unique Name: `com.nextbuildx.gravityflip`
   - Orientation: Portrait (configured in `project.godot`)
   - Permissions: Internet disabled (`permissions/internet=false`, offline build)
   - For device testing: export **APK** to `exports/GRAVITY_FLIP.apk`.
   - For Google Play release: enable **Use Gradle Build** and change **Export Format** to **AAB**.
6. Test on a physical Android phone: touch-and-hold responsiveness, pause button dead zone, notch safe area, back/focus-loss pause, vibration toggle, and save persistence after force-close.

## 4. Monetization Readiness
- `systems/ad_service.gd` provides a clean passive boundary (`ADS_ENABLED = false`).
- Windows remains ad-free. No ad SDK is bundled and no fake ad buttons exist.
- When ready for Android AdMob, wire the plugin exclusively inside `AdService` without modifying gameplay or level progression code.
