/// Where the signed-in token lives. Only the auth repository writes it,
/// and only ApiClient reads it (R9). Screens and repositories never see it.
abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}
