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

  test('F4: loadMore appends the next page until the total is reached',
      () async {
    final repo = FakeProductRepository(pageSize: 20); // 50 fake products
    final model = CatalogueNotifier(repo);

    await model.load();
    expect(model.items, hasLength(20));
    expect(model.hasMore, isTrue);

    await model.loadMore();
    await model.loadMore();
    expect(model.items, hasLength(50));
    expect(model.items.map((p) => p.id).toSet(), hasLength(50)); // no dupes
    expect(model.hasMore, isFalse);

    await model.loadMore(); // nothing left → no request
    expect(repo.calls, 3);
  });

  test('F4: a failed next page keeps the list and remembers the error',
      () async {
    final repo = FakeProductRepository(pageSize: 20);
    final model = CatalogueNotifier(repo);
    await model.load();

    repo.failWith = const NoConnectionException();
    await model.loadMore();

    expect(model.items, hasLength(20));
    expect(model.moreError, isA<NoConnectionException>());
    expect(model.error, isNull);
  });
}
