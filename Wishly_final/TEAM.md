# TEAM.md — Wishly (Final)

Pair: **Daryn** and **Zhaniya**. Split: **by feature** — each feature has exactly one owner (F1).

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/catalogue/` (+ infinite scroll, offline cache) | Daryn | Zhaniya |
| `lib/features/compare/` | Daryn | Zhaniya |
| `lib/features/deals/` | Daryn | Zhaniya |
| `lib/core/api/` (ApiClient, ApiException, 401 hook), `core/json_read.dart` | Daryn | Zhaniya |
| `lib/core/ui/`, `lib/main.dart`, `lib/app.dart`, `lib/core/env.dart` | Daryn | Zhaniya |
| release (keystore, versions, CHANGELOG, GitHub Releases) | Daryn | Zhaniya |
| `lib/features/wishlist/` (+ filter chips, offline view, 404) | Zhaniya | Daryn |
| `lib/features/boards/` | Zhaniya | Daryn |
| `lib/features/account/` (onboarding, login, AuthGate, settings, photo, About) | Zhaniya | Daryn |
| `lib/core/storage/` | Zhaniya | Daryn |
| docs (PROPOSAL, decisions, packages, backend, screenshots) | Zhaniya | Daryn |
| tests: each owner writes the tests of their own features | — | the other |

## Backend (F8)

| Resource | Service | Base URL |
|---|---|---|
| Catalogue (read-only) + login | dummyjson.com | `https://dummyjson.com` |
| Wishes (CRUD) | MockAPI.io | `https://6b1e2b577933f61bef1bdf41.mockapi.io/wishes` |
| Boards (CRUD) | MockAPI.io | `https://6b1e2b577933f61bef1bdf41.mockapi.io/boards` |

## Workflow
Branches `feature/<name>`, pull requests reviewed by the other person, commit messages that name the change.

## Contributions
```
$ git shortlog -sn
<paste on the day of the defence>
```

## Decisions
See [docs/decisions.md](docs/decisions.md) — 15 decisions, each with its owner and the rejected alternative.
