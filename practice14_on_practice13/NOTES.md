# NOTES.md — Practice 14: Ship It

App: users (`kz.zhanerke.users`). Built on the Practice 13 app (`UserRepository` interface, `HttpUserRepository`, `FakeUserRepository`, tests).

## Level 1: Identity and version

`version: 1.0.0+1` in pubspec.yaml has two halves:

- **`1.0.0` (versionName)** is read by people. It is what they see in the store and on the About screen.
- **`+1` (versionCode / build number)** is read by the store. It is an integer the store uses to decide that one upload is newer than another.
- **The `+N` half must change on every upload.** If the build number does not go up, the store rejects the upload. `1.0.0` changes when something people can see changes.

`versionCode` and `versionName` in `build.gradle.kts` are read from pubspec (`flutter.versionCode`, `flutter.versionName`) and never typed by hand.

Break-it-on-purpose check: with `versionCode = 1` hard-coded in Gradle and pubspec at `+3`, the About screen would still say `(1)`, because Gradle would ignore pubspec. Not done on my machine; `versionCode` stays `flutter.versionCode` in the repository.

## Level 2: The key

- The upload key lives outside the project: `C:\Users\Huawei\upload-keystore.jks`.
- Backup: <<WRITE: where the copy of upload-keystore.jks is, e.g. Google Drive / flash drive. No password>>.
- The password is not in the repository. It is only in `android/key.properties` (which is in `.gitignore`) and in <<WRITE: where you keep it, e.g. a password manager>>.
- Key SHA-256 fingerprint: `4C:01:11:9A:7C:D3:05:FA:5B:90:45:77:90:73:BC:4C:A7:CF:91:EE:2B:EA:C0:4A:51:7C:72:C5:8B:A3:59:C9`

Output of `keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`:

On this APK `keytool -printcert -jarfile` prints `Not a signed jar file`. The APK is signed with APK Signature Scheme v2 (minSdk 24+), and keytool only reads the old v1 (jar) signature. So the check was done with `apksigner` from the Android SDK build-tools:

```
> apksigner verify --print-certs -v build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Number of signers: 1
Signer #1 certificate DN: CN=Manapaly, OU=Zhan, O=kkk, L=Almaty, ST=Almaty, C=mm
Signer #1 certificate SHA-256 digest: 4c01119a7cd305fa5b9045779073bc4ca7cf91ee2beac04a517c72c58ba359c9
Signer #1 key algorithm: RSA
Signer #1 key size (bits): 2048
```

The SHA-256 matches the fingerprint of the `upload` key (`keytool -list`), so the release is signed with my key, not the debug key.

### What a classmate could do if the key and applicationId were committed

They could build an APK with my `applicationId` and sign it with my key. Android treats such a file as an update of my app (same signature, same id). That lets them publish a fake that installs over my app on users' phones, or upload their own version to the store in my name. If the password from `key.properties` were committed too, they would not even need to guess anything.

### What Play App Signing changes

Google keeps the real app signing key, and I only hold an upload key that proves my uploads are mine. If the upload key is stolen or lost, it can be reset through Google support and I can keep updating the app. Without Play App Signing, losing the key means the app can never be updated again.

### Two commands that scrub a file from git history

```
git filter-repo --path android/key.properties --invert-paths
git push --force
```

(`git filter-branch` or BFG Repo-Cleaner work instead of `git filter-repo`.) A key that was ever in a public repository must still be treated as compromised: it has to be replaced, not just removed from history.

## Level 3: Environments

### Why the host switch cannot be done with fromEnvironment

`String.fromEnvironment` is evaluated at compile time: the value from `--dart-define` is baked into the code as a constant (`const`) when the app is built. It cannot be changed after the build, but the switch in Settings has to change the host while the app is running. That is why it is stored in `shared_preferences` and not in `Env`.

### Why it must never be visible in a release build

If a release app lets the user type any host, anyone with the phone can point the app at their own server. They could then see the app's requests and answer them with fake data that looks real. So the tile is behind `if (kDebugMode)`, it does not exist in release, and the saved value is never read there. `kDebugMode` is a compile-time `false` in release, so the tile and the code behind it are removed from the release binary.

