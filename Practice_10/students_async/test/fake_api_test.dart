import 'package:flutter_test/flutter_test.dart';
import 'package:students_async/api/fake_api.dart';

void main() {
  test('every third fetch fails', () async {
    final api = FakeApi();
    expect((await api.fetchStudents()).length, 6);
    expect((await api.fetchStudents()).length, 6);
    await expectLater(
      api.fetchStudents(),
      throwsA(isA<NoConnectionException>()),
    );
    expect((await api.fetchStudents()).length, 6);
    expect(api.calls, 4);
  });

  test('empty mode returns empty list', () async {
    final api = FakeApi(empty: true);
    expect(await api.fetchStudents(), isEmpty);
  });

  test('every second save fails', () async {
    final api = FakeApi();
    await api.save(6);
    await expectLater(api.save(6), throwsA(isA<StateError>()));
  });
}
