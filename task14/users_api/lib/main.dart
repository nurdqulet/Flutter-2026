import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

// The composition root: the only place that builds the real dependencies.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // before any plugin

  // Read from disk BEFORE runApp: the first frame already has the right theme.
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter'); // String?
  // Developer-only host override; ignored completely in release.
  final devHost = kDebugMode ? await prefs.getString('devHost') : null;

  const store = SecureStore();
  final token = await store.readToken();

  // The one switch between fake and real, decided at build time.
  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(
          ApiClient(store, host: devHost ?? Env.host),
          UsersCache(),
        );

  runApp(
    MultiProvider(
      providers: [
        Provider<SecureStore>.value(value: store),
        ChangeNotifierProvider(
          create: (_) =>
              SettingsModel(prefs, dark: dark, city: city, devHost: devHost),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(
          create: (_) {
            final model = UsersModel(repo);
            unawaited(model.load());
            return model;
          },
        ),
      ],
      child: const App(),
    ),
  );
}
