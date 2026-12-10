# Travel planner - Lab 2: a production-ready REST API client

A real API → a repository that owns the wire → four states on every screen → storage that survives → tests, layers, a signed release.

Catalogue: **REST Countries** (restcountries.com, public, read-only). Collection: **trips** on a CRUD mock service (MockAPI.io, Beeceptor, or Mockoon). Team and backend: see `TEAM.md`.

## Run

```sh
flutter pub get
flutter run --dart-define-from-file=env/dev.json     # real backend (set COLLECTION_HOST first)
flutter run --dart-define=USE_FAKES=true              # whole app on fakes, no network (defence mode)
flutter test
flutter analyze
dart format --set-exit-if-changed .
tool/check_layers.sh                                  # prints nothing when the layers are clean
```

## Architecture in five lines

- `core/api`: one `ApiClient` (https only, 10 s timeout, bearer header, error mapping) and a sealed `ApiException`.
- `features/<name>`: model → `*Repository` (abstract, with `Http…` and `Fake…`) → `ChangeNotifier` → screens.
- `shared/`: the four list states (`ListState`) and one view widget (`ListStateView`) that shows them.
- `core/storage`: `TokenStore` (secure in release, in-memory with fakes). Only the auth code writes it.
- `main.dart` is the composition root: the only place that chooses real or fake implementations.

## Status

Written as source; not yet compiled or run. Fill these in after `flutter analyze` and `flutter test`:

- Analyzer result: TBD (expected: 0 issues)
- Test count: TBD (written so far: 29 across 7 files, all offline)
- `dart format`: TBD

Not built yet (see the gaps below): offline cache, profile photo, Settings/About, dark mode, the release APK, GitHub Releases, the pre-release checklist.

## Decisions

Eight to twelve sentences, each with the owner's name after it. TBD.

## Pre-release checklist

Fourteen boxes, each ticked with its proof. TBD (R44).
