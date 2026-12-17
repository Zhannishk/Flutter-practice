import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/wishlist/data/fake_wish_repository.dart';
import 'package:wishlist_app/features/wishlist/models/wish.dart';
import 'package:wishlist_app/features/wishlist/models/wish_status.dart';
import 'package:wishlist_app/features/wishlist/state/wishlist_notifier.dart';

Wish _draft(int productId, String title) => Wish.draft(
    productId: productId, title: title, price: 10, now: DateTime(2026, 12, 13));

void main() {
  test('load → data, sorted by title without mutating the server order',
      () async {
    final repo = FakeWishRepository(seed: [
      _draft(1, 'Zebra').copyWith(id: '1'),
      _draft(2, 'apple').copyWith(id: '2'),
    ]);
    final model = WishlistNotifier(repo);

    await model.load();

    expect(model.visible.map((w) => w.title), ['apple', 'Zebra']);
    expect(model.count, 2);
    expect(model.error, isNull);
  });

  test('load → NoConnection: error kept, not loading', () async {
    final model = WishlistNotifier(FakeWishRepository(
        seed: const [], failWith: const NoConnectionException()));

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('rule: a product cannot be added twice', () async {
    final repo = FakeWishRepository(seed: const []);
    final model = WishlistNotifier(repo);

    await model.create(_draft(5, 'Sofa'));

    await expectLater(
        model.create(_draft(5, 'Sofa again')),
        throwsA(
            isA<RequestException>().having((e) => e.status, 'status', 409)));
    expect(model.count, 1);
    expect(repo.createCalls, 1);
  });

  test('a double tap on Save sends ONE request (R26)', () async {
    final repo = FakeWishRepository(
        seed: const [], delay: const Duration(milliseconds: 10));
    final model = WishlistNotifier(repo);

    final first = model.create(_draft(1, 'Phone'));
    final second = model.create(_draft(1, 'Phone'));
    await Future.wait([first, second]);

    expect(repo.createCalls, 1);
    expect(model.count, 1);
  });

  test('create puts the SERVER item (with its id) into the list', () async {
    final model = WishlistNotifier(FakeWishRepository(seed: const []));

    final saved = await model.create(_draft(1, 'Phone'));

    expect(saved.id, isNotEmpty);
    expect(model.visible.single.id, saved.id);
  });

  test('a failed delete keeps the item and throws to the screen', () async {
    final repo =
        FakeWishRepository(seed: [_draft(1, 'Phone').copyWith(id: '1')]);
    final model = WishlistNotifier(repo);
    await model.load();

    repo.failWith = const ServerException(500);
    await expectLater(model.delete('1'), throwsA(isA<ServerException>()));

    expect(model.count, 1);
    expect(model.isDeleting('1'), isFalse);
  });

  test('a successful delete removes the item', () async {
    final repo =
        FakeWishRepository(seed: [_draft(1, 'Phone').copyWith(id: '1')]);
    final model = WishlistNotifier(repo);
    await model.load();

    await model.delete('1');

    expect(model.count, 0);
  });

  test('filter chips: only the chosen status, server order untouched',
      () async {
    final repo = FakeWishRepository(seed: [
      _draft(1, 'Phone').copyWith(id: '1', bought: true),
      _draft(2, 'Desk').copyWith(id: '2'),
    ]);
    final model = WishlistNotifier(repo);
    await model.load();

    model.setFilter(WishStatus.bought);

    expect(
        model.filtered(DateTime(2026, 12, 13)).map((w) => w.title), ['Phone']);
    expect(model.count, 2);
  });

  test('F9: offline after a good load → the last list stays + the error',
      () async {
    final repo =
        FakeWishRepository(seed: [_draft(1, 'Phone').copyWith(id: '1')]);
    final model = WishlistNotifier(repo);
    await model.load();

    repo.failWith = const NoConnectionException();
    await model.load();

    expect(model.count, 1);
    expect(model.error, isA<NoConnectionException>());
  });

  test('F10: editing a wish deleted on the server → 404, it leaves the list',
      () async {
    final repo =
        FakeWishRepository(seed: [_draft(1, 'Phone').copyWith(id: '1')]);
    final model = WishlistNotifier(repo);
    await model.load();
    await repo.delete('1'); // someone deleted it elsewhere

    await expectLater(model.update(model.visible.single.copyWith(title: 'New')),
        throwsA(isA<NotFoundException>()));
    expect(model.count, 0);
  });
}
