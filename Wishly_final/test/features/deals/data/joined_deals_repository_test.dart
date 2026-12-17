import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/catalogue/data/fake_product_repository.dart';
import 'package:wishlist_app/features/deals/data/joined_deals_repository.dart';
import 'package:wishlist_app/features/wishlist/data/fake_wish_repository.dart';

import '../../../fixtures/wish_builder.dart';

void main() {
  test('loads wishes, then each product; a missing product is not fatal',
      () async {
    final repo = JoinedDealsRepository(
      FakeWishRepository(seed: [
        wish('1', productId: 3, target: 10),
        wish('2', productId: 999),
      ]),
      FakeProductRepository(),
    );

    final deals = await repo.load();

    expect(deals, hasLength(2));
    expect(deals.firstWhere((d) => d.wish.id == '1').product?.id, 3);
    expect(deals.firstWhere((d) => d.wish.id == '2').product, isNull);
  });

  test('the catalogue offline → the whole load fails (screen shows Retry)',
      () async {
    final repo = JoinedDealsRepository(
      FakeWishRepository(seed: [wish('1', productId: 3)]),
      FakeProductRepository(failWith: const NoConnectionException()),
    );

    await expectLater(repo.load(), throwsA(isA<NoConnectionException>()));
  });
}
