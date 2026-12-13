import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fixtures/users_json.dart';

Map<String, dynamic> _decode(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

void main() {
  group('User.fromJson', () {
    test('real JSON of user 1 → name, city and geo.lat as a double', () {
      final user = User.fromJson(_decode(user1Json));

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159);
    });

    test('"id": "1" (a String) throws TypeError — the cast is a claim', () {
      final json = _decode(user1Json)..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('missing website → null', () {
      final json = _decode(user1Json)..remove('website');

      expect(User.fromJson(json).website, isNull);
    });

    test('toJson → fromJson round trip keeps every field', () {
      final user = User.fromJson(_decode(user1Json));

      expect(User.fromJson(user.toJson()).toJson(), user.toJson());
    });
  });

  group('Geo.fromJson (Level 5: the planted bug)', () {
    test('"lat": -37.3159 (a number, not a String) throws TypeError', () {
      final json = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};

      expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
