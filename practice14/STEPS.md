# What Remains to Be Done (In Order)

From this point on, do everything inside the `practice14` folder. All commands are written for PowerShell. I have not seen your code, so adjust file paths and Dart code names to match your project.

## 0. First, Verify That Levels 1–2 Are Complete

```powershell
flutter build apk --release
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -printcert -jarfile build\app\outputs\flutter-apk\app-release.apk
git status
```

The `keytool` output must show your own certificate details, not "Android Debug". `git status` must not show `key.properties` or `.jks` files.

Copy the `keytool` output into `NOTES.md`.

Then commit your changes:

```powershell
git add .
git commit -m "level 1-2: applicationId, release signing"
```

## 1. Level 1: Version and About Screen

1. In `pubspec.yaml`, set `version: 1.0.0+1` and add a proper `description`. Do not change `name: users_api`.
2. Run:

```powershell
flutter pub add package_info_plus
```

3. Add `lib/core/env.dart` and `about_screen.dart` from our previous chat (skip this step if you have already added them).
4. Add a tile in Settings that opens the About screen.
5. Verification: run `flutter run`. About should display:

   `1.0.0 (1) · debug · local · jsonplaceholder.typicode.com`

   Change the version in `pubspec.yaml` to `1.0.1+2`, perform a hot restart, and verify that it displays:

   `1.0.1 (2)`

6. **Intentional failure test:** Set `versionCode = 1` in `build.gradle.kts`, set the pubspec build number to `+3`, rebuild the app, and verify that About still displays `(1)`. Restore `flutter.versionCode` afterwards.

## 2. Level 3: Environment Configuration

In `main.dart`:

```dart
final UserRepository repo = Env.useFakes
    ? FakeUserRepository()
    : HttpUserRepository(ApiClient(http.Client(), host: Env.host));
```

Create `env/local.json` and `env/prod.json`:

**env/local.json**

```json
{
  "API_HOST": "jsonplaceholder.typicode.com",
  "ENV": "local"
}
```

**env/prod.json**

```json
{
  "API_HOST": "jsonplaceholder.typicode.com",
  "ENV": "prod"
}
```

Verification: run:

```powershell
Select-String -Path lib\*.dart -Pattern fromEnvironment -Recurse
```

Only `env.dart` should contain `fromEnvironment`.

### Developer: API Host (Debug Only)

Install the package:

```powershell
flutter pub add shared_preferences
```

Create `lib/core/dev_host.dart`:

```dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'env.dart';

/// Host chosen at runtime. Works only in debug builds.
class DevHost {
  static const _key = 'dev_api_host';

  /// In release this always returns Env.host: the saved value is never read.
  static Future<String> resolve() async {
    if (!kDebugMode) return Env.host;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? Env.host;
  }

  static Future<void> save(String host) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, host);
  }
}
```

Update `main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final host = await DevHost.resolve();

  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(ApiClient(http.Client(), host: host));

  // Keep your existing runApp(...) here.
}
```

Add this tile to Settings:

```dart
if (kDebugMode)
  ListTile(
    title: const Text('Developer: API host'),
    subtitle: const Text('Restart the app after changing'),
    onTap: () async {
      final controller = TextEditingController(
        text: await DevHost.resolve(),
      );

      if (!context.mounted) return;

      final host = await showDialog<String>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('API host'),
          content: TextField(controller: controller),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(
                context,
                controller.text.trim(),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      );

      if (host != null && host.isNotEmpty) {
        await DevHost.save(host);
      }
    },
  ),
```

If the new host only takes effect after restarting the application, that is perfectly fine. This is the simplest implementation.

In debug mode, the About screen should preferably display `await DevHost.resolve()` instead of `Env.host`. Otherwise, it will show the default host rather than the host the application is actually using.

### Verification (Record the Results in NOTES.md)

Run these commands:

```powershell
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid
flutter run --dart-define-from-file=env/local.json
```

For the first test, enable airplane mode on the emulator. The application should open with two users displayed and make no network requests.

For the second test, About should display `staging` and `example.invalid`, while the user list should display Offline.

Commit your changes:

