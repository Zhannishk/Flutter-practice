import '../models/profile.dart';

/// Sign-in contract. Real: dummyjson /auth/login. Defence: a fake.
abstract interface class AuthRepository {
  /// Throws RequestException(400, 'Invalid credentials') on a wrong password.
  Future<Profile> signIn(String username, String password);

  /// Deletes the token from secure storage.
  Future<void> signOut();
}
