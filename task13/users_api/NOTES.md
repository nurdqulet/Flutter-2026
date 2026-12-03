# Practice 13 — Where Things Go

Dependencies point down: screens watch models, models use repositories,
repositories touch the world — never up.

## Level 1: feature-first, one move per commit

Before the first move: `flutter analyze` → No issues found; `flutter test` →
`Test directory "test" does not appear to contain any test files.`

The tree after the moves:

```
lib/
  main.dart                       composition root
  app.dart                        App (theme + first screen)
  core/api/api_client.dart, api_exception.dart
  core/storage/secure_store.dart
  features/users/  user.dart, user_repository.dart (interface),
                   http_user_repository.dart, fake_user_repository.dart,
                   users_cache.dart, users_model.dart, users_screen.dart,
                   user_detail_screen.dart, new_user_screen.dart,
                   widgets/ (offline_banner, error_view, loading_view,
                   empty_view, users_header, city_filter_row, user_list,
                   user_tile, users_list_view, users_body)
  features/auth/   auth_model.dart, login_screen.dart
  features/settings/ settings_model.dart, settings_screen.dart
  features/profile/  profile_screen.dart
test/  (mirrors lib/)
  features/users/user_test.dart, users_model_test.dart,
                 user_repository_test.dart, users_screen_test.dart
  fakes/fake_user_repository.dart, fake_secure_store.dart, fake_prefs.dart
tool/check_layers.sh
```

