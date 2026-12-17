import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/wishlist/data/fake_wish_repository.dart';
import 'package:wishlist_app/features/wishlist/screens/wishlist_screen.dart';
import 'package:wishlist_app/features/wishlist/state/wishlist_notifier.dart';

void main() {
  testWidgets('server error → error view with Retry; Retry → empty state',
      (tester) async {
    final repo = FakeWishRepository(
        seed: const [], failWith: const ServerException(500));
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => WishlistNotifier(repo),
      child: const MaterialApp(home: WishlistScreen()),
    ));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.text('Server error 500'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.text('Browse the catalogue'), findsOneWidget);
  });

  testWidgets(
      'F9: offline with a loaded list → list + banner, not an error page',
      (tester) async {
    final repo = FakeWishRepository(); // two demo wishes
    final model = WishlistNotifier(repo);
    await tester.runAsync(model.load);
    repo.failWith = const NoConnectionException();

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: model,
      child: const MaterialApp(home: WishlistScreen()),
    ));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.textContaining('Showing the last loaded list'), findsOneWidget);
    expect(find.text('MacBook Pro 14'), findsOneWidget);
    expect(find.text('No connection'), findsNothing);
  });
}
