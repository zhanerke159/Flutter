# Users — Practice 14: Ship It

An application with a user list, offline mode, camera functionality, and a release build. `applicationId`: `kz.zhanerke.users`.

## How to Run (Four Ways)

```bash
# 1. Default configuration
flutter run

# 2. Offline mode (fake repository)
flutter run --dart-define=USE_FAKES=true

# 3. Using an environment file
flutter run --dart-define-from-file=env/local.json

# 4. Production release build
flutter build apk --release --dart-define-from-file=env/prod.json
```

Full release command with obfuscation:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Release

[v1.0.1: Try it on your phone](<<GitHub Release link>>). Download `app-arm64-v8a-release.apk` and install it on your phone.

Screenshots: `screenshot_about_release.png`, `screenshot_release_page.png`.

## Pre-Release Checklist

> **IMPORTANT:** The assignment requires "14 items from the lecture." I do not have access to the lecture checklist, so the 14 items below are based on the assignment requirements. Compare them with the lecture checklist and adjust the names or order if they differ. Check each box only after actually verifying the item.

| # | Requirement | Done | Evidence |
|---|---|---|---|
| 1 | Custom reverse-domain applicationId (not `com.example`) | [ ] | `kz.zhanerke.users` in `build.gradle.kts` |
| 2 | minSdk / targetSdk / versionCode / versionName are read from `flutter.*` | [ ] | `build.gradle.kts` |
| 3 | Version updated (at least `1.0.1+2`), build number incremented | [ ] | `pubspec.yaml`, About screen `1.0.1 (2)` |
| 4 | Signing key stored outside the project, backup not on this laptop | [ ] | `NOTES.md` |
| 5 | Keystore files and `key.properties` are in `.gitignore`, and absent from Git history | [ ] | `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` returns no results |
| 6 | Release signed with my own key, not the debug key | [ ] | `keytool -printcert` output in `NOTES.md` |
| 7 | Host configured through `--dart-define`, `fromEnvironment` used only in `env.dart` | [ ] | `grep -rn fromEnvironment lib/` |
| 8 | Offline mode (`USE_FAKES`) works correctly | [ ] | Tested in airplane mode |
| 9 | Development host switcher available only under `kDebugMode` | [ ] | Settings screen |
| 10 | INTERNET permission declared in the main Android manifest | [ ] | `android/app/src/main/AndroidManifest.xml` |
| 11 | Adaptive app icon, Android 12 splash screen, application name `Users` | [ ] | Emulator / phone screenshot |
| 12 | Release built with `--obfuscate --split-debug-info`, symbols archived | [ ] | `releases/1.0.1+2/symbols` |
| 13 | APK installed from a file on a real phone using mobile data; first launch, airplane mode, photo permission denial, screen rotation, and About screen verified | [ ] | `screenshot_about_release.png` |
| 14 | `flutter analyze` reports 0 issues, `dart format .` is clean, `flutter test` passes, and GitHub Release contains the APK | [ ] | `screenshot_release_page.png` |