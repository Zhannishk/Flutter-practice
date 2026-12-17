import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/features/catalogue/data/fake_products.dart';
import 'package:wishlist_app/features/deals/models/deal.dart';
import 'package:wishlist_app/features/deals/models/deals_summary.dart';

import '../../../fixtures/wish_builder.dart';

void main() {
  // fake product 3 = mascara, now $9.27; product 2 = MacBook, now $1813.99
  final wishes = [
    wish('a', productId: 2, price: 1999.99, target: 1500),
    wish('b', productId: 3, price: 9.99, target: 10),
    wish('c', productId: 1, bought: true), // bought → not a deal
    wish('d', productId: 99, price: 20, target: 25), // not in the catalogue
  ];
  final deals = Deal.join(wishes, fakeProducts);

  test('F5: join — bought wishes skipped, every other wish gets its product',
      () {
    expect(deals.map((d) => d.wish.id), ['b', 'd', 'a']);
    expect(deals.first.product?.id, 3);
    expect(deals[1].hasPrice, isFalse);
  });

  test('reached when today\'s price ≤ target; otherwise the gap', () {
    final mascara = deals.firstWhere((d) => d.wish.id == 'b');
    final macbook = deals.firstWhere((d) => d.wish.id == 'a');

    expect(mascara.reached, isTrue);
    expect(mascara.gap, 0);
    expect(macbook.reached, isFalse);
    expect(macbook.gap, closeTo(313.99, 0.001));
    expect(macbook.dropSinceSaved, closeTo(186.0, 0.001));
  });

  test('no price → never "reached", even under the target', () {
    final missing = deals.firstWhere((d) => d.wish.id == 'd');
    expect(missing.reached, isFalse);
    expect(missing.currentPrice, 20);
  });

  test('summary: ready count, saved so far, still to go', () {
    final s = DealsSummary(deals);
    expect(s.readyCount, 1);
    expect(s.savedSoFar, closeTo(186.72, 0.001)); // 186.00 + 0.72
    expect(s.stillToGo, closeTo(313.99, 0.001));
  });

  test('join does not change its inputs', () {
    final before = [...wishes];
    Deal.join(wishes, fakeProducts);
    expect(wishes, before);
  });

  test('thumbnail: the product photo, else the saved one, else empty', () {
    final withProduct = deals.firstWhere((d) => d.wish.id == 'b');
    expect(withProduct.thumbnail, withProduct.product?.thumbnail);

    final saved = Deal(wish: wish('x').copyWith(thumbnail: 'saved.png'));
    expect(saved.thumbnail, 'saved.png');
    expect(Deal(wish: wish('y')).thumbnail, '');
  });
}
