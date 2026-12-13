# Practice 14 — Ship It · Notes

> Lines marked **⟨paste⟩** must be replaced with the real output from my machine.

## Level 1 · Identity and version

`applicationId = "kz.zhaniya.users"` (and `namespace`, and the iOS bundle id). Reverse-domain,
lower case, mine, never `com.example`. `MainActivity.kt` moved from
`kotlin/com/example/users_api/` to `kotlin/kz/zhaniya/users/` with `package kz.zhaniya.users`;
otherwise `.MainActivity` in the manifest resolves to a class that does not exist and the app
crashes on launch.

### `version: 1.0.1+2` — what each half is for

| Part | Name | Android | iOS | Who reads it | When it changes |
|---|---|---|---|---|---|
| `1.0.1` | version name | `versionName` | `CFBundleShortVersionString` | **people**: the store page, support, the About screen | when users should notice: `MAJOR.minor.patch` (1.0.2 fix, 1.1.0 feature, 2.0.0 new app) |
| `+2` | build number | `versionCode` | `CFBundleVersion` | **the store** (and Android when deciding "is this newer?") | **on every upload, always up.** The store refuses a build number that is not greater than the last one |

Both are read from `pubspec.yaml` through `flutter.versionName` / `flutter.versionCode` in
`build.gradle.kts`, so there is exactly one file to edit.

### The experiment

- `1.0.0+1` → About: `Version 1.0.0 (1) · debug · local · jsonplaceholder.typicode.com`.
- `1.0.1+2`, rebuild → `Version 1.0.1 (2)`. One file edited.
- Hard-coded `versionCode = 1` in Gradle + pubspec `+3` → About still says **(1)**: the Gradle
  value wins and pubspec is ignored. That is the "third upload rejected" bug from slide 24.
  Put `flutter.versionCode` back.

## Level 2 · A key you never commit

- `.gitignore` got `*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json`
  **in a commit before the key existed**.
- Key: `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
  — in my home folder, outside the repository.
- **Backup:** ⟨paste: where, e.g. "copy in my personal Google Drive, folder Keys/" — never the password⟩.
- `android/key.properties` (gitignored) points to it; `android/key.properties.example` shows the
  format with no secrets. `build.gradle.kts` loads it into `keystoreProperties`,
  `signingConfigs { create("release") {…} }`, `release { signingConfig = signingConfigs.getByName("release"); isMinifyEnabled = true }`.

Proof that the release APK is signed with my key, not "Android Debug":

```
$ keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk
⟨paste: the Owner: CN=Zhaniya ..., O=... lines and the SHA-256 fingerprint⟩
```

`git status` shows neither `android/key.properties` nor the `.jks` — they are ignored.

### What if I had committed the key and the applicationId?

The key proves "this build comes from the same author". Anyone with my `.jks`, its passwords
and `kz.zhaniya.users` could build an APK with **their own code** that Android accepts as an
**update** of my app: installed over mine, with my users' data and permissions.

**Play App Signing** changes that: Google keeps the real app-signing key, and mine is only the
*upload* key. If it leaks or is lost I ask Play Console for an upload-key reset, make a new
keystore and continue; users notice nothing. Without it a published app's key cannot be
changed, and the honest fix is a new applicationId, which means a new app with zero users.

Deleting the file in a new commit is not enough: it stays in history. The two commands that
scrub it:

```bash
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all        # then everyone re-clones; the old key is burned anyway
```

Check that nothing was ever committed (prints nothing):

```bash
git log --all --diff-filter=A --name-only | grep -e jks -e key.properties
```

## Level 3 · One codebase, three environments

`lib/core/env.dart` is the only file that calls `fromEnvironment`
(`grep -rn fromEnvironment lib/` → only `env.dart`). `main.dart` picks the repository with
`Env.useFakes`; `ApiClient` gets `host: Env.host`. No `if (isProd)` anywhere.

Both env files use the public `jsonplaceholder.typicode.com` (I have no local server); they
differ in `ENV`: `local` vs `prod`.

### Why the developer host switch cannot use `fromEnvironment`

`String.fromEnvironment` is a **compile-time const**: the value is baked into the binary when
`flutter build` runs and cannot change while the app runs. A tester picking a host in Settings
is a **runtime** choice, so it has to be a variable stored somewhere on the phone
(`shared_preferences`, key `devApiHost`), read in `main.dart` and passed to `ApiClient`
(applied on the next start).

### Why it must never be visible in a release build

Anyone who installs the APK could point the app at any server, including their own, and
"test" it against fake data or capture requests. `shared_preferences` is a plain file on the
phone, so it is not a place for a security decision either. That is why the tile is wrapped in
`if (kDebugMode)`, and `main.dart` reads the stored override only when `kDebugMode`:
`kDebugMode` is a const `false` in release, so the compiler drops both.

### What I saw

- `flutter run --dart-define=USE_FAKES=true`, airplane mode on: two users (Leanne Graham,
  Ervin Howell); About shows the host and `local · fakes`. No network was touched.
- `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid`: About shows `staging`
  and `example.invalid`; the list shows the offline view (*No connection*, or the cached list
  with the offline banner if a cache exists), because that host does not exist.
- Release built from `env/prod.json`: About says `prod`.
- **Break it on purpose:** a release built **without** the env file says `local` in About.
  Here it still loads, because my default host is public. If the default were `10.0.2.2:8080`
  (the emulator's name for the laptop), a phone would get an empty/offline list, and About
  would show `10.0.2.2:8080` in one line: question 6 of the lecture. Reproduced with
  `--dart-define=API_HOST=10.0.2.2:8080` on the release APK: offline view, About shows the host.

## Level 4 · Icon, splash, name

- Icon: `assets/icon/icon.png` (1024², no alpha; a contact card on teal), adaptive foreground `foreground.png` on
  `#00897B`; splash `splash.png` on `#F2FAF9`; Android 12 `splash12.png` (1152², icon inside a
  768 circle). Generated with `flutter_launcher_icons` and `flutter_native_splash`; the
  generated platform files are committed.
