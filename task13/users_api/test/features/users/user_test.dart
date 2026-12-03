import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

// The real answer of GET https://jsonplaceholder.typicode.com/users/1
const user1Json = '''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {"lat": "-37.3159", "lng": "81.1496"}
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
''';

Map<String, dynamic> user1() => jsonDecode(user1Json) as Map<String, dynamic>;

void main() {
  group('User.fromJson', () {
    test('parses the real user 1', () {
      final json = user1();

      final u = User.fromJson(json);

      expect(u.name, 'Leanne Graham');
      expect(u.address.city, 'Gwenborough');
      expect(u.address.geo.lat, -37.3159);
    });

    test('"id": "1" (a string) is a TypeError — the cast is a claim', () {
      final json = user1()..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  // Practice 13, Level 5: the planted bug from NOTES.md, reproduced.
  test('Geo.fromJson: "lat" as a number is a TypeError', () {
    final json = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};

    expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
  });
}
