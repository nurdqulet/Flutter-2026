# INTERVIEW — twenty questions in three sentences

Format of every answer: **definition · where it is in my code · one level
deeper**, then stop. Files are in the Lab 2 repository `reading-tracker`.

> The question list below is my reconstruction of the junior bank. Q10
> (watch / read / select) and Q14 (JSON int vs double) match the practice
> text. Check the rest against the lecture 15 slides and mark what differs.
> ⭐ marks an answer that took more than 40 seconds or started with
> "it depends". Re-mark after the pair practice.

## 1. StatelessWidget vs StatefulWidget
A StatelessWidget is a description built only from its constructor arguments; a StatefulWidget has a State object that lives across rebuilds and can call `setState`. `BookTile` is stateless, while `EntryFormScreen` is stateful because it owns the text controllers and the `_saving` flag. The widget itself is still immutable and thrown away on every rebuild; only the State survives, which is why controllers go in State.

## 2. What is BuildContext
BuildContext is the widget's position in the element tree, and everything "above me" is looked up through it. In `ShelfScreen` I use it for `context.watch<ShelfModel>()`, `Navigator.of(context)` and `ScaffoldMessenger.of(context)`. After an `await`, the widget may be gone, so I take `Navigator.of(context)` *before* the await (see `_save` in `entry_form_screen.dart`) or check `mounted`.

## 3. The State lifecycle
`initState` runs once, `build` runs many times, `didUpdateWidget` runs when the parent passes new arguments, and `dispose` runs once at the end. `DateField` uses `didUpdateWidget` to refresh its text when the date changes, and `dispose` to free its controller. Anything created in `initState` (controllers, subscriptions, timers) must be released in `dispose`, or it leaks or calls `setState` after dispose.

## 4. What setState does
`setState` marks this State dirty, so Flutter calls its `build` again on the next frame. In `LoginScreen` it flips `_busy`, which disables the button and shows the spinner. It does not rebuild "the app": only this subtree. A `setState` after `dispose` throws, hence `if (!mounted) return;` after awaits.

## 5. Keys
A key tells Flutter which old element matches which new widget when a list changes. In `ShelfList` every `Dismissible` has `ValueKey(e.id)`, so swiping away one entry does not move its state to the neighbour. Without keys, Flutter matches by position and type, which is wrong as soon as items are removed or reordered.

## 6. Future, async / await, Stream ⭐
A Future is one value that comes later; `await` pauses this function (not the app) until it arrives; a Stream is many values over time. `ShelfModel.load()` awaits `repository.getAll()` and then notifies. An unawaited Future that throws becomes an uncaught error, so the `unawaited_futures` lint makes me write `unawaited(...)` on purpose.

## 7. FutureBuilder and why the future is a field
FutureBuilder rebuilds with the state of a Future: waiting, data or error. In `AboutScreen` the future is `late final _info = PackageInfo.fromPlatform()`, a field of State. If I call it inside `build`, every rebuild creates a new Future and the screen restarts from "waiting", which also means a request on every frame.

## 8. const constructors
`const` builds the object at compile time and reuses one instance. `const LoadingView()` and `const SizedBox(height: 12)` appear throughout, and `prefer_const_constructors` is on. Flutter can skip rebuilding a const subtree, because the same instance means nothing changed.

## 9. ChangeNotifier and provider
A ChangeNotifier holds state and calls `notifyListeners()`; provider puts it above the widgets that need it. `BooksModel`, `ShelfModel`, `AuthModel` and `SettingsModel` are created in `main.dart`'s MultiProvider, above `MaterialApp`, so every route sees them. The model has no BuildContext, SnackBar or Navigator, so it is a plain class I test without widgets (`shelf_model_test.dart`).

## 10. watch / read / select
`watch` subscribes and rebuilds on every change, `read` gets the object once without subscribing, and `select` rebuilds only when one chosen value changes. `ShelfScreen` watches `ShelfModel` in build, the form reads it in the Save callback, and `ShelfBadgeIcon` selects `m.count`. `watch` inside a callback throws, and `read` inside build gives a stale screen; `select` keeps the badge still when only `loading` flips.

## 11. Navigation and returning a result
`Navigator.pushNamed` puts a route on the stack, and `pop(value)` removes it and completes the push's Future with the value. `AddToShelfButton` pushes `Routes.entryForm` and awaits a `ShelfEntry?`, and the form pops with the server's saved copy. `null` means the user went back, so the caller checks for null, and checks `mounted` if it uses context after the await.

## 12. Forms and validation
A `Form` with a `GlobalKey<FormState>` runs every field's `validator` on `validate()`, and a non-null string is shown under the field. In `entry_form_screen.dart`, "pages read" depends on "total pages" through `EntryValidators.pagesRead`, and `autovalidateMode.onUserInteraction` shows errors as the user types. The rules are plain functions, so `entry_validators_test.dart` tests them without a widget.

