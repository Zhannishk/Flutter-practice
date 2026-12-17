import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/boards/data/fake_board_repository.dart';
import 'package:wishlist_app/features/boards/screens/boards_screen.dart';
import 'package:wishlist_app/features/boards/state/boards_notifier.dart';
import 'package:wishlist_app/features/wishlist/data/fake_wish_repository.dart';
import 'package:wishlist_app/features/wishlist/state/wishlist_notifier.dart';

Future<void> _pump(WidgetTester tester, FakeBoardRepository boards,
    WishlistNotifier wishlist) async {
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => BoardsNotifier(boards)),
      ChangeNotifierProvider.value(value: wishlist),
    ],
    child: const MaterialApp(home: BoardsScreen()),
  ));
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  testWidgets('boards with their wish counts (the join on screen)',
      (tester) async {
    // the demo wishes: one on board 1, one on board 2
    final wishlist = WishlistNotifier(FakeWishRepository());
    await tester.runAsync(wishlist.load);

    await _pump(tester, FakeBoardRepository(), wishlist);

    expect(find.text('Birthday'), findsOneWidget);
    expect(find.text('Dorm'), findsOneWidget);
    expect(find.textContaining('1 wish'), findsNWidgets(2));
  });

  testWidgets('500 → the status and Retry', (tester) async {
    final wishlist = WishlistNotifier(FakeWishRepository(seed: const []));
    await _pump(tester,
        FakeBoardRepository(failWith: const ServerException(500)), wishlist);

    expect(find.text('Server error 500'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
