import '../../../core/api/api_exception.dart';
import '../models/board.dart';
import 'board_repository.dart';

/// An in-memory "server" for tests and USE_FAKES=true; fails on demand.
class FakeBoardRepository implements BoardRepository {
  FakeBoardRepository({
    List<Board>? seed,
    this.delay = Duration.zero,
    this.failWith,
  }) {
    for (final b in seed ?? demoBoards) {
      _items[b.id] = b;
      final n = int.tryParse(b.id) ?? 0;
      if (n >= _nextId) _nextId = n + 1;
    }
  }

  final _items = <String, Board>{};
  int _nextId = 1;
  Duration delay;
  ApiException? failWith;
  int createCalls = 0;

  static final demoBoards = [
    Board(
      id: '1',
      name: 'Birthday',
      emoji: '🎂',
      createdAt: DateTime.utc(2026, 12, 1),
      description: 'Things I would like as a gift',
    ),
    Board(
      id: '2',
      name: 'Dorm',
      emoji: '🏠',
      createdAt: DateTime.utc(2026, 12, 5),
    ),
  ];

  Future<void> _network() async {
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }

  @override
  Future<List<Board>> getAll() async {
    await _network();
    return _items.values.toList();
  }

  @override
  Future<Board> create(Board draft) async {
    createCalls++;
    await _network();
    final saved = draft.copyWith(id: '${_nextId++}');
    _items[saved.id] = saved;
    return saved;
  }

  @override
  Future<Board> update(Board board) async {
    await _network();
    if (!_items.containsKey(board.id)) throw const NotFoundException();
    _items[board.id] = board;
    return board;
  }

  @override
  Future<void> delete(String id) async {
    await _network();
    if (_items.remove(id) == null) throw const NotFoundException();
  }
}
