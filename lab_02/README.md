# Wishly — a shopping planner (Lab 2 · REST API client)

Browse products from **dummyjson.com**, save the ones you want into **your own wishlist**
(target price, priority, buy-before date, notes) stored on a **MockAPI.io** backend with full CRUD.
Sign-in is a real JWT from `dummyjson.com/auth/login` (demo account `emilys` / `emilyspass`).

| Catalogue | My wishlist |
|---|---|
| ![catalogue](docs/screenshots/catalogue.png) | ![wishlist](docs/screenshots/wishlist.png) |

## Run

```bash
flutter pub get
dart run flutter_launcher_icons && dart run flutter_native_splash:create   # once

# development, against the real APIs
flutter run --dart-define-from-file=env/dev.json

# the defence: no network at all, Fake… repositories
flutter run --dart-define=USE_FAKES=true

# tests (offline, < 10 s)
flutter test

# release (R43)
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols/1.0.1+2 --dart-define-from-file=env/prod.json
```

## Architecture (five lines)

1. `lib/core/api/ApiClient` is the only HTTP code: timeout, status → sealed `ApiException`, JSON decode, Bearer token.
2. Each resource has an `abstract interface class` repository with an `Http…` and a `Fake…` implementation.
3. One `ChangeNotifier` per feature (`CatalogueNotifier`, `WishlistNotifier`, `AuthNotifier`, `SettingsNotifier`) owns loading / error / items.
4. Screens `watch` in build, `read` in callbacks, `select` for the badge and the theme; `ListStateView` draws the four states.
5. `main.dart` is the composition root: it alone picks `Http…` or `Fake…` (`USE_FAKES`) and reads settings before `runApp`.

```
lib/
  main.dart  app.dart
  core/      api/  storage/  ui/  env.dart  json_read.dart
  features/  catalogue/  wishlist/  account/      (models / data / state / screens / widgets)
test/        mirrors lib/  + fakes/ fixtures/
```

## Quality

- Tests: **51** (`flutter test`), all offline.
- `flutter analyze` → paste output here: `No issues found!`
- `dart format .` → paste output here: `Formatted N files (0 changed)`
- `./tool/check_layers.sh` → prints nothing.

## Team

| | Daryn | Zhaniya |
|---|---|---|
| Feature | catalogue | wishlist, account |
| Shared area | core/api, release | core/storage, docs |

Full table: [TEAM.md](TEAM.md).

## Decisions

1. We chose dummyjson.com for the catalogue because it has nested objects, its own search and a real login with a JWT. — Daryn
2. `ApiClient` is one class with one instance per host, so the Bearer header is added in exactly one place. — Daryn
3. The token is stored by `ApiClient.signIn()` and is never returned to a repository or a screen. — Zhaniya
4. `ApiException` is sealed, so adding a status (e.g. 429) breaks the build until every screen handles it. — Daryn
5. Every JSON field is read with `json.read<T>()`, so a broken field is reported with its name. — Daryn
6. The wishlist lives on MockAPI.io because the same https URL works for both of us and on a real phone. — Zhaniya
7. A product cannot be added to the wishlist twice; the notifier refuses with a 409 and a test proves it. — Zhaniya
8. A second tap on Save gets the same in-flight Future, so exactly one POST reaches the server. — Zhaniya
9. A deleted row disappears only after the server confirms it; the list never shows a local guess. — Zhaniya
10. The catalogue cache is a file in the documents directory with its save time, never in the temp directory. — Daryn

## Pre-release checklist (R44)

- [ ] 1. `flutter analyze` — 0 issues (output above)
- [ ] 2. `dart format .` — no diff
- [ ] 3. `flutter test` — all green
- [ ] 4. `./tool/check_layers.sh` prints nothing
- [ ] 5. `applicationId` = `kz.daryn.wishlist` (android/app/build.gradle.kts)
- [ ] 6. `version:` bumped (1.0.1+2) — About shows `1.0.1 (2)`
- [ ] 7. Release signed with our keystore — `docs/keytool.txt`
- [ ] 8. `key.properties` and `*.jks` ignored and never in history (`git log --all -- '*.jks'` empty)
- [ ] 9. `env/prod.json` used for the release; About shows `release · prod`
- [ ] 10. Only INTERNET and CAMERA permissions; iOS usage strings present
- [ ] 11. Own adaptive icon, Android 12 splash, app name "Wishly"
- [ ] 12. Built with `--obfuscate --split-debug-info`, symbols archived for 1.0.1+2
- [ ] 13. APK installed from the file and opened (emulator allowed by the instructor)
- [ ] 14. GitHub Release v1.0.1 with the arm64 APK and the CHANGELOG entry
