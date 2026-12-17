import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/wish.dart';
import 'wish_repository.dart';

/// R8: MockAPI.io resource `wishes`.
///   GET    /api/v1/wishes        → 200 [ ... ]
///   GET    /api/v1/wishes/{id}   → 200 { ... }   (404 if gone)
///   POST   /api/v1/wishes        → 201 { ...with id }   Content-Type: application/json
///   PUT    /api/v1/wishes/{id}   → 200 { ... }
///   DELETE /api/v1/wishes/{id}   → 200 (or 204)
/// Content-Type and the expected status codes are set by ApiClient.
class HttpWishRepository implements WishRepository {
  HttpWishRepository(this._api, {required String basePath})
      : _path = '$basePath/wishes';

  final ApiClient _api;
  final String _path;

  @override
  Future<List<Wish>> getAll() async {
    final json = await _api.get(_path);
    return _parse('wishes', () {
      final list = json as List<dynamic>;
      return [
        for (var i = 0; i < list.length; i++)
          _parse('wishes[$i]',
              () => Wish.fromJson(list[i] as Map<String, dynamic>)),
      ];
    });
  }

  @override
  Future<Wish> getById(String id) async {
    final json = await _api.get('$_path/$id');
    return _parse(
        'wishes/$id', () => Wish.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<Wish> create(Wish draft) async {
    // the server picks the id
    final body = draft.toJson()..remove('id');
    final json = await _api.post(_path, body);
    return _parse(
        'POST wishes', () => Wish.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<Wish> update(Wish wish) async {
    final json = await _api.put('$_path/${wish.id}', wish.toJson());
    return _parse('PUT wishes/${wish.id}',
        () => Wish.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  /// R15: a broken field → BadResponseException naming resource and field.
  T _parse<T>(String resource, T Function() parse) {
    try {
      return parse();
    } on BadResponseException {
      rethrow;
    } on TypeError catch (e) {
      throw BadResponseException('$resource: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$resource: ${e.message}');
    }
  }
}
