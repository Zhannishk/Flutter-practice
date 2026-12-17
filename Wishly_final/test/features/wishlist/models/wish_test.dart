import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/features/wishlist/models/priority.dart';
import 'package:wishlist_app/features/wishlist/models/wish.dart';
import 'package:wishlist_app/features/wishlist/models/wish_status.dart';

import '../../../fixtures/json_fixtures.dart';

void main() {
  group('Wish.fromJson', () {
    test('a valid MockAPI object', () {
      final w = Wish.fromJson(wishJson());

      expect(w.id, '1');
      expect(w.targetPrice, 8.0); // sent as int 8 → double
      expect(w.priority, Priority.high);
      expect(w.deadline, DateTime(2027, 1, 10));
      expect(w.thumbnail, isNull);
    });

    test('an id sent as a number is accepted', () {
      expect(Wish.fromJson(wishJson()..['id'] = 7).id, '7');
    });

    test('a wrong type → TypeError that names the field', () {
      final json = wishJson()..['bought'] = 'no';
      expect(
        () => Wish.fromJson(json),
        throwsA(isA<TypeError>()
            .having((e) => e.toString(), 'message', contains('bought'))),
      );
    });

    test('toJson → fromJson round-trips', () {
      final w = Wish.fromJson(wishJson());
      expect(Wish.fromJson(w.toJson()), w);
    });
  });

  group('derived values (R16)', () {
    final w = Wish.fromJson(wishJson()); // deadline 2027-01-10

    test('daysLeft counts whole days', () {
      expect(w.daysLeft(DateTime(2027, 1, 3, 23, 59)), 7);
    });

    test('status: dueSoon / overdue / bought', () {
      expect(w.status(DateTime(2027, 1, 5)), WishStatus.dueSoon);
      expect(w.status(DateTime(2027, 1, 12)), WishStatus.overdue);
      expect(w.copyWith(bought: true).status(DateTime(2027, 1, 12)),
          WishStatus.bought);
      expect(w.statusLabel(DateTime(2027, 1, 12)), 'Overdue by 2 d');
    });
  });
}
