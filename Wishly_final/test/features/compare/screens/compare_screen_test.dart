import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wishlist_app/features/catalogue/data/fake_products.dart';
import 'package:wishlist_app/features/compare/data/fake_compare_repository.dart';
import 'package:wishlist_app/features/compare/screens/compare_screen.dart';
import 'package:wishlist_app/features/compare/state/compare_notifier.dart';

Future<void> _pump(WidgetTester tester, CompareNotifier model) async {
  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: model,
    child: const MaterialApp(home: CompareScreen()),
  ));
}

void main() {
  testWidgets('empty → a sentence and an action', (tester) async {
    await _pump(tester, CompareNotifier(FakeCompareRepository()));

    expect(find.textContaining('Nothing to compare'), findsOneWidget);
    expect(find.text('Browse the catalogue'), findsOneWidget);
  });

  testWidgets('F6: ≥ 600 px → a table; the cheaper price is marked',
      (tester) async {
    final model = CompareNotifier(
        FakeCompareRepository([fakeProducts[0], fakeProducts[1]]));
    await tester.runAsync(model.load);
    await _pump(tester, model); // the test window is 800 px wide

    expect(find.byType(Table), findsOneWidget);
    expect(find.text('\$477.85  ✓'), findsOneWidget);
  });

  testWidgets('F6: < 600 px → cards, no table', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final model = CompareNotifier(
        FakeCompareRepository([fakeProducts[0], fakeProducts[1]]));
    await tester.runAsync(model.load);
    await _pump(tester, model);

    expect(find.byType(Table), findsNothing);
    expect(find.byType(InputChip), findsNWidgets(2));
  });
}
