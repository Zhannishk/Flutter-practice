# TEAM.md

Written with the pair, not by one person. Fill in the names and the owner of each row before the defence.

## Owners (R1)

| Area | Owner | Reviewer |
|---|---|---|
| core/api, core/storage, core/env | TBD | TBD |
| features/catalogue (model, repository, notifier, screens) | TBD | TBD |
| features/trips (model, repository, notifier, screens) | TBD | TBD |
| features/auth + login screen | TBD | TBD |
| shared/ (list state, error copy) | TBD | TBD |
| tests (test/) | TBD | TBD |
| release (signing, CHANGELOG, GitHub Releases) | TBD | TBD |

Each person owns at least one feature end to end and one shared area.

## Backend (R8)

- Collection backend: TBD (MockAPI.io, Beeceptor, or Mockoon). Write the chosen service here.
- Base URL: `REPLACE-WITH-YOUR-MOCK-HOST.mockapi.io` in `env/dev.json` and `env/prod.json`. Set the real host there.
- Catalogue: restcountries.com (public, read-only).
- Postman screenshots of both APIs go in `docs/` (not yet added).

## Workflow

- Branches: `feature/<name>`.
- Pull requests, reviewed by the other person. Nothing merges to `main` unreviewed (R2).
- Commit messages name the change, e.g. "add offline cache for trips". Not "fix" or "wip" (R3).

## Contributions (R3)

Paste the output of `git shortlog -sn` on the day of the defence. Neither name below 35 %.

```
TBD
```

## Decisions

One line each, with the owner's name. A decision with no owner is one nobody can defend.

1. TBD - owner: TBD
2. TBD - owner: TBD
3. TBD - owner: TBD
