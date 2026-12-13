import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/env.dart';

void main() {
  // `flutter test` passes no --dart-define, so these are the defaults
  // a plain `flutter run` gets.
  test('Env defaults: public host, local, real network', () {
    expect(Env.host, 'jsonplaceholder.typicode.com');
    expect(Env.name, 'local');
    expect(Env.useFakes, isFalse);
  });
}
