import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/board.dart';
import 'board_repository.dart';

/// MockAPI.io resource `boards`, same rules as wishes:
///   GET /boards → 200 · POST /boards → 201 · PUT /boards/{id} → 200
///   DELETE /boards/{id} → 200
class HttpBoardRepository implements BoardRepository {
  HttpBoardRepository(this._api, {required String basePath})
      : _path = '$basePath/boards';

  final ApiClient _api;
  final String _path;

  @override
  Future<List<Board>> getAll() async {
    final json = await _api.get(_path);
    return _parse('boards', () {
      final list = json as List<dynamic>;
      return [
        for (var i = 0; i < list.length; i++)
          _parse('boards[$i]',
              () => Board.fromJson(list[i] as Map<String, dynamic>)),
      ];
    });
  }

  @override
  Future<Board> create(Board draft) async {
    final body = draft.toJson()..remove('id'); // the server picks the id
    final json = await _api.post(_path, body);
    return _parse(
        'POST boards', () => Board.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<Board> update(Board board) async {
    final json = await _api.put('$_path/${board.id}', board.toJson());
    return _parse('PUT boards/${board.id}',
        () => Board.fromJson(json as Map<String, dynamic>));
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
