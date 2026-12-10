import 'package:travel_planner/core/storage/token_store.dart';

/// Keeps the token in memory. Used by the fakes and by the tests.
final class InMemoryTokenStore implements TokenStore {
  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async {
    _token = token;
  }

  @override
  Future<void> clear() async {
    _token = null;
  }
}
