# The MockAPI backend (Final)

Project host: `6b1e2b577933f61bef1bdf41.mockapi.io`, no API prefix (`MOCK_PATH` = "").

## Resource `wishes` (exists) — ADD one field
| Field | Type |
|---|---|
| boardId | String |

Old records without `boardId` still work (it is nullable in `Wish.fromJson`).

## Resource `boards` (NEW)
Top-level resource (not nested under another one), first field `id`:

| Field | Type |
|---|---|
| id | Object ID |
| name | String |
| emoji | String |
| createdAt | String |
| description | String |

Number of records: **0**.

Check: `curl -s https://6b1e2b577933f61bef1bdf41.mockapi.io/boards` → `[]`.
