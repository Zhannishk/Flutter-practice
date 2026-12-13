import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel.load', () {
    test('load → items from the repository', () async {
      final model = UsersModel(FakeUserRepository()); // arrange

      await model.load(); // act

      expect(model.items, hasLength(2)); // assert
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });

    test('load → NoConnection sets error', () async {
      final model = UsersModel(FakeUserRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });
  });

  group('UsersModel rules', () {
    test('visible(city) keeps only users from that city', () async {
      final model = UsersModel(FakeUserRepository());
      await model.load();

      final visible = model.visible('Gwenborough');

      expect(visible.map((u) => u.name), ['Leanne Graham']);
      expect(model.visible(null), hasLength(2));
    });

    test('cities are unique and sorted', () async {
      final model = UsersModel(FakeUserRepository());
      await model.load();

      expect(model.cities, ['Gwenborough', 'Wisokyburgh']);
    });
  });
}
