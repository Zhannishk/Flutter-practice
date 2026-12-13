import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/account/data/fake_auth_repository.dart';
import 'package:wishlist_app/features/account/state/auth_notifier.dart';

import '../../../fakes/memory_token_store.dart';

void main() {
  test('wrong password → the server error, still signed out', () async {
    final store = MemoryTokenStore();
    final auth = AuthNotifier(FakeAuthRepository(store), signedIn: false);

    final ok = await auth.signIn('emilys', 'wrong-pass');

    expect(ok, isFalse);
    expect(auth.signedIn, isFalse);
    expect(auth.error, isA<RequestException>());
    expect(store.token, isNull);
  });

  test('right password → signed in, token stored; sign out deletes it',
      () async {
    final store = MemoryTokenStore();
    final auth = AuthNotifier(FakeAuthRepository(store), signedIn: false);

    expect(await auth.signIn('emilys', 'emilyspass'), isTrue);
    expect(auth.signedIn, isTrue);
    expect(store.token, isNotNull);

    await auth.signOut();
    expect(auth.signedIn, isFalse);
    expect(store.token, isNull);
  });
}