## 13. An HTTP request and its errors
`ApiClient._send` sends with a 10-second timeout, checks the status before the body, and turns every failure into a sealed `ApiException`. SocketException and timeout become `NoConnectionException`, 401 becomes Unauthorized, 404 NotFound, 400/422 Validation and 5xx Server. Because `ApiException` is sealed, `ErrorView.describe` switches with no `default`: a new case does not compile until every screen has a sentence for it.

## 14. JSON: int vs double ⭐
JSON has one number type, so `jsonDecode` gives an `int` for `604` and a `double` for `604.0`, and `as int` crashes on the second. In `JsonRead`, numbers are read as `num` and converted (`integer()` is `as num` plus `.toInt()`). Open Library really sends `number_of_pages_median` as `604.0`, and `docs/trace.md` shows the `TypeError` trace I got when I planted `as int?` there.

## 15. Null safety: `?`, `!`, `late`
`String?` may be null and the compiler makes me handle it, `!` says "trust me, not null" and crashes if wrong, and `late` delays initialisation. `ShelfEntry.rating` is `int?` because JSON may have null; there is no `!` in any `fromJson`. `late final _title = TextEditingController(...)` in the form uses `widget`, which does not exist before State is mounted.

## 16. Where to store what
shared_preferences holds small non-secret settings, secure storage (Keystore/Keychain) holds secrets, and files in Documents hold data. Dark mode and the default subject are in prefs (`SettingsModel`), the JWT is in `SecureStore`, and the book cache and photo are in Documents. Never use the temporary directory for user data: the OS may clear it, and the photo would vanish.

## 17. Unit vs widget tests, fakes, MockClient
A unit test checks a class with no UI, and a widget test pumps widgets in a fake environment and taps them. `shelf_model_test.dart` is unit, `shelf_screen_test.dart` pumps the error view and taps Retry, and `api_client_test.dart` uses `MockClient` instead of the internet. Inside `testWidgets` the clock is fake, so a `Future.delayed` never fires until `pump`; that is why I load with `tester.runAsync`.

## 18. Layers and the repository
Screens → ChangeNotifier → repository → ApiClient, and dependencies never point up. `ShelfRepository` is an `abstract interface class` with `HttpShelfRepository` and `FakeShelfRepository`, and only `main.dart` chooses one. `tool/check_layers.sh` proves it: only `core/api` and `*_repository.dart` import `package:http`.

## 19. Runtime permissions
Dangerous permissions like the camera are asked at the moment of use, and the answer can be granted, denied or permanently denied. `ProfilePhoto._takePhoto` switches over every `PermissionStatus`; permanently denied shows my dialog and then `openAppSettings()`. The permission must also be declared in the manifest and have a usage string in Info.plist, or iOS kills the app.

## 20. Release: signing, version, obfuscation
A release APK is signed with my own upload key, has a versionCode that must grow with every upload, and can be obfuscated with symbols kept aside. The key is referenced from a gitignored `android/key.properties`, `versionCode = flutter.versionCode` comes from `version: 1.0.1+2`, and symbols go to `releases/1.0.1+2/symbols`. Lose the key and you can never update the app; Play App Signing makes that key an upload key that can be reset.

---

## Story 1 — a bug in five beats

1. **Symptom.** The book list test went red with `type 'double' is not a subtype of type 'int?' in type cast`. On the phone the same thing would be a red screen for some searches only.
2. **Wrong first guess.** I thought the cache file was broken, because the cache reads the same JSON back.
3. **What found it.** The stack trace: the first frame from my package was `book.dart 29:40 new Book.fromJson`. Column 40 was the `as int?` on the pages field, and Open Library sends `604.0`.
4. **Fix.** Read numbers as `num` and convert (`JsonRead.integer`). A field that is really wrong now becomes `BadResponseException('books: number_of_pages_median: …')`.
5. **Habit.** I read the message, then the first own frame with its column, and only then guess. And every JSON number goes through `num`.

## Story 2 — a design decision

The repository is an `abstract interface class`, and `ApiClient` takes an optional `http.Client`. The alternative was to call `http.get` straight from the ChangeNotifier. That costs three things: tests would need the internet, the defence machine (no Wi-Fi) could not run the app, and `check_layers.sh` would fail. With the interface, `USE_FAKES=true` swaps every repository in `main.dart`, and `MockClient` turns 404/500/SocketException into one-line tests.

## Story 3 — what I would do differently in Lab 2

I would ask the backend question first. I planned REST Countries, and in December it started demanding an API key. I found out only after the core was written, and had to switch the domain to Open Library. Next time I would spend the first ten minutes with curl against every API I plan to use and save the responses into `docs/` before writing any Dart.
