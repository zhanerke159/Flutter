import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/env.dart';

void main() {
  // Without --dart-define the app must use safe defaults.
  test('Env defaults', () {
    expect(Env.host, 'jsonplaceholder.typicode.com');
    expect(Env.useFakes, isFalse);
    expect(Env.name, 'local');
  });
}
