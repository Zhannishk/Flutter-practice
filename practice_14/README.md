# Users — Practice 14: Ship It

The users app from Practices 11–13, now with an identity, a signing key that never
enters the repository, build-time environments, its own icon and splash, an About screen,
and a signed release APK.

**Try it on your phone:** download `app-arm64-v8a-release.apk` from the
[GitHub Release v1.0.1](../../releases) and open it on any modern Android phone.

| | |
|---|---|
| applicationId | `kz.zhaniya.users` |
| version | `1.0.1+2` (pubspec.yaml is the only place it lives) |
| signing | upload key `~/upload-keystore.jks`, alias `upload`, via gitignored `android/key.properties` |
| environments | `lib/core/env.dart` + `env/local.json`, `env/prod.json` |

## Run and build: four ways

```bash
flutter pub get

# 1. defaults: ENV=local, public host, real network
flutter run

# 2. no network at all: two fake users (defence / exam machine)
flutter run --dart-define=USE_FAKES=true

# 3. the local environment from a file
flutter run --dart-define-from-file=env/local.json

# 4. the production release
flutter build apk --release --dart-define-from-file=env/prod.json
```

The release I ship (one APK per CPU, obfuscated, symbols kept aside):

```bash
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Signing setup for a fresh clone: copy `android/key.properties.example` to
`android/key.properties` and point it at your own keystore. The real file is gitignored.

## Pre-release checklist: the fourteen boxes (Lecture 14)

**Identity and version**

- [x] applicationId / bundle id is final, reverse-domain: `kz.zhaniya.users` (`android/app/build.gradle.kts`, `project.pbxproj`)
- [x] version: name bumped if users should notice; +N bumped always: `1.0.0+1` → `1.0.1+2` (`pubspec.yaml`)
- [x] app name and icon are yours, not "lab2" and the Flutter logo: "Users" + `assets/icon/icon.png` (`AndroidManifest.xml`, `Info.plist`)
- [x] splash configured for Android 12+: `flutter_native_splash` → `android_12:` block, `splash12.png`

**Code and config**

- [x] flutter analyze: 0; dart format: clean; flutter test: green: `./setup.sh` (output below)
- [x] no print(); logs gated by kDebugMode: `grep -rn "print(" lib/` → empty; `ApiClient._send`
- [x] no secrets in code or repo; env file gitignored: `.gitignore`; `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` → empty
- [x] permissions: only what you use; iOS usage strings written: INTERNET + CAMERA; `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`
- [x] https only; timeout on every request: `Uri.https` + `.timeout(10 s)` in `ApiClient`

**Build and test**

- [x] release build with the production --dart-define: `--dart-define-from-file=env/prod.json`
- [x] --obfuscate + --split-debug-info; symbols archived with the build: `releases/1.0.1+2/symbols/`
- [ ] installed from the APK on a real phone, on mobile data: **no Android phone yet**. Installed from the APK file on an Android emulator (`screenshot_about_release.png`); mobile data not tested
- [x] first launch, offline launch, a denied permission, rotate: done on the emulator from the release APK
- [x] About screen shows the right version and host: `screenshot_about_release.png` → `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com`

GitHub Release page: `screenshot_release_page.png`.

## Quality

```
$ ./setup.sh
⟨paste the real output: analyze "No issues found!", format "0 changed", tests "All tests passed!"⟩

$ ./tool/check_layers.sh
$

$ grep -rn fromEnvironment lib/
lib/core/env.dart: ...   (only this file)
```

## Structure (new in Practice 14)

```
lib/core/env.dart                       the only file that reads --dart-define
lib/features/settings/about_screen.dart version, mode, env, host, licences
lib/features/settings/settings_screen.dart  About tile + debug-only "Developer: API host"
env/local.json  env/prod.json           one file per environment
assets/icon/                            icon, adaptive foreground, splash, Android 12 splash
android/key.properties.example          format only, no secrets
test/core/env_test.dart                 the defaults of a plain `flutter run`
```
