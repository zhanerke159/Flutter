# Users — Practice 14: Ship It

A users list app with offline mode, camera and a signed release build. `applicationId`: `kz.zhanerke.users`.

## How to run (four ways)

```bash
# 1. Defaults
flutter run

# 2. No network (fake data)
flutter run --dart-define=USE_FAKES=true

# 3. From an env file
flutter run --dart-define-from-file=env/local.json

# 4. Production release build
flutter build apk --release --dart-define-from-file=env/prod.json
```

Full release command with obfuscation:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Release

[v1.0.1 (2): Try it on your phone](https://github.com/zhanerke159/flutter/releases/tag/v1.0.1). Download `app-arm64-v8a-release.apk` and install it on an Android phone.

Screenshot of the release page: `screenshot_release_page.png`. `screenshot_about_release.png` was not made: I have no Android phone (I use an iPhone).

## Pre-release checklist

| # | Item | Done | Proof |
|---|---|---|---|
| 1 | applicationId is my own, reverse-domain (not com.example) | [x] | `kz.zhanerke.users` in build.gradle.kts |
| 2 | minSdk / targetSdk / versionCode / versionName come from `flutter.*` | [ ] | build.gradle.kts |
| 3 | Version bumped (at least 1.0.1+2), build number went up | [ ] | pubspec.yaml, About `1.0.1 (2)` |
| 4 | Key is outside the project, backup is not on this laptop | [ ] | NOTES.md |
| 5 | Keys and key.properties are in .gitignore and never in history | [ ] | `git log --all --diff-filter=A --name-only \| grep -e jks -e key.properties` prints nothing |
| 6 | Release is signed with my key, not the debug key | [x] | `apksigner verify --print-certs` in NOTES.md |
| 7 | Host comes from `--dart-define`, `fromEnvironment` only in env.dart | [ ] | `grep -rn fromEnvironment lib/` |
| 8 | No-network mode (`USE_FAKES`) works | [ ] | launch in airplane mode |
| 9 | Developer host switch exists only behind `kDebugMode` | [ ] | settings screen |
| 10 | INTERNET is in the main AndroidManifest | [ ] | android/app/src/main/AndroidManifest.xml |
| 11 | Icon (adaptive), splash (Android 12), name `Users` | [ ] | emulator / phone home screen |
| 12 | Release built with `--obfuscate --split-debug-info`, symbols archived | [x] | releases/1.0.1+2/symbols |
| 13 | APK installed from the file on a real phone over mobile data; launch, airplane mode, photo without permission, rotation and About checked | [ ] NOT DONE | no Android phone (iPhone) |
| 14 | `flutter analyze` 0, `dart format .`, `flutter test` green; GitHub Release with the APK | [ ] | screenshot_release_page.png |
