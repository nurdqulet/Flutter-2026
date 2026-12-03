import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import '../../fakes/fake_secure_store.dart';
import 'user_test.dart' show user1;

/// A real HttpUserRepository whose http.Client answers from [handler].
HttpUserRepository repoWith(MockClientHandler handler) => HttpUserRepository(
  ApiClient(FakeSecureStore(), client: MockClient(handler)),
  UsersCache(),
);

void main() {
  group('HttpUserRepository maps statuses to exceptions', () {
    test('404 -> NotFoundException', () async {
      final repo = repoWith(
        (_) async => http.Response('{"error":"gone"}', 404),
      );

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException', () async {
      final repo = repoWith((_) async => http.Response('oops', 500));

      await expectLater(
        repo.getById(1),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('SocketException -> NoConnectionException', () async {
      final repo = repoWith((_) async => throw const SocketException('down'));

      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
  });

  // The planted bug: the server broke the contract ("lat" is a number).
  // #0 is Geo.fromJson, but the fix lives here: the repository turns the
  // TypeError into BadResponseException, and the screen shows a message.
  test('lat as a number -> BadResponseException, not a crash', () async {
    final broken = user1();
    (broken['address'] as Map<String, dynamic>)['geo'] = {
      'lat': -37.3159,
      'lng': '81.1496',
    };
    final repo = repoWith(
      (_) async => http.Response(jsonEncode([broken]), 200),
    );

    await expectLater(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(
            startsWith('users: '),
            contains("'double' is not a subtype of type 'String'"),
          ),
        ),
      ),
    );
  });
}
