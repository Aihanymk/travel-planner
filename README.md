# Travel Planner — a Flutter REST client

Browse every country from REST Countries and plan your own trips (dates, budget, notes, rating, status) on a CRUD backend. It works offline, keeps you signed in, and ships as a signed Android release.

| ![catalogue](docs/catalogue.png) | ![offline](docs/offline.png) |
|---|---|

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true   # no network needed
flutter run --dart-define-from-file=env/prod.json --dart-define-from-file=env/keys.local.json
```

`env/keys.local.json` holds the REST Countries API key and is gitignored. Copy `env/keys.example.json` and put your key in it. Sign-in uses dummyjson.com (test user `emilys` / `emilyspass`); in fakes mode, any username with the password `password` works.

Release APK (arm64): see **Releases** → v1.0.1, which installs on any Android phone.

## Architecture (five lines)

- `features/<name>/` — screen, ChangeNotifier, repository, per feature (catalogue, trips, auth, settings, home)
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException (6 subclasses), typed JSON reads that name the broken field
- repositories behind interfaces; `Http…` and `Fake…` for each; fakes for tests and `USE_FAKES`
- storage: shared_preferences (settings), secure storage (token), file cache in the documents directory (countries)
- `flutter test`: 37 tests — models, error mapping, repositories with MockClient, stale answers, two widget tests

## Team

| Area | Owner | Reviewer |
|---|---|---|
| `features/catalogue` + `core/api` | Aihanym Kinayatova | — |
| `features/trips` (CRUD, form) | Aihanym Kinayatova | — |
| `features/auth` + `core/storage` | Aihanym Kinayatova | — |
| `features/settings`, release | Aihanym Kinayatova | — |

Done individually; see TEAM.md.

## Decisions

1. Every repository is an interface with an `Http…` and a `Fake…` implementation, and only `main.dart` chooses between them, so the defence machine runs the whole app with `USE_FAKES=true` and no network. (Aihanym)
2. `ApiClient` takes an `http.Client` in its constructor, so the tests drive it with a `MockClient` for 401, 404, 500, a dropped socket and a server that never answers. (Aihanym)
3. JSON is read through `json.field<T>()`, `number()` and `date()`, which throw `JsonFieldException` with the field name; the repository turns that into `BadResponseException('trips.budget: …')`, so a broken server names the resource and the field. (Aihanym)
4. Numbers are read as `num` and converted, because MockAPI sends `2500` for a budget the app stores as `double`. (Aihanym)
5. The REST Countries key is sent as `?api-key=` and our user token is not sent there (`sendToken: false`): their API uses the Authorization header for its own key. (Aihanym)
6. Search goes through the API's own `q` parameter, debounced by 400 ms; each request gets a number, and an answer older than the newest request is ignored. (Aihanym)
7. The trips list shows the server's answer, not a local guess: a created trip is added with the id the server returned, and a deleted one disappears only after the server said yes. (Aihanym)
8. The country detail model lives only as long as its route; popping during a load disposes it, and the late answer is ignored instead of notifying a dead listener. (Aihanym)
9. Settings are read in `main()` before `runApp`, so the first frame already has the right theme. (Aihanym)
10. The last good country list is cached in the documents directory, not the temporary one, which the system may clear. (Aihanym)

## Pre-release checklist

- [ ] **Identity:** applicationId `kz.aihanym.travel` (`android/app/build.gradle.kts`)
- [ ] **Version:** bumped in pubspec (`1.0.0+1` → `1.0.1+2`); versionCode and versionName from `flutter.*`
- [ ] **Signed with my key:** `apksigner verify --print-certs` shows my name (`docs/signature.txt`)
- [ ] **Key backed up**, outside the project
- [ ] **No secrets in git:** `git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties -e keys.local` prints only `key.properties.example`
- [ ] **Production config:** built with `env/prod.json`; About shows `release · prod`
- [ ] **No debug-only features in release**
- [ ] **INTERNET** in the main manifest; only CAMERA besides it; iOS usage strings for camera and photos
- [ ] **App name** "Travel Planner"
- [ ] **Icon and splash**, including Android 12
- [ ] **Obfuscated, symbols kept:** `releases/<version>/symbols`
- [ ] **Real phone:** installed from the file over mobile data
- [ ] **Two GitHub Releases:** v1.0.0 and v1.0.1 with the arm64 APK
- [ ] **Quality gate:** analyze 0 issues, format clean, tests green, `tool/check_layers.sh` empty

## Quality

```
$ flutter analyze
<paste>

$ dart format .
<paste>

$ flutter test
<paste>

$ bash tool/check_layers.sh
```
