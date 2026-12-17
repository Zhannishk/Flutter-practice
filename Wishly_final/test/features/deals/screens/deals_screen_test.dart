import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/catalogue/data/fake_products.dart';
import 'package:wishlist_app/features/deals/data/fake_deals_repository.dart';
import 'package:wishlist_app/features/deals/models/deal.dart';
import 'package:wishlist_app/features/deals/screens/deals_screen.dart';
import 'package:wishlist_app/features/deals/state/deals_notifier.dart';

import '../../../fixtures/wish_builder.dart';

void main() {
  testWidgets('503 → the status and Retry; Retry → "Buy now"', (tester) async {
    final repo = FakeDealsRepository(
      deals: Deal.join([wish('1', productId: 3, target: 10)], fakeProducts),
      failWith: const ServerException(503),
    );
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => DealsNotifier(repo),
      child: const MaterialApp(home: DealsScreen()),
    ));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.text('Server error 503'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.text('Buy now ✓'), findsOneWidget);
    expect(find.text('ready to buy'), findsOneWidget);
  });
}
