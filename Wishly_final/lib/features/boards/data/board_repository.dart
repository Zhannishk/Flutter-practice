import '../models/board.dart';

/// R7: the second collection — full CRUD on our MockAPI project.
abstract interface class BoardRepository {
  Future<List<Board>> getAll();

  /// Returns the board AS THE SERVER SAVED IT (with its new id).
  Future<Board> create(Board draft);
  Future<Board> update(Board board);
  Future<void> delete(String id);
}
