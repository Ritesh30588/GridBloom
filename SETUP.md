# GridBloom — Environment Setup (Manual Steps)

## Current Status (auto-detected)

| Tool | Status | Path Checked |
|------|--------|--------------|
| Godot 4.x | ❌ Not installed | `C:\Program Files\Godot`, `C:\Godot` |
| JDK (Java) | ❌ Not installed | `C:\Program Files\Java` |
| Android SDK | ❌ Not installed | `C:\Android\SDK`, `%LOCALAPPDATA%\Android\Sdk` |
| `godot` command | ❌ Not in PATH | — |
| `java` / `javac` | ❌ Not in PATH | — |
| `adb` | ❌ Not in PATH | — |

## Step 1 — Install Godot 4.x (Stable)

1. Go to: https://godotengine.org/download
2. Download **Godot 4.x Standard** (Windows, .zip)
3. Extract to `C:\Godot` (or any folder)
4. Add `C:\Godot` to your system PATH, OR run godot via full path:
   ```
   C:\Godot\Godot_v4.x-stable_win64.exe --path C:\Users\ASUS\GridBloom
   ```

## Step 2 — Install JDK (Java Development Kit)

1. Go to: https://adoptium.net/ (Eclipse Temurin) or https://www.oracle.com/java/
2. Download **JDK 17 or 21** (Windows x64 installer)
3. Install to default location
4. Add `JAVA_HOME` environment variable pointing to JDK install folder
5. Add `%JAVA_HOME%\bin` to PATH
6. Verify: `java -version` and `javac -version`

## Step 3 — Install Android SDK + Build Tools

1. Go to: https://developer.android.com/studio
2. Download **Android Studio** (includes SDK)
3. Install Android Studio
4. Open Android Studio → SDK Manager → install:
   - Android SDK Platform-Tools (adb)
   - Android SDK Build-Tools (latest)
   - Android SDK Command-line Tools
   - At least one Android platform (e.g., Android 14.0 / API 34)
5. Set `ANDROID_HOME` or `ANDROID_SDK_ROOT` to your SDK path
6. Add `%ANDROID_HOME%\platform-tools` and `%ANDROID_HOME%\tools\bin` to PATH
7. Verify: `adb --version`

## Step 4 — Install Godot Android Export Templates

1. Run Godot once
2. Editor → Manage Export Templates → Download and install matching version
3. These are required to export Android APK

## Step 5 — Open GridBloom in Godot

```
C:\Godot\Godot_v4.x-stable_win64.exe --path C:\Users\ASUS\GridBloom
```

Or if Godot is in PATH:
```
godot --path C:\Users\ASUS\GridBloom
```

## Step 6 — Configure Android Export Preset

In Godot Editor:
1. Project → Export
2. Add → Android
3. Set:
   - Package ID: `com.gridbloom.blockpuzzle`
   - App Name: `GridBloom`
   - Icon: `res://assets/icon.png`
   - Android APK → Custom Build → select your Android SDK path
   - Debug → keystore: let Godot generate a debug keystore, OR provide your own

## Step 7 — Export Debug APK

1. Project → Export → Android → Export Project
2. Save as: `C:\Users\ASUS\GridBloom/build/GridBloom-debug.apk`
3. Verify APK exists:
   ```
   Test-Path "C:\Users\ASUS\GridBloom/build/GridBloom-debug.apk"
   ```

## Step 8 — Install on Android Device

1. Enable Developer Options + USB Debugging on your Android phone
2. Connect via USB
3. Install APK:
   ```
   adb install C:\Users\ASUS\GridBloom/build/GridBloom-debug.apk
   ```

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `godot` not found | Add Godot folder to PATH or use full path |
| `java` not found | Install JDK, set JAVA_HOME |
| `adb` not found | Install Android SDK platform-tools |
| Export fails | Ensure Android export templates installed in Godot |
| APK not generated | Check Export Preset → Android → Custom Build SDK path |

## Notes

- All game code is GDScript (free, no paid AI API needed)
- Game is fully playable offline (Classic Mode)
- AdMob integration uses Google test ad unit IDs only; live ads require your own AdMob account