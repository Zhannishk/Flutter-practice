import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    // arrange: a model that already failed with NoConnection
    final repo = FakeUserRepository(fail: true);
    final model = UsersModel(repo);
    await model.load();

    await tester.pumpWidget(MaterialApp(
      home: ChangeNotifierProvider.value(
        value: model,
        child: const UsersScreen(),
      ),
    ));

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // act: tap Retry while the "network" takes 100 ms
    repo.delay = const Duration(milliseconds: 100);
    await tester.tap(find.text('Retry'));
    await tester.pump(); // one frame: loading = true

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // let the fake finish: still offline → the error view comes back
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('No connection'), findsOneWidget);
  });
}
