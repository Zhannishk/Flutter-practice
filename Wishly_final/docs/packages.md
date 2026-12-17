# Packages (R33) — one verdict each

Check the numbers on pub.dev on the day of the defence (points / release date change).

| Package | Publisher | Platforms | Verdict |
|---|---|---|---|
| http | dart.dev | all | The official HTTP client, a MockClient for tests; the only package that talks to the network. |
| provider | dash-overflow.net | all | Course standard for ChangeNotifier + watch/read/select; tiny, no codegen. |
| flutter_secure_storage | steenbakker.dev | android, ios, web, desktop | Keychain / Keystore for the token — the only right place for a secret (R29). |
| shared_preferences | flutter.dev | all | Official key-value store for small non-secret settings (dark mode, filter, photo path). |
| path_provider | flutter.dev | all | Official way to get the documents directory for the cache and the photo. |
| image_picker | flutter.dev | android, ios, web, desktop | Official camera / gallery picker for the profile photo. |
| permission_handler | baseflow.com | android, ios, web, windows | De-facto standard for runtime permissions incl. permanentlyDenied + openAppSettings. |
| url_launcher | flutter.dev | all | Official way to open https:, mailto:, tel: and check the bool. |
| package_info_plus | fluttercommunity.dev | all | Version and build number for the About screen, from the real binary. |
| flutter_lints (dev) | flutter.dev | — | The recommended lint set; analyze must be 0 issues. |
| flutter_launcher_icons (dev) | fluttercommunity.dev | — | Generates the adaptive icon once; not in the app binary. |
| flutter_native_splash (dev) | jonhanson.net | — | Generates the Android 12 splash once; not in the app binary. |

`pubspec.lock` is committed.
