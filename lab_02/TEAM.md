# TEAM.md — Wishly (Lab 2)

Pair: **Daryn** and **Zhaniya**. Split: **by feature** (option A of the lab).

## Owners (R1)

| Area | Owner | Reviewer |
|---|---|---|
| `lib/core/api/` (ApiClient, ApiException, json_read) | Daryn | Zhaniya |
| `lib/core/ui/` (four-state views, routes, BusyButton) | Daryn | Zhaniya |
| `lib/features/catalogue/` (model, repository, cache, notifier, screens) | Daryn | Zhaniya |
| `lib/core/storage/` (TokenStore, SecureStore) | Zhaniya | Daryn |
| `lib/features/wishlist/` (model, repository, notifier, list, form) | Zhaniya | Daryn |
| `lib/features/account/` (login, settings, photo, About) | Zhaniya | Daryn |
| `lib/main.dart`, `lib/app.dart`, `lib/core/env.dart` | Daryn | Zhaniya |
| `test/core/`, `test/features/catalogue/` | Daryn | Zhaniya |
| `test/features/wishlist/`, `test/features/account/` | Zhaniya | Daryn |
| release (signing, version, CHANGELOG, GitHub Releases) | Daryn | Zhaniya |
| docs (packages.md, trace.md, Postman screenshots) | Zhaniya | Daryn |

Daryn owns the **catalogue** feature end to end + the shared `core/api`.
Zhaniya owns the **wishlist** feature end to end + the shared `core/storage`.

## Backend (R8)

| Resource | Service | Base URL |
|---|---|---|
| Catalogue (read-only) | dummyjson.com (public API) | `https://dummyjson.com/products` |
| Sign-in (real JWT) | dummyjson.com | `POST https://dummyjson.com/auth/login` |
| Wishlist (full CRUD) | **MockAPI.io** | `https://<PROJECT>.mockapi.io/api/v1/wishes` |

The MockAPI host is a `--dart-define` (`MOCK_HOST` in `env/dev.json` / `env/prod.json`), never an edited Dart file.
Postman screenshots of both APIs: `docs/postman/`.

## Workflow (R2)

- Branches `feature/<name>`: `feature/core-api`, `feature/catalogue`, `feature/wishlist`, `feature/account`, `feature/release`.
- Every change reaches `main` through a pull request reviewed by the other person (at least one comment per PR that changed something).
- Commit messages name the change: `add offline cache for products`, never `fix` / `wip` / `final` (R3).

## Contributions (R3)

Paste on the day of the defence:

```
$ git shortlog -sn
<paste here>
```

## Decisions

1. Catalogue = dummyjson.com because it has nested objects, its own search (`/products/search?q=`) and a real `/auth/login` with a JWT. — Daryn
2. One `ApiClient` class, one instance per host (dummyjson, MockAPI); both read the token from `SecureStore`. — Daryn
3. The token never leaves `ApiClient`: `signIn()` stores it and returns the rest of the answer. — Zhaniya
4. `ApiException` is `sealed`, 6 subclasses; every screen `switch`es on it with no `default`. — Daryn
5. JSON fields are read through `json.read<T>('field')` so a wrong type names the field (R15). — Daryn
6. Wishlist backend = MockAPI.io: an https URL that works from the emulator and a phone with no setup. — Zhaniya
7. A product cannot be added twice: `WishlistNotifier.create` refuses with `RequestException(409)`. — Zhaniya
8. A double tap on Save returns the same in-flight Future → one POST. — Zhaniya
9. A deleted row leaves the list only after the server answers OK; 404 on delete counts as "already gone". — Zhaniya
10. The offline cache is a JSON file in the documents directory with its own `savedAt`, so the banner can say "saved 2 h ago". — Daryn
