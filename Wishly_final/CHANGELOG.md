# Changelog

## 1.1.0+3 — Final
### Added
- **Deals** (new feature): every wish joined with today's catalogue price — ready to buy, cheaper since saved, still to go.
- **Compare** (new feature): up to three products side by side; a table from 600 px, cards on phones; kept offline.
- **Boards** (new feature): group wishes into boards (MockAPI resource `boards`), wishes per board, board picker in the wish form.
- Onboarding on the first launch.
- Infinite scroll in the catalogue (dummyjson `limit` / `skip` / `total`).
- Status filter chips in the wishlist; the empty state offers the action that fits.
### Changed
- Any 401 now signs the user out and opens the login screen ("Session expired").
- Offline with a loaded wishlist or boards: the list stays with a banner instead of an error page.
- 404 shows "It's gone" with Go back (product detail, wish form, board detail).
- Sign out asks for confirmation; the catalogue chips and grid grow with the system font.

## 1.0.1+2 — Lab 2
- Stale banner shows how old the cached catalogue is.
- A double tap on Save sends one request.

## 1.0.0+1 — Lab 2
- Catalogue, product detail, wishlist CRUD on MockAPI, sign-in, settings, photo, offline cache, signed release.
