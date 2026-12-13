import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/features/wishlist/models/wish_validators.dart';

void main() {
  test('target price above the current price → error under target (R36)', () {
    expect(WishValidators.targetPrice('120', '100'), isNotNull);
    expect(WishValidators.targetPrice('80', '100'), isNull);
    expect(WishValidators.targetPrice('80,5', '100'), isNull); // comma is OK
  });

  test('a new wish cannot have a deadline in the past', () {
    final now = DateTime(2026, 12, 13, 10);
    expect(WishValidators.deadline(DateTime(2026, 12, 12), now, isNew: true),
        isNotNull);
    expect(WishValidators.deadline(DateTime(2026, 12, 13), now, isNew: true),
        isNull);
    // editing an old, overdue wish is allowed
    expect(WishValidators.deadline(DateTime(2026, 12, 12), now, isNew: false),
        isNull);
  });

  test('title and price', () {
    expect(WishValidators.title('  '), isNotNull);
    expect(WishValidators.price('abc'), isNotNull);
    expect(WishValidators.price('0'), isNotNull);
    expect(WishValidators.price('9.99'), isNull);
  });
}