```powershell
git add .
git commit -m "level 3: Env, dev host switch, run commands"
```

## 3. Level 4: Icon, Splash Screen, and App Name

Ready-made images are located in the `assets/` folder:

- 1024px icon without alpha
- Foreground image
- Splash screen image
- Android 12 splash image (1152px)

Copy them into `practice14\assets\`. If you want to use your own images, replace the existing files while keeping the same filenames.

Install the required packages:

```powershell
flutter pub add --dev flutter_launcher_icons flutter_native_splash
```

Add the following configuration to `pubspec.yaml` at the top level, not inside the `flutter:` section:

```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icon.png"
  remove_alpha_ios: true
  adaptive_icon_background: "#1E8881"
  adaptive_icon_foreground: "assets/icon_foreground.png"

flutter_native_splash:
  color: "#1E8881"
  image: assets/splash.png
  android_12:
    color: "#1E8881"
    image: assets/splash_android12.png
```

The configuration examples from the lecture may use different keys. If your lecture specifies different settings, follow those instructions but keep the provided images.

Then run:

```powershell
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

### Application Name

- `android\app\src\main\AndroidManifest.xml`: set `android:label="Users"`.
- `ios\Runner\Info.plist`: set `CFBundleDisplayName` to `Users`.

### INTERNET Permission

In `android\app\src\main\AndroidManifest.xml` (the main manifest, not the debug manifest), add the following line inside `<manifest>` and before `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

### Verification

On the emulator, check:

- The app icon and name are displayed correctly on the home screen.
- A cold start displays the splash screen instead of a white screen with the Flutter logo.

Then temporarily remove the INTERNET permission, build the release APK, and install it:

```powershell
flutter build apk --release
```

The application should immediately display the Offline state.

Restore the INTERNET permission and rebuild the application.

Commit your changes:

```powershell
git add .
git commit -m "level 4: icon, splash, app name, INTERNET"
```

## 4. Level 5: Release

### 1. Update the Version

In `pubspec.yaml`, set:

```yaml
version: 1.0.1+2
```

### 2. Build the Release APK

```powershell
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build apk --debug
```

Check the APK sizes in:

`build\app\outputs\flutter-apk\`

Compare:

- `app-arm64-v8a-release.apk`
- `app-debug.apk`

Record both sizes in `NOTES.md`.

### 3. Archive the Release

```powershell
mkdir releases\1.0.1+2
copy build\app\outputs\flutter-apk\app-arm64-v8a-release.apk releases\1.0.1+2\
xcopy build\symbols releases\1.0.1+2\symbols /E /I
```

### 4. Build the App Bundle Once

```powershell
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

### 5. Test on a Real Phone

Install `app-arm64-v8a-release.apk` directly from a file on your phone (transfer it using a messenger or USB cable).

Use mobile data during the test.

Verify the following items from `NOTES.md`:

- First launch.
- Launch in airplane mode.
- Take photo when camera permission is denied.
- Screen rotation.
- About screen.

Take a screenshot of the About screen and save it as:

`screenshot_about_release.png`

### 6. Create a GitHub Release

On your GitHub repository page:

1. Open **Releases**.
2. Select **Draft a new release**.
3. Create the tag `v1.0.1`.
4. Set the title to `v1.0.1 (2): Try it on your phone`.
5. Attach `app-arm64-v8a-release.apk`.

Take a screenshot of the release page and save it as:

`screenshot_release_page.png`

### 7. Add Both Screenshots to the Repository

Place both screenshots in the project repository.

### 8. Final Verification

Run:

```powershell
flutter analyze
dart format .
flutter test
git log --all --diff-filter=A --name-only | Select-String -Pattern "jks|key.properties"
```

The last command must return no results.

### 9. Update Documentation and Push

- Add all verification results to `NOTES.md`.
- Check the completed items in `README.md`.

Then run:

```powershell
git add .
git commit -m "level 5: release 1.0.1+2, notes, checklist"
git push
```

## Final File Transfer

Copy the following files and folders from this directory into your project:

- `NOTES.md`
- `README.md` (place it in the root of `practice14`; if a README already exists, copy only the commands and checklist sections from mine)
- `assets/`
