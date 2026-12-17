import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_store.dart';

/// R29: the token lives in flutter_secure_storage only — never in
/// shared_preferences (plain XML / plist anyone with a backup can read).
class SecureStore implements TokenStore {
  SecureStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;
  static const _key = 'token';

  @override
  Future<void> saveToken(String token) =>
      _storage.write(key: _key, value: token);

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
