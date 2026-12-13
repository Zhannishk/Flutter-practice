/// The contract for "where the token lives".
/// Real: [SecureStore] (Keychain / Keystore). In tests: an in-memory fake.
abstract interface class TokenStore {
  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> clear();
}
