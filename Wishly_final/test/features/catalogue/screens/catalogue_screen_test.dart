import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/catalogue/data/fake_product_repository.dart';
import 'package:wishlist_app/features/catalogue/screens/catalogue_screen.dart';
import 'package:wishlist_app/features/catalogue/state/catalogue_notifier.dart';
import 'package:wishlist_app/features/compare/data/fake_compare_repository.dart';
import 'package:wishlist_app/features/compare/state/compare_notifier.dart';
import 'package:wishlist_app/features/wishlist/data/fake_wish_repository.dart';
import 'package:wishlist_app/features/wishlist/state/wishlist_notifier.dart';

Widget _host(FakeProductRepository repo) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CatalogueNotifier(repo)),
        ChangeNotifierProvider(
            create: (_) =>
                WishlistNotifier(FakeWishRepository(seed: const []))),
        ChangeNotifierProvider(
            create: (_) => CompareNotifier(FakeCompareRepository())),
      ],
      child: const MaterialApp(home: CatalogueScreen()),
    );

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  testWidgets('offline → error view with Retry; Retry → the list (R35)',
      (tester) async {
    final repo = FakeProductRepository(failWith: const NoConnectionException());
    await tester.pumpWidget(_host(repo));
    await _settle(tester);

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.failWith = null; // the network is back
    await tester.tap(find.text('Retry'));
    await _settle(tester);

    expect(find.text('No connection'), findsNothing);
    expect(find.text('iPhone 9'), findsOneWidget);
  });

  testWidgets('ServerException(503) → the status is in the text',
      (tester) async {
    final repo = FakeProductRepository(failWith: const ServerException(503));
    await tester.pumpWidget(_host(repo));
    await _settle(tester);

    expect(find.text('Server error 503'), findsOneWidget);
  });

  testWidgets('F6: usable with the largest system font (no overflow)',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(_host(FakeProductRepository()));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('iPhone 9'), findsOneWidget);
  });
}
