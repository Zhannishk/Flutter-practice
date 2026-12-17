import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/features/catalogue/data/fake_products.dart';
import 'package:wishlist_app/features/compare/models/comparison.dart';

void main() {
  // fakeProducts[0] = iPhone 9 ($477.85, ★4.69), [1] = MacBook ($1813.99, ★4.57)
  final iphone = fakeProducts[0];
  final macbook = fakeProducts[1];

  test('the cheaper and the better-rated column win their rows', () {
    final c = Comparison([macbook, iphone]);
    final price = c.rows.firstWhere((r) => r.label == 'Price');
    final rating = c.rows.firstWhere((r) => r.label == 'Rating');

    expect(price.best, 1); // iPhone is cheaper
    expect(rating.best, 1); // and rated higher
    expect(c.cheapest, iphone);
  });

  test('one product → nothing is highlighted', () {
    final c = Comparison([iphone]);
    expect(c.rows.every((r) => r.best == null), isTrue);
    expect(c.cheapest, isNull);
  });

  test('equal values → nobody wins the row', () {
    final c = Comparison([iphone, iphone.copyWith(title: 'Same iPhone')]);
    expect(c.rows.firstWhere((r) => r.label == 'Price').best, isNull);
  });

  test('isFull at three products', () {
    expect(Comparison(fakeProducts.take(3).toList()).isFull, isTrue);
    expect(Comparison(fakeProducts.take(2).toList()).isFull, isFalse);
  });
}
