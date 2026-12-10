import 'package:flutter_test/flutter_test.dart';
import 'package:warmups/warmup2/main.dart';

void main() {
  test('a failing repository ends in Failed, Retry ends in Loaded', () async {
    final repo = FakeRepo(fail: true);
    final m = ListModel(repo);
    await m.load();
    expect(m.state, isA<Failed>());
    repo.fail = false;
    await m.load();
    expect((m.state as Loaded).items, hasLength(3));
  });
}
