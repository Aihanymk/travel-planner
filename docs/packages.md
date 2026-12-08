# Packages

One line each. Data is from pub.dev, in copies of the pages from late October 2026, so check the numbers once more before the defence. "Deps" counts direct dependencies, the Flutter SDK included.

| Package | Version I use → latest | Publisher | Latest release | Platforms | Points | Deps | Verdict |
|---|---|---|---|---|---|---|---|
| http | ^1.2.0 → 1.6.0 | dart.dev ✔ | 2025-11-10 | all 6 | 160 | 4 | The official HTTP client from the Dart team. Small, and `MockClient` makes it testable without a network. |
| provider | ^6.1.5+1 → 6.1.5+1 | dash-overflow.net ✔ | 2025-08-19 | all 6 | 150 | 3 | ChangeNotifier with watch/read/select, the state approach of the course. Stable and finished, so a slow release pace is fine. |
| shared_preferences | ^2.5.6 → 2.5.6 | flutter.dev ✔ | ~2026-08 | all 6 | 160 | 7 | Official key-value storage for settings that are not secret (theme, region). |
| flutter_secure_storage | ^11.2.0 → 11.2.0 | steenbakker.dev ✔ | 2026-09-16 | all 6 | 160 | 7 | Keychain on iOS and Keystore on Android for the token. Secrets never go to shared_preferences. |
| path_provider | ^2.1.6 → 2.1.6 | flutter.dev ✔ | 2026-06-15 | Android, iOS, Linux, macOS, Windows | 160 | 6 | Official. Gives the documents folder for the country cache and the avatar photo. |
| image_picker | ^1.2.4 → 1.2.4 | flutter.dev ✔ | 2026-10-06 | all 6 | 160 | 8 | Official camera and gallery picker for the profile photo. |
| permission_handler | ^12.0.1 → 13.1.1 | baseflow.com ✔ | after 2026-10 | Android, iOS, web, Windows | 160 | 7 | One API for runtime permissions, including permanentlyDenied → openAppSettings. One major version behind; I stayed on 12 because 13 came out mid-lab and the code is tested on 12. |
| url_launcher | ^6.3.3 → 6.3.3 | flutter.dev ✔ | 2026-10-02 | all 6 | 160 | 8 | Official. Opens the map and Wikipedia links and returns a bool, which I check. |
| package_info_plus | ^10.2.1 → 10.2.2 | fluttercommunity.dev ✔ | ~2026-08 | all 6 | 150 | 10 | Version and build number for the About screen, so they come from pubspec instead of a hard-coded string. |
| flutter_launcher_icons (dev) | ^0.14.4 → 0.14.4 | fluttercommunity.dev ✔ | 2025-06-10 | tool | 150 | 7 | Generates every icon size from one picture. A dev dependency, so it is not in the APK. |
| flutter_native_splash (dev) | ^2.4.8 → 2.4.8 | jonhanson.net ✔ | 2026-05-29 | tool | 150 | 11 | Generates the native splash, including the Android 12 one. A dev dependency, so it is not in the APK. |

✔ = verified publisher.

**How I chose.**
1. Official (flutter.dev / dart.dev) first.
2. Then a verified publisher with 150–160 points and a release within about a year.
3. Nothing that duplicates what the SDK already does.

`provider` and `http` are older releases, but they are stable libraries that are simply finished, not abandoned.
