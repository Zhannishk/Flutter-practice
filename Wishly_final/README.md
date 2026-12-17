# Wishly — buy what you want at the price you want

**A student saves products from a catalogue with the price they are ready to pay, groups them into boards, and sees which ones have already reached that price.**

| Catalogue | Wishlist | Deals | Compare |
|---|---|---|---|
| ![](docs/screenshots/catalogue.png) | ![](docs/screenshots/wishlist.png) | ![](docs/screenshots/deals.png) | ![](docs/screenshots/compare.png) |

Screen recording of the main flow: `docs/main_flow.mp4` · About on the release build: `docs/screenshot_about_release.png`

## Run and build

```bash
flutter pub get

# the exam machine: no network, deterministic fakes on every screen (F11)
flutter run --dart-define=USE_FAKES=true

# development against dummyjson.com + MockAPI.io
flutter run --dart-define-from-file=env/dev.json

# tests (offline)
flutter test

# release (F16)
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols/1.1.0+3 --dart-define-from-file=env/prod.json
```
Demo login: `emilys` / `emilyspass`.

## Architecture (five lines)
1. `core/api/ApiClient` is the only HTTP code: timeout, status → sealed `ApiException`, Bearer token, and every 401 → `onUnauthorized`.
2. Six features under `lib/features/` (catalogue, compare, deals, wishlist, boards, account), each with models / data / state / screens / widgets.
3. Every repository is an interface with an `Http…`/`File…` and a `Fake…`; Deals is composed from the wishlist and catalogue repositories.
4. One `ChangeNotifier` per feature; screens `watch` in build, `read` in callbacks, `select` for badges and the theme; `ListStateView` draws the four states.
5. `main.dart` is the composition root (`USE_FAKES`), `AuthGate` above every screen turns a sign-out or a 401 into the login screen.

## Quality
- Tests: **92**, offline (`flutter test`) — a widget test per feature and one for the auth gate.
- `flutter analyze` → `No issues found!` · `dart format .` → no changes · `./tool/check_layers.sh` → empty.

## Team

| | Daryn | Zhaniya |
|---|---|---|
| Features | catalogue, compare, deals | wishlist, boards, account |
| Shared | core/api, core/ui, release | core/storage, docs |

Details: [TEAM.md](TEAM.md) · Decisions: [docs/decisions.md](docs/decisions.md) · Proposal: [PROPOSAL.md](PROPOSAL.md)

## Pre-release checklist (v1.1.0)
- [ ] 1. `flutter analyze` — 0 issues
- [ ] 2. `dart format .` — no diff
- [ ] 3. `flutter test` — all green
- [ ] 4. `./tool/check_layers.sh` prints nothing
- [ ] 5. `applicationId` = `kz.daryn.wishlist`
- [ ] 6. version bumped to 1.1.0+3 — About shows `1.1.0 (3)`
- [ ] 7. signed with our keystore — `docs/keytool.txt`
- [ ] 8. `key.properties`, `*.jks` never in git
- [ ] 9. built with `env/prod.json`; About shows `release · prod`
- [ ] 10. only INTERNET and CAMERA; iOS usage strings
- [ ] 11. own adaptive icon, Android 12 splash, name "Wishly"
- [ ] 12. `--obfuscate --split-debug-info`, symbols archived for 1.1.0+3
- [ ] 13. installed from the APK on a phone; `docs/screenshot_about_release.png`
- [ ] 14. GitHub Release v1.1.0 with the arm64 APK and the CHANGELOG entry
