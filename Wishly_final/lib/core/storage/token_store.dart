/// The contract for "where the token lives" (R29).
/// Real: SecureStore (Keychain / Keystore). Tests: an in-memory fake.
/// Only ApiClient talks to it — no repository and no screen ever sees the token (R9).
abstract interface class TokenStore {
  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> clear();
}
