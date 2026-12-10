# Users — Practice 14: Ship It

The users app from Practices 11–13 (jsonplaceholder.typicode.com), made
shippable: its own applicationId `kz.nurdaulet.users`, a version from
pubspec, a release signed with my own key, environments through
`--dart-define`, an icon, a splash and an About screen. Notes for every level
are in [NOTES.md](NOTES.md).

## Run and build

```
flutter run                                              # defaults: local, jsonplaceholder
flutter run --dart-define=USE_FAKES=true                 # no network at all
flutter run --dart-define-from-file=env/local.json       # local environment
flutter build apk --release --dart-define-from-file=env/prod.json
```

The full release, with symbols:

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Signing needs `android/key.properties` (gitignored; template in
`android/key.properties.example`) pointing to a keystore outside the repo.

```
lib/core/       env.dart (the only fromEnvironment), api client, exceptions, secure storage
lib/features/   users, auth, settings, profile, about
test/           mirrors lib/; test/fakes/ holds the fakes
tool/           check_layers.sh — the layer rule
```

## Pre-release checklist (fourteen boxes)

- [x] applicationId reverse-domain and ours — `kz.nurdaulet.users`
- [x] minSdk / targetSdk / versionCode / versionName from `flutter.*` — `build.gradle.kts`
- [x] version bumped at least once — `1.0.1+2` in pubspec (the bump commit)
- [x] `*.jks`, `*.keystore`, `android/key.properties` gitignored before the key existed — `.gitignore`
- [x] Release signed with my upload key — `apksigner verify --print-certs` in NOTES.md (CN=Nurdaulet Zhaksylyk, O=KBTU)
- [ ] Keystore backed up off this laptop — NOTES.md (where, not the password)
- [x] No secret ever committed — `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` → empty
- [x] `fromEnvironment` only in `lib/core/env.dart`; `USE_FAKES=true` runs offline — `grep -rn fromEnvironment lib/`
- [x] Developer host switch only behind `kDebugMode` — `settings_screen.dart`
- [x] INTERNET in the main manifest — `android/app/src/main/AndroidManifest.xml`
- [x] Own icon (adaptive), own splash (Android 12), app name "Users" — `assets/icon/`, manifest, Info.plist
- [x] Release built with `--obfuscate --split-debug-info`, symbols archived — `releases/1.0.1+2/` (arm64 APK 17.1 MB + symbols/)
- [ ] Installed from the file on a real phone over mobile data — `screenshot_about_release.png`
- [ ] GitHub Release v1.0.1 with the arm64 APK — `screenshot_release_page.png`

## Quality

```
$ flutter analyze
No issues found!
$ dart format .
(0 changed)
$ flutter test
All tests passed!  (+11)
$ bash tool/check_layers.sh
(no output)
```
