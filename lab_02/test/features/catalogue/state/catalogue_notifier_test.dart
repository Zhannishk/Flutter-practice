import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/catalogue/data/fake_product_repository.dart';
import 'package:wishlist_app/features/catalogue/state/catalogue_notifier.dart';

void main() {
  test('load → data: items, no error, not loading', () async {
    final model = CatalogueNotifier(FakeProductRepository());

    await model.load();

    expect(model.items, isNotEmpty);
    expect(model.error, isNull);
    expect(model.loading, isFalse);
  });

  test('load → NoConnection: the error is kept, the list stays empty',
      () async {
    final model = CatalogueNotifier(
        FakeProductRepository(failWith: const NoConnectionException()));

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.items, isEmpty);
    expect(model.loading, isFalse);
  });

  test('setCategory asks the repository for that category only', () async {
    final model = CatalogueNotifier(FakeProductRepository());

    await model.setCategory('laptops');

    expect(model.items.map((p) => p.category).toSet(), {'laptops'});
  });

  test('the same search twice sends one request', () async {
    final repo = FakeProductRepository();
    final model = CatalogueNotifier(repo);

    await model.search('iphone');
    await model.search('iphone ');

    expect(repo.calls, 1);
  });
}