- Name: `android:label="Users"`, `CFBundleDisplayName = Users`.
- `INTERNET` is declared in the **main** `AndroidManifest.xml`. Experiment: removed it → release
  APK → *No connection* instantly and forever (debug still worked, because the debug manifest
  adds INTERNET by itself). Put back, rebuilt, works.

## Level 5 · The release

```bash
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

| Build | Size |
|---|---|
| `flutter build apk --debug` (`app-debug.apk`) | ⟨paste⟩ MB |
| `app-arm64-v8a-release.apk` | ⟨paste⟩ MB |

The debug APK carries the Dart VM, the JIT compiler and the debugger for every ABI. The release
APK has AOT native code for one ABI, tree-shaken icons and nothing else.

Archived together, outside git (`releases/` is gitignored): `releases/1.0.1+2/app-arm64-v8a-release.apk`
and `releases/1.0.1+2/symbols/`. Symbols are per build: a different build gets a different map.

### A crash log without symbols

```
#00 abs 0000007a3f2c1e4c _kDartIsolateSnapshotInstructions+0x1a2b4c
#01 abs 0000007a3f2c0d10 _kDartIsolateSnapshotInstructions+0x1a1a10
```

Only addresses: `--obfuscate` renamed every class and method, and the mapping went to
`--split-debug-info`, not into the APK. To turn it back into file names and lines:

```bash
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

Obfuscation is a speed bump, not encryption: a string in Dart code is still findable.

### App Bundle

`flutter build appbundle --release --dart-define-from-file=env/prod.json` →
`build/app/outputs/bundle/release/app-release.aab` (⟨paste⟩ MB). It is what Google Play takes;
it is **not** an APK and cannot be installed on a phone directly. Play builds a per-device APK
from it.

### Install test

I have no Android phone, so the APK was installed **from the file** (dragged onto the emulator,
not run from the IDE) on an Android emulator: first launch, airplane-mode launch (the offline
list from Practice 12), Take photo with the camera permission denied, rotation, and About:
`1.0.1 (2) · release · prod · jsonplaceholder.typicode.com` → `screenshot_about_release.png`.
"Mobile data" could not be tested on the emulator: it uses the laptop's network.