### Checks

- `grep -rn fromEnvironment lib/` (PowerShell: `Select-String -Path lib\*.dart -Pattern fromEnvironment -Recurse`) finds only `lib/core/env.dart`. Confirmed.
- `flutter run --dart-define=USE_FAKES=true` in airplane mode: two users, About shows the host, the app never touched the network. `main.dart` picks `FakeUserRepository` (`lib/features/users/fake_user_repository.dart`, moved from `test/fakes` in Practice 13) when `Env.useFakes` is true, otherwise `HttpUserRepository`. Not re-run in airplane mode for this write-up.
- `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid`: About shows both values and the list shows the Offline view. Not re-run for this write-up.
- Release built without the env file Not done (no Android phone).

## Level 4: Icon, splash, name

- Icon: three people silhouettes on a teal background (`#1E8881`), drawn with a script. Adaptive icon: foreground layer plus background colour. Android 12 splash: the icon inside a 768 circle on a 1152 image. The icon and name are visible on the emulator's home screen.
- App name: `Users` (`android:label` and `CFBundleDisplayName`).
- INTERNET is declared in the main manifest. The debug manifest declares it automatically, the release one does not. Without this line the release app cannot reach the network and shows the Offline view immediately (suspect number two in question 6 of the lecture). I checked that the line is present in the final APK (permissions: CAMERA, INTERNET). The remove-and-rebuild experiment was not done.

## Level 5: The release

Command:

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

| File | Size |
|---|---|
| app-arm64-v8a-release.apk (release, split, obfuscated) | 17.1 MB |
| app-debug.apk (`flutter build apk --debug`) | 120.2 MB |

The release APK is much smaller than the debug one: it has no debug data, the code is compiled ahead of time, unused code is removed, and it contains only one architecture.

### Symbols

Archive: `releases/1.0.1+2/` (arm64 APK and `symbols/`). The `symbols/` folder is in `.gitignore`.

Without the symbols, a crash log from an obfuscated app contains only unreadable names such as `package:users_api/... a.b.c` or raw addresses like `#00 abs 000000b4f1c8 virt 0000... _kDartIsolateSnapshotInstructions+0x...`. This command turns them back into file and function names:

```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

Symbols belong to one specific build and do not work for any other build.

### Check on a real phone

**Not done.** I have an iPhone, and a release APK installs only on Android, so I could not install it from a file on a real phone over mobile data. `screenshot_about_release.png` was not made. Not checked on a phone: first launch, airplane mode, Take photo with a denied permission, rotation, About `1.0.1 (2) · release · prod`.

The `.aab` was built once (`flutter build appbundle --release --dart-define-from-file=env/prod.json`): `build/app/outputs/bundle/release/app-release.aab`. It cannot be installed on a phone; it is the upload format for the store, which then builds the APKs for each device.

GitHub Release: https://github.com/zhanerke159/flutter/releases/tag/v1.0.1 (title `v1.0.1 (2): Try it on your phone`, with `app-arm64-v8a-release.apk` attached, 17.1 MB). Screenshot of the page: `screenshot_release_page.png`.

## Final checks

- `flutter analyze`: <<WRITE the result, e.g. "0 issues">>
- `dart format .`: <<WRITE: clean / N files changed>>
- `flutter test`: <<WRITE: All tests passed / not run>>
- `bash tool/check_layers.sh` (the Practice 13 layer grep): <<WRITE: prints nothing / what it printed>>
- `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` (PowerShell: `git log --all --diff-filter=A --name-only | Select-String -Pattern "jks|key.properties"`): prints nothing. No keystore or key.properties was ever committed.

## Three things I cannot fix after someone installed the app

1. **The applicationId** (`kz.zhanerke.users`). It is the identity of the app; if it changes, the store sees a new app.
2. **The signing key.** If it is lost, the app can never be updated. That is why the key is backed up outside this laptop and why Play App Signing should be enabled on the first upload.
3. **A build number that did not go up.** The store refuses the upload. The release is `1.0.1+2`; the next one must be `+3` or higher.

Everything else (a wrong host, a missing permission, an ugly icon) is just a new build away.
