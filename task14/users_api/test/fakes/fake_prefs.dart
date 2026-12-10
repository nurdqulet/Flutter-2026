import 'package:shared_preferences/shared_preferences.dart';

/// A SharedPreferencesAsync that remembers nothing: every read is null,
/// every write is a no-op. No platform channel, no disk.
class FakePrefs implements SharedPreferencesAsync {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
