import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/features/catalogue/data/fake_products.dart';
import 'package:wishlist_app/features/compare/data/fake_compare_repository.dart';
import 'package:wishlist_app/features/compare/state/compare_notifier.dart';

void main() {
  test('toggle adds, toggles off, and every change is saved', () async {
    final repo = FakeCompareRepository();
    final model = CompareNotifier(repo);

    await model.toggle(fakeProducts[0]);
    await model.toggle(fakeProducts[1]);
    expect(model.count, 2);
    expect(repo.saved, hasLength(2));

    await model.toggle(fakeProducts[0]); // again → removed
    expect(model.contains(fakeProducts[0].id), isFalse);
    expect(repo.saved, hasLength(1));
  });

  test('rule: at most three — the fourth is refused', () async {
    final model = CompareNotifier(FakeCompareRepository());
    for (final p in fakeProducts.take(3)) {
      await model.toggle(p);
    }

    expect(await model.toggle(fakeProducts[3]), isFalse);
    expect(model.count, 3);
  });

  test('load restores what was saved (survives a restart)', () async {
    final repo = FakeCompareRepository([fakeProducts[2]]);
    final model = CompareNotifier(repo);

    await model.load();

    expect(model.contains(fakeProducts[2].id), isTrue);
  });
}
