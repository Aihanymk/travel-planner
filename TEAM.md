# TEAM

> This Lab 2 is done **individually**: the instructor allowed it.
> With no second person, R2 (review by the partner) and R3 (35 % each) cannot apply as written; the workflow below keeps the same discipline.

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `lib/core/api`, `lib/core/storage`, `lib/core/widgets` | Aihanym Kinayatova | self-review in the PR |
| `lib/features/catalogue` (+ tests) | Aihanym Kinayatova | self-review in the PR |
| `lib/features/trips` (+ tests) | Aihanym Kinayatova | self-review in the PR |
| `lib/features/auth`, `lib/features/settings`, `lib/features/home` | Aihanym Kinayatova | self-review in the PR |
| release (signing, env, icon, GitHub Releases) | Aihanym Kinayatova | — |

## Workflow

- The base app was built on `main` in small commits, each checked with analyze, tests and `tool/check_layers.sh`.
- The change after v1.0.0 (pool task 6, end date after start date) went through a branch, `end-after-start`, and a pull request (#1). I reviewed the diff there before merging.
- Commit messages name the change ("decode JSON as UTF-8 bytes…"), never "fix", "wip", "final".

## Backend

- **Catalogue:** REST Countries v5, `https://api.restcountries.com/countries/v5` (free API key, passed as `COUNTRIES_KEY`).
- **Collection:** MockAPI.io, resource `trips`, base URL `https://6b182674130972d84bdd0e87.mockapi.io/api/v1/trips` (`TRIPS_HOST`, `TRIPS_PATH`).
- **Sign-in:** dummyjson.com `/auth/login`.
- Postman screenshots of both APIs: `docs/postman-countries.png`, `docs/postman-trips.png`.

## Contributions

```
$ git shortlog -sn
    29  Aihanym Kinayatova
     1  Aihanymk
```

"Aihanymk" is the merge commit of PR #1, made in the GitHub web interface, which signs with the GitHub account name. All of it is my work.

```

```

## Decisions

1. Repositories behind interfaces with Http and Fake implementations; only main.dart chooses. — Aihanym
2. ApiClient takes http.Client through its constructor, for MockClient tests. — Aihanym
3. Typed JSON reads that name the broken field; the repository maps them to BadResponseException. — Aihanym
4. The REST Countries key goes in the query; the user token is not sent to that host. — Aihanym
5. Search through the API's `q`, debounced; stale answers ignored by a request counter. — Aihanym
6. The trips list reflects the server's answers only. — Aihanym
7. Settings read before runApp. — Aihanym
8. Country cache in the documents directory. — Aihanym
