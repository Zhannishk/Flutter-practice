# Decisions (F14)

| # | Decision | Owner | Rejected alternative (and why) |
|---|---|---|---|
| 1 | Catalogue = dummyjson.com | Daryn | REST Countries — no login, no paging, no price to track |
| 2 | One `ApiClient` class, one instance per host | Daryn | one client with full URLs — the Bearer header and the 401 hook would live in two places |
| 3 | `ApiClient.onUnauthorized` → `AuthNotifier.sessionExpired` → `AuthGate` opens login | Daryn | every screen catching 401 and navigating — easy to forget one screen |
| 4 | Infinite scroll with the API's `limit` + `skip` and its `total` | Daryn | "Load more" button — one more tap for nothing; fetching all — not allowed (F4) |
| 5 | Only the first page goes to the offline cache | Daryn | caching every page — the file grows without limit, stale pages mix |
| 6 | The deals join lives in `Deal.join` (model), the loading in `JoinedDealsRepository` | Daryn | joining in the screen's build — untestable, recalculated on every frame |
| 7 | A product missing from the catalogue → that deal shows "price unavailable" | Daryn | failing the whole Deals screen because of one deleted product |
| 8 | Compare keeps whole products in a JSON file | Daryn | ids in shared_preferences — would need the network to show anything after a restart |
| 9 | Compare: table ≥ 600 px, cards below | Daryn | horizontal scroll of a table on a phone — unreadable |
| 10 | Boards are a second MockAPI resource; a wish keeps `boardId` | Zhaniya | a list of wish ids inside the board — two writes for every move |
| 11 | Deleting a board keeps its wishes (they show under "No board") | Zhaniya | cascade delete — loses the user's wishes by surprise |
| 12 | Offline with a loaded list → list + banner, not a full error page (F9) | Zhaniya | clearing the list on error — the user loses what they were looking at |
| 13 | 404 on edit → "It's gone", the wish leaves the list | Zhaniya | showing a generic error and keeping a ghost row |
| 14 | Filter by status is a getter on `WishlistNotifier` over a copy | Zhaniya | filtering by a second request — MockAPI cannot filter by a derived status |
| 15 | Onboarding flag in shared_preferences, read before `runApp` | Zhaniya | secure storage — not a secret; a file — overkill for one bool |