No `utils.dart` / `helpers.dart`. `user.dart` keeps `User`, `Address` and `Geo`
together because they are one JSON contract (as in the lab's tree).

The first run of `tool/check_layers.sh` printed `lib/main.dart`: it imported
`package:http` only to write `http.Client()`. Fix: `ApiClient(store, {client})`
builds `http.Client()` itself when no client is passed; tests pass a `MockClient`.

**Break it on purpose:** with `import 'package:http/http.dart' as http;` added to
`users_screen.dart` the app still compiles and runs, and the script prints
`lib/features/users/users_screen.dart`. The compiler has no opinion about layers —
the script does. Import removed.

## Level 2: interfaces and fakes

`abstract interface class UserRepository` → `HttpUserRepository` (real) and
`FakeUserRepository({fail, delay})` (two users in Dart, or
`NoConnectionException`). The fake lives in `lib/` so `main.dart` can switch to it
(demo mode); `test/fakes/fake_user_repository.dart` re-exports it.
`UsersModel(this._repo)`, `AuthModel(SecureStore)`, `SettingsModel(SharedPreferencesAsync)`
all get their dependencies through the constructor.

`grep -rn "HttpUserRepository(" lib/`:

```
lib/features/users/http_user_repository.dart:13:  HttpUserRepository(this._api, this._cache);
lib/main.dart:31:  final UserRepository repo = HttpUserRepository(api, UsersCache());
```

The first line is the constructor's declaration; the only *call* is in `main.dart`.
Demo mode: uncomment the fake import and the `FakeUserRepository()` line in
`main.dart`, comment the Http line → two users, no network.

**The arrange step:** in Practice 11/12 `UsersModel` already took a repository, but it
was the concrete class that needed a real `ApiClient(http.Client(), SecureStore())`;
the first line of "NoConnection sets error" I could not write was the arrange — there
was no way to make that repository say "no connection" without switching off the Wi-Fi.

## Level 3: tests

**Break it on purpose:** `on ApiException catch (e) { error = e; }` replaced with an
empty `catch (e) {}` in `UsersModel.load`:

```
00:00 +1 -1: UsersModel.load NoConnection sets error [E]
  Expected: <Instance of 'NoConnectionException'>
    Actual: <null>
     Which: is not an instance of 'NoConnectionException'
  test\features\users\users_model_test.dart 24:7      main.<fn>.<fn>
```

The failure names the test, the Expected, the Actual and the line of the `expect`.
Model restored → green.

## Level 4: widgets, not methods

A widget can do what a `_buildX()` method cannot: it can be `const` (Flutter skips
rebuilding it), it has its own `BuildContext` and rebuild scope, it shows up by name in
DevTools / "Track widget rebuilds", and it can be pumped and tested alone.

Longest `build()` now: 55 lines (`new_user_screen.dart`); `UsersScreen.build` is 30.

**Break it on purpose:** `Retry` → `Try again` in `ErrorView`:

```
The finder "Found 0 widgets with text "Retry": []" (used in a call to "tap()") could not find any
matching widgets.
#3      main.<anonymous closure> (file:///.../test/features/users/users_screen_test.dart:31:18)
```

The screen changed and the test noticed. Label restored.

## Level 5: reading a trace

Planted in `FakeUserRepository.getAll`: a third user (id 3, Clementine Bauch) parsed
with `User.fromJson` from a map whose `address.geo.lat` is the number `-68.6102`
instead of the string `"-68.6102"`. `UsersModel.load` crashed:

```
type 'double' is not a subtype of type 'String' in type cast        <- 1. the message
#0      new Geo.fromJson (package:users_api/features/users/user.dart:8:35)   <- 2. my first frame
#1      new Address.fromJson (package:users_api/features/users/user.dart:35:14)
#2      new User.fromJson (package:users_api/features/users/user.dart:75:24)
#3      FakeUserRepository.getAll (package:users_api/features/users/fake_user_repository.dart:83:36)
<asynchronous suspension>                                            <- 3. the path
#4      UsersModel.load (package:users_api/features/users/users_model.dart:36:17)
<asynchronous suspension>
```

1. **Message:** a `double` arrived where the code claimed a `String`.
2. **First frame:** `#0 Geo.fromJson`, `user.dart` line **8**, column **35** — the
   `as String` in `lat: double.parse(json['lat'] as String)`.
3. **Path:** `Address.fromJson` → `User.fromJson` → `FakeUserRepository.getAll` →
   `<asynchronous suspension>` (the `await`) → `UsersModel.load`
   (`final r = await _repo.getAll();`, line 36).
4. **The data:** field `address.geo.lat` of user id 3 — a number, not a string.

`#0` was the right place to throw — the cast is a claim about the contract, and it
failed exactly where the claim was made — but the wrong place to fix: `Geo` does not
know who sent the JSON. The server broke the contract, so the repository (the layer that
talks to the server) turns the `TypeError` into `BadResponseException('users: …')` and
the screen shows "We could not read the answer" instead of crashing.

Tests: `user_test.dart` reproduces it (`Geo.fromJson` with a number →
`throwsA(isA<TypeError>())`); `user_repository_test.dart` serves that JSON through a
`MockClient` and expects `getAll()` to throw `BadResponseException` whose detail starts
with `users: `. The mapping itself (`_parse`) was already there since Practice 11 — the
first version of the test asked for the detail `users: lat is not a String` and went red
only on the text; the repository cannot name the field without parsing twice, so the test
now asserts the real detail (`users: type 'double' is not a subtype of type 'String'…`).

No `print` in `lib/` (`log(…, name: 'api')` in `ApiClient`); `avoid_print: true` in
`analysis_options.yaml`.

---

# Practice 11 — A Real Server

## Level 1: Postman / curl

`GET https://jsonplaceholder.typicode.com/users` → 200, Content-Type: application/json, a list of 10 users.
(<- CHECK in Postman and put the real status and headers here)

### User

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| id | number | int | no |
| name | string | String | no |
| username | string | String | no |
| email | string | String | no |
| phone | string | String | no |
| website | string | String? | treated as optional |
| address | object | Address | no |
| company | object | Company (record) | no |

### Address

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| street | string | String | no |
| suite | string | String | no |
| city | string | String | no |
| zipcode | string | String | no |
| geo | object | Geo | no |

### Geo (nested twice: address.geo)

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| lat | string ("-37.3159") | double (double.parse) | no |
| lng | string | double (double.parse) | no |

### Company

| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| name | string | String | no |
| catchPhrase | string | String | no |
| bs | string | not used | — |

## Statuses

- `GET /users/999` → status: <- FILL IN (Postman), body: <- FILL IN
- `POST /users` with JSON → status: <- FILL IN, the server adds: <- FILL IN (id)
- `GET /users?id=3` → a list of one item, not an object.

## Level 5: two kinds of "no network"

- Airplane mode: the Offline view appeared after <- FILL IN seconds.
- Wi-Fi without internet: the Offline view appeared after <- FILL IN seconds (about 10, the timeout).


---

# Practice 12 — Survive a Restart

## Level 1: package verdicts (checked on pub.dev)

1. **shared_preferences** — verified publisher flutter.dev, 2.5.6 released October 2026, all six platforms, 160/160 pub points, BSD-3, depends only on its own per-platform packages; the right place for settings, not secrets.
2. **flutter_secure_storage** — verified publisher steenbakker.dev (community, not Google), 11.2.0 released September 2026, all six platforms, 160/160 points, BSD-3, depends on its own per-platform packages and `meta`; the only one of the six that talks to Keychain / Keystore.
3. **path_provider** — verified publisher flutter.dev, 2.1.6 released June 2026, Android/iOS/Windows/Linux/macOS (no web), 160/160 points, BSD-3, depends on its platform packages only; it gives me the Documents folder that survives and the Temporary one that does not.
4. **image_picker** — verified publisher flutter.dev, 1.2.4 released October 2026, all six platforms, 160/160 points, BSD-3, depends on its platform packages only; returns `null` on Cancel.
5. **permission_handler** — verified publisher baseflow.com, 13.0.2 released September 2026, Android/iOS/Windows/web (no desktop Linux/macOS), 160/160 points, MIT, depends on `meta` and its platform packages; needs manifest / Info.plist declarations to work.
6. **url_launcher** — verified publisher flutter.dev, 6.3.3 released October 2026, all six platforms, 160/160 points, BSD-3, depends on its platform packages only; `launchUrl` returns `false` when no app can open the link.

### The caret and pubspec.lock

- `flutter pub add shared_preferences flutter_secure_storage path_provider image_picker permission_handler url_launcher` wrote `^2.5.6`, `^11.2.0`, `^2.1.6`, `^1.2.4`, `^13.0.2`, `^6.3.3`.
- `pubspec.lock` resolved `http` to exactly **1.6.0** (pubspec says `^1.6.0`).
- `^1.2.0` means `>=1.2.0 <2.0.0`: it accepts 1.2.0, 1.2.5, 1.6.0, 1.99.0; it refuses 1.1.9 (too old) and 2.0.0 (a major version may break the API, semver).
- `pubspec.lock` is committed for an app so every machine and CI builds with the exact same versions I tested; for a library it is not committed because the consumers resolve their own versions.
- Experiment: `http: 1.2.0` (no caret) pins it exactly, `pub get` then resolves 1.2.0 and `pub outdated` shows everything newer as not upgradable. Caret put back.

### flutter pub outdated

`cupertino_icons` is 1.0.9 and 2.0.0 exists. It was not upgraded because it is a new major version: `^1.0.8` refuses 2.0.0 by design, and an upgrade should be a conscious step with a changelog read, not a side effect. Transitive ones (e.g. `shared_preferences_foundation` 2.5.7 → 2.6.2) are not mine to bump; `shared_preferences` decides.

## Level 2: why the read is in main()

`getBool` in main() before `runApp` means the very first frame already has the saved theme. When I moved the read into the model constructor (default `false`, read later) the app showed one light frame and then switched to dark. `setDark` calls `notifyListeners()` before `await _prefs.setBool(...)` so the screen never waits for the disk.

## Level 3: where a token must NOT go

- `prefs.setString('token', …)` would put the token in a plain file: an XML file in `shared_prefs/` on Android, a plist in `Library/Preferences` on iOS, inside the app folder.
- Who can read it: anyone with a backup of the device, a rooted/jailbroken phone, or someone with a cable and a debug build (`adb run-as`, an iTunes backup). The token lets that person *be* the user.
- `flutter_secure_storage` writes to iOS Keychain / Android Keystore-encrypted storage, so the file on disk is encrypted with a key the OS guards.
- Platform surprises: **iOS** — Keychain items can survive an uninstall, so after a reinstall the app may still find an old token (clear it on first launch if that matters). **Android** — if the user removes the lock screen, the Keystore keys that are tied to it can be wiped, and the token becomes unreadable: `readToken()` can fail or return null, so treat that as "signed out".
- The token is never printed. The debug-only "Copy token to clipboard" button (`kDebugMode`) is how I prove the header exists; DevTools → Network shows `Authorization: Bearer tok_…`.

## Level 4: the offline list

`UsersCache` writes `users.json` into `getApplicationDocumentsDirectory()`. `getAll()` saves after every successful fetch, returns the saved list on `NoConnectionException` (with `fromCache: true`, so the screen shows "Saved data · no connection · Retry"), and rethrows when there is no file (a fresh install offline shows the honest Offline screen, not an empty list). On break-it: with the file in `getTemporaryDirectory()`, "Clear cache" in Android settings deleted it and the offline list vanished — the OS kept the promise of the directory's name.

## Level 5: permissions

- Android (emulator): No → No → third tap: `request()` returns `permanentlyDenied` immediately, no system dialog, my dialog appears; "Open settings" opens the app's permission page. After 2 No's the status is `permanentlyDenied`.
- iOS: the system asks **once**. One "Don't Allow" and the status is already `permanentlyDenied` (afterwards only Settings can change it). The fourth Photos state, besides granted / denied / restricted, is **limited** (the user shared only selected photos).
- `launchUrl(Uri.parse('kbtu.edu.kz'))` without a scheme returns `false` and nothing opens; with `https://` the browser opens. The detail screen checks the returned bool and shows "No app can open this".
