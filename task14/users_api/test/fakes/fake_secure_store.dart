import 'package:users_api/core/storage/secure_store.dart';

/// The token in memory: no Keychain, no Keystore, no platform channel.
class FakeSecureStore implements SecureStore {
  FakeSecureStore([this.token]);

  String? token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}
