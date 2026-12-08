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

Release APK (arm64): [Releases](https://github.com/Aihanymk/travel-planner/releases), v1.0.1 (installs over v1.0.0).

## Architecture (five lines)

- `features/<name>/` — screen, ChangeNotifier, repository, per feature (catalogue, trips, auth, settings, home)
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException (6 subclasses), typed JSON reads that name the broken field
- repositories behind interfaces; `Http…` and `Fake…` for each; fakes for tests and `USE_FAKES`
- storage: shared_preferences (settings), secure storage (token), file cache in the documents directory (countries)
- `flutter test`: 42 tests — models, validators, error mapping, repositories with MockClient, stale answers, two widget tests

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
5. The REST Countries key is sent as `?api-key=`, and that client has `sendToken: false`, so our sign-in token never goes to a third-party host. (Aihanym)
6. Search goes through the API's own `q` parameter, debounced by 400 ms; each request gets a number, and an answer older than the newest request is ignored. (Aihanym)
7. The trips list shows the server's answer, not a local guess: a created trip is added with the id the server returned, and a deleted one disappears only after the server said yes. (Aihanym)
8. The country detail model lives only as long as its route; popping during a load disposes it, and the late answer is ignored instead of notifying a dead listener. (Aihanym)
9. Settings are read in `main()` before `runApp`, so the first frame already has the right theme. (Aihanym)
10. The last good country list is cached in the documents directory, not the temporary one, which the system may clear. (Aihanym)
11. JSON is decoded from `utf8.decode(response.bodyBytes)`, not `response.body`: without a charset in the response, `http` falls back to Latin-1 and 🇰🇿 and ₸ turn into garbage. A test with emoji in the fixture found this. (Aihanym)
12. The first loads start in `addPostFrameCallback`: `load()` notifies at once, and doing that inside the first build threw "setState() called during build" (see `docs/trace.md`). (Aihanym)

## Pre-release checklist

- [x] **Identity:** applicationId `kz.aihanym.travel` (`android/app/build.gradle.kts`)
- [x] **Version:** bumped in pubspec (`1.0.0+1` → `1.0.1+2`); versionCode and versionName from `flutter.*` (arm64 split: 2001 → 2002)
- [x] **Signed with my key:** `apksigner verify --print-certs` shows my name (`docs/signature.txt`)
- [x] **Key backed up**, outside the project (iCloud, together with `releases/`)
- [x] **No secrets in git:** `git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties -e keys.local` prints only `android/key.properties.example`
- [x] **Production config:** built with `env/prod.json`; About shows `1.0.1 (2002) · release · prod`
- [x] **No debug-only features in release**
- [x] **INTERNET** in the main manifest; only CAMERA besides it; iOS usage strings for camera and photos
- [x] **App name** "Travel Planner"
- [x] **Icon and splash**, including Android 12
- [x] **Obfuscated, symbols kept:** `releases/<version>/symbols` (gitignored, backed up with the key)
- [ ] **Real phone:** I have no Android phone. Instead, the release APK was installed from the file on a Pixel 7 emulator (API 35) with `adb install`, and v1.0.1 was installed over v1.0.0 with `adb install -r`.
- [x] **Two GitHub Releases:** v1.0.0 and v1.0.1 with the arm64 APK
- [x] **Quality gate:** analyze 0 issues, format clean, tests green, `tool/check_layers.sh` OK

## Quality

```
$ flutter analyze
No issues found! (ran in 3.3s)

$ dart format .
Formatted 74 files (0 changed) in 0.77 seconds.

$ flutter test
00:06 +42: All tests passed!

$ bash tool/check_layers.sh
OK: all 5 layer rules hold.

$ git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties -e keys.local
android/key.properties.example
```
