import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/features/catalogue/models/product.dart';

import '../../../fixtures/json_fixtures.dart';

void main() {
  group('Product.fromJson (R13, R14)', () {
    test('a valid object, with its nested objects', () {
      final p = Product.fromJson(productJson());

      expect(p.id, 1);
      expect(p.price, 9.99);
      expect(p.dimensions.width, 23.17); // nested object
      expect(p.reviews.single.rating, 2); // nested list
      expect(p.reviews.single.date, DateTime.utc(2025, 4, 30, 9, 41, 2, 53));
      expect(p.brand, 'Essence');
    });

    test('a number sent as int still becomes a double', () {
      final json = productJson()..['price'] = 10;
      expect(Product.fromJson(json).price, 10.0);
    });

    test('no "brand" in JSON → brand is null, not a crash', () {
      final json = productJson()..remove('brand');
      expect(Product.fromJson(json).brand, isNull);
    });

    test('a wrong type → TypeError that names the field', () {
      final json = productJson()..['price'] = '9.99';
      expect(
        () => Product.fromJson(json),
        throwsA(isA<TypeError>()
            .having((e) => e.toString(), 'message', contains('price'))),
      );
    });

    test('toJson → fromJson round-trips', () {
      final p = Product.fromJson(productJson());
      expect(Product.fromJson(p.toJson()), p);
    });
  });

  test('finalPrice is derived in the model (R16)', () {
    final p = Product.fromJson(productJson()); // 9.99 − 7.17 %
    expect(p.finalPrice, 9.27);
    expect(p.hasDiscount, isTrue);
  });
}
