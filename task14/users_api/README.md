# users_api — Practice 13: Where Things Go

The users app from Practices 11–12 (jsonplaceholder.typicode.com), reorganised
feature-first, with every repository behind an interface, fakes for tests and a demo
mode, and unit + widget tests. Notes for every level are in [NOTES.md](NOTES.md).

```
lib/core/       api client, exceptions, secure storage
lib/features/   users, auth, settings, profile — each owns its model, screens, widgets
test/           mirrors lib/; test/fakes/ holds the fakes
tool/           check_layers.sh — the layer rule
```

Run: `flutter pub get`, then `flutter run`. Demo mode without network: in
`lib/main.dart` swap the `HttpUserRepository` line for the commented
`FakeUserRepository()` line (and uncomment its import).

## Quality checklist

```
$ flutter analyze
Analyzing users_api...
No issues found! (ran in 14.2s)

$ dart format .
Formatted 36 files (0 changed) in 0.13 seconds.

$ flutter test
00:01 +11: All tests passed!

$ bash tool/check_layers.sh
(no output)
```
