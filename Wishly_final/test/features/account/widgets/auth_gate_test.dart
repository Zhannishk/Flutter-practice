import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wishlist_app/core/ui/routes.dart';
import 'package:wishlist_app/features/account/data/fake_auth_repository.dart';
import 'package:wishlist_app/features/account/state/auth_notifier.dart';
import 'package:wishlist_app/features/account/widgets/auth_gate.dart';

import '../../../fakes/memory_token_store.dart';

void main() {
  testWidgets('F3: a 401 (session expired) → data cleared → the login screen',
      (tester) async {
    final store = MemoryTokenStore('token');
    final auth = AuthNotifier(FakeAuthRepository(store), signedIn: true);
    final navigator = GlobalKey<NavigatorState>();
    var cleared = false;

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp(
        navigatorKey: navigator,
        builder: (context, child) => AuthGate(
          navigatorKey: navigator,
          onSignedOut: () => cleared = true,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const Text('Catalogue'),
        onGenerateRoute: (s) => MaterialPageRoute<void>(
          builder: (_) =>
              Text(s.name == Routes.login ? 'Login screen' : 'Other'),
        ),
      ),
    ));
    expect(find.text('Catalogue'), findsOneWidget);

    unawaited(auth.sessionExpired()); // what ApiClient does on a 401
    await tester.pumpAndSettle();

    expect(find.text('Login screen'), findsOneWidget);
    expect(find.text('Catalogue'), findsNothing);
    expect(cleared, isTrue);
    expect(auth.expired, isTrue);
    expect(store.token, isNull);
  });
}
