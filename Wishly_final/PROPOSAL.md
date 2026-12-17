# PROPOSAL — Wishly (Final project)

## The user and the sentence
A student who wants something but not at today's price: **Wishly lets them save products from a catalogue with the price they are ready to pay, group them into boards, and shows which ones have already reached that price.**

## Features (each a folder under `lib/features/`, one owner)
| Feature | What it does | Owner |
|---|---|---|
| `catalogue` | search, category filter, infinite scroll, product detail, offline cache | Daryn |
| `compare` | up to three products side by side (table ≥ 600 px, cards below) | Daryn |
| `deals` | every wish joined with today's catalogue price: ready to buy / still to go | Daryn |
| `wishlist` | CRUD of wishes, status filter chips, offline view, form | Zhaniya |
| `boards` | CRUD of boards (Birthday, Dorm…), wishes per board | Zhaniya |
| `account` | onboarding, login (real JWT), auth gate, settings, photo, About | Zhaniya |

## Screens (12)
onboarding · login · catalogue (4 states, stale banner, infinite scroll) · product detail (404 view) · compare · wishlist (4 states, filter, offline banner) · wish form · deals (4 states) · boards (4 states) · board detail · settings · about

## Data
- **Catalogue (public, read-only):** dummyjson.com — `/products?limit=&skip=`, `/products/search?q=`, `/products/category/{slug}`, `/products/{id}`, `/auth/login` (JWT).
  `Product` has the nested `Dimensions` and a list of `Review`; `brand`, `warrantyInformation` … are nullable.
- **Collection (CRUD):** MockAPI.io, two resources:
  `Wish(id, productId, title, price, targetPrice, priority, deadline, bought, note?, thumbnail?, boardId?)`,
  `Board(id, name, emoji, createdAt, description?)`.

## Storage and device
token → secure storage · dark mode, default filter, photo path, onboarding flag → shared_preferences · catalogue cache, compare list, photo → files in the documents directory · **camera** for the profile photo.

## Split
Daryn: catalogue + compare + deals + `core/api` + release. Zhaniya: wishlist + boards + account + `core/storage` + docs.
Each demos their own features.

## Risks
1. **The exam room has no network** → everything runs with `--dart-define=USE_FAKES=true`; the fakes are deterministic and cover every screen.
2. **MockAPI free plan limits / downtime** → create the same two resources on another hosted mock (Beeceptor / a Postman mock) and change only `MOCK_HOST` in `env/*.json` — no Dart code changes.
