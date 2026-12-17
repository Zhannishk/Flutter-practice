import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/catalogue/data/fake_products.dart';
import 'package:wishlist_app/features/deals/data/fake_deals_repository.dart';
import 'package:wishlist_app/features/deals/models/deal.dart';
import 'package:wishlist_app/features/deals/state/deals_notifier.dart';

import '../../../fixtures/wish_builder.dart';

void main() {
  test('load → data and the ready count', () async {
    final deals =
        Deal.join([wish('1', productId: 3, target: 10)], fakeProducts);
    final model = DealsNotifier(FakeDealsRepository(deals: deals));

    await model.load();

    expect(model.items, hasLength(1));
    expect(model.readyCount, 1);
    expect(model.error, isNull);
  });

  test('load → NoConnection: the error is kept, not loading', () async {
    final model = DealsNotifier(
        FakeDealsRepository(failWith: const NoConnectionException()));

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });
}
