/// Sign-in and sign-out. The implementation writes the token to TokenStore, never to a screen.
abstract interface class AuthRepository {
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
}
