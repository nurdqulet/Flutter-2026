import 'package:flutter_test/flutter_test.dart';
import 'package:warmups/warmup3/validators.dart';

void main() {
  test('email: empty, wrong, right', () {
    expect(validateEmail(''), 'Enter your email');
    expect(validateEmail('abc'), 'Not an email');
    expect(validateEmail('a@kbtu.kz'), isNull);
  });

  test('password needs 8 characters', () {
    expect(validatePassword('1234567'), isNotNull);
    expect(validatePassword('12345678'), isNull);
  });
}
