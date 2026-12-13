# How to set up the MockAPI backend (5 minutes)

1. Sign in at https://mockapi.io → **New project** → name `wishly`, API prefix `/api/v1`.
2. **New resource** → name `wishes`. Schema (delete the default fields except `id`):

| Field | Type |
|---|---|
| id | Object ID |
| productId | Number |
| title | String |
| price | Number |
| targetPrice | Number |
| priority | String |
| deadline | String |
| bought | Boolean |
| note | String |
| thumbnail | String |

   Set "number of items" to **0** (we create them from the app).
3. Copy the project URL, e.g. `https://6758ab12cd34ef.mockapi.io/api/v1/wishes`.
   The host is `6758ab12cd34ef.mockapi.io` → write it into `env/dev.json` and `env/prod.json` as `MOCK_HOST`
   and into TEAM.md.
4. Check in Postman: POST → 201, GET → 200, PUT → 200, DELETE → 200. Screenshots → `docs/postman/`.

MockAPI returns `id` as a String ("1"); `Wish.fromJson` accepts a number too.
