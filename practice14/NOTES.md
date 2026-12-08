# NOTES.md — Practice 14: Ship It

Application: `users` (`kz.zhanerke.users`). Fill in everything marked with `<<...>>` after completing the corresponding tasks.

## Level 1: Identity and Version

`version: 1.0.0+1` in `pubspec.yaml` consists of two parts:

- **`1.0.0` (versionName):** Human-readable version. This is what users see in the app store and in the About screen.
- **`+1` (versionCode / build number):** An integer used by the app store to determine whether a new upload is newer than the previous one.
- **You must increment `+N` with every upload.** If the build number does not increase, Google Play will reject the upload. Change `1.0.0` when there are user-visible changes.

The `versionCode` and `versionName` values in `build.gradle.kts` are read from `pubspec.yaml` (`flutter.versionCode`, `flutter.versionName`). They should not be hardcoded manually.

**Intentional failure test:** When `versionCode = 1` in Gradle and `+3` in `pubspec.yaml`, the About screen still displays `(1)`. <<Confirm that you reproduced this behavior and restored `flutter.versionCode` afterwards.>>

## Level 2: Signing Key

- Upload key location: `C:\Users\Huawei\upload-keystore.jks` (outside the project).
- Backup location: <<Where the backup is stored (cloud / USB drive, without the password).>>
- The password is not stored in the repository. It is kept only in `android/key.properties` (listed in `.gitignore`) and in <<a password manager / a note outside the repository>>.
- SHA-256 key fingerprint: `4C:01:11:9A:7C:D3:05:FA:5B:90:45:77:90:73:BC:4C:A7:CF:91:EE:2B:EA:C0:4A:51:7C:72:C5:8B:A3:59:C9`

Output of `keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`:

```text
<<Paste the output here. It should contain your certificate details, not "Android Debug".>>
```

### What could a classmate do if the key and applicationId were stored in the repository?

They could build an APK using my `applicationId` and sign it with my key. Android would recognize this APK as an update to my application because it has the same application ID and signing certificate. This could allow them to distribute a fake version that replaces my application on users' devices or upload their own version to the store under my application's identity. If the password from `key.properties` were also stored there, they would not need to guess it.

### What does Play App Signing change?

Google stores the actual app signing key, while I keep only the upload key, which I use to authenticate my uploads. If the upload key is stolen or lost, it can be reset through Google Play support, and the application can continue receiving updates. Without Play App Signing, losing the signing key means that the application can no longer be updated.

### Two commands that remove a file from Git history

```bash
git filter-repo --path android/key.properties --invert-paths
git push --force
```

Alternatives include `git filter-branch` and BFG Repo-Cleaner. However, if a key has ever been exposed in a public repository, it must be considered compromised. It should be replaced, not just removed from Git history.

## Level 3: Environments

### Why can't the host switcher use `fromEnvironment`?

`String.fromEnvironment` is evaluated at compile time. The value provided through `--dart-define` is inserted into the code as a constant (`const`) when the application is built. It cannot be changed after compilation.

However, the Settings screen needs a switcher that can change the host while the application is running. Therefore, the selected host is stored in `shared_preferences` rather than in `Env`.

### Why should it not be available in release builds?

If users could enter any host in a release application, anyone with a phone could redirect the app's requests to their own server. They could then intercept requests and provide fake responses as if they were real data.

For this reason, the host selection tile is placed inside `if (kDebugMode)`. It is not available in release builds, and the saved value is not read.

### Verification

- `grep -rn fromEnvironment lib/` (PowerShell: `Select-String -Path lib\*.dart -Pattern fromEnvironment -Recurse`) finds only `lib/core/env.dart`: <<Confirm.>>

- `flutter run --dart-define=USE_FAKES=true` in airplane mode: two users are displayed, About shows the host, and the application does not make any network requests: <<Confirm.>>

- `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid`: About displays both values, and the user list shows Offline: <<Confirm.>>

- Release build without an environment file on the phone (if the local host was unavailable, the list was empty and About explained why): <<Describe what you observed.>>

## Level 4: Icon, Splash Screen, and App Name

- App icon: <<Describe what the icon looks like.>> Adaptive icon (foreground + background color), including the Android 12 splash screen.
- Application name: `Users` (`android:label`, `CFBundleDisplayName`).
- INTERNET permission is declared in the main manifest. The debug manifest declares it automatically, but the release manifest does not. Without this permission, the release application cannot access the network and immediately displays the Offline state (suspected cause No. 2 in Question 6 of the lecture). <<Confirm that you removed and restored this permission.>>

## Level 5: Release

Build command:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

| File | Size |
|---|---|
| `app-arm64-v8a-release.apk` (release, split, obfuscated) | <<NN.N MB>> |
| `app-debug.apk` (`flutter build apk --debug`) | <<NN.N MB>> |

The release APK is significantly smaller than the debug APK because it does not contain debugging information, the code is compiled using AOT, unused code is removed, and the APK is built for only one architecture.

### Debug Symbols

Archive location: `releases/1.0.1+2/` (arm64 APK and `symbols/` folder). The `symbols/` folder is included in `.gitignore`.

Without debug symbols, the stack trace in an obfuscated crash log contains unreadable names such as `package:users_api/... a.b.c` or memory addresses like `#00 abs 000000b4f1c8 virt 0000... _kDartIsolateSnapshotInstructions+0x...`.

To restore the original file and function names, use:

```bash
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols
```

Debug symbols are tied to a specific build. They cannot be used to de-obfuscate a different build.

### Real Device Verification

APK installed from a file using mobile data (not from the IDE):

- [ ] First launch: <<Describe what happened.>>
- [ ] Launch in airplane mode: the user list from Practice 12 is visible offline: <<Confirm.>>
- [ ] Take photo with permission denied: <<Describe what happened.>>
- [ ] Screen rotation: <<Describe what happened.>>
- [ ] About: `1.0.1 (2) · release · prod · <<host>>`

The `.aab` file was built once using:

```bash
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

Output: `build/app/outputs/bundle/release/app-release.aab`.

An `.aab` file cannot be installed directly on a phone. It is the format used for uploading the application to the app store. Google Play generates the appropriate APK for each device.

GitHub Release: <<Link to v1.0.1>>

## Final Verification

- `flutter analyze`: <<0 issues>>
- `dart format .`: <<clean>>
- `flutter test`: <<green>>
- `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` (PowerShell: `git log --all --diff-filter=A --name-only | Select-String -Pattern "jks|key.properties"`): <<No results / empty output>>
