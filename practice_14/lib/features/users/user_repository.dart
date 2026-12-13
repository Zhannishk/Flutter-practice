import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

/// The contract UsersModel depends on. It never knows which one it got.
abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

/// The real one: talks to the network through [ApiClient].
class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  /// The server broke the contract (wrong type, bad number) →
  /// our own exception, not a crash.
  T _parse<T>(String path, T Function() parse) {
    try {
      return parse();
    } on TypeError catch (e) {
      throw BadResponseException('$path: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$path: $e');
    } on RangeError catch (e) {
      throw BadResponseException('$path: $e');
    }
  }

  Future<List<User>> _fetch() async {
    final json = await _api.get('/users');
    return _parse(
      'users',
      () => [
        for (final item in json as List<dynamic>)
          User.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    } on Exception catch (e) {
      if (e is ApiException) rethrow;
      throw BadResponseException('Storage: $e');
    }
  }

  @override
  Future<User> getById(int id) async {
    final json = await _api.get('/users/$id');
    return _parse(
        'users/$id', () => User.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<User> create(User draft) async {
    final json = await _api.post('/users', draft.toJson());
    return _parse(
        'POST users', () => User.fromJson(json as Map<String, dynamic>));
  }
}
