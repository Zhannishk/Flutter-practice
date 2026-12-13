import '../../../core/api/api_exception.dart';
import '../../../core/storage/token_store.dart';
import '../models/profile.dart';
import 'auth_repository.dart';

/// For USE_FAKES=true (the defence machine has no network).
/// Same demo account as dummyjson: emilys / emilyspass.
/// It writes a fake token so "opens signed in after a restart" works offline.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._store, {this.delay = Duration.zero});

  final TokenStore _store;
  final Duration delay;

  static const demoUser = 'emilys';
  static const demoPassword = 'emilyspass';

  @override
  Future<Profile> signIn(String username, String password) async {
    await Future<void>.delayed(delay);
    if (username != demoUser || password != demoPassword) {
      throw const RequestException(400, 'Invalid credentials');
    }
    await _store.saveToken('fake-token');
    return const Profile(
      id: 1,
      username: demoUser,
      email: 'emily.johnson@x.dummyjson.com',
      firstName: 'Emily',
      lastName: 'Johnson',
    );
  }

  @override
  Future<void> signOut() => _store.clear();
}
