import '../../../core/api/api_exception.dart';
import '../models/priority.dart';
import '../models/wish.dart';
import 'wish_repository.dart';

/// R7: an in-memory "server". Deterministic ids ("1", "2", …) and it
/// can fail on demand: `repo.failWith = const ServerException(500);`
class FakeWishRepository implements WishRepository {
  FakeWishRepository({
    List<Wish>? seed,
    this.delay = Duration.zero,
    this.failWith,
  }) {
    for (final w in seed ?? demoWishes(DateTime.now())) {
      _items[w.id] = w;
      final n = int.tryParse(w.id) ?? 0;
      if (n >= _nextId) _nextId = n + 1;
    }
  }

  final _items = <String, Wish>{};
  int _nextId = 1;
  Duration delay;
  ApiException? failWith;

  /// How many requests reached the "server" (a double tap must send ONE).
  int createCalls = 0;
  int deleteCalls = 0;

  static List<Wish> demoWishes(DateTime now) => [
        Wish(
          id: '1',
          productId: 2,
          title: 'MacBook Pro 14',
          price: 1813.99,
          targetPrice: 1500,
          priority: Priority.high,
          deadline: DateTime(now.year, now.month, now.day + 45),
          bought: false,
          note: 'For the diploma project',
          boardId: '2',
        ),
        Wish(
          id: '2',
          productId: 3,
          title: 'Essence Mascara Lash Princess',
          price: 9.27,
          targetPrice: 10,
          priority: Priority.low,
          deadline: DateTime(now.year, now.month, now.day + 3),
          bought: false,
          boardId: '1',
        ),
      ];

  Future<void> _network() async {
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }

  @override
  Future<List<Wish>> getAll() async {
    await _network();
    return _items.values.toList();
  }

  @override
  Future<Wish> getById(String id) async {
    await _network();
    return _items[id] ?? (throw const NotFoundException());
  }

  @override
  Future<Wish> create(Wish draft) async {
    createCalls++;
    await _network();
    final saved = draft.copyWith(id: '${_nextId++}');
    _items[saved.id] = saved;
    return saved;
  }

  @override
  Future<Wish> update(Wish wish) async {
    await _network();
    if (!_items.containsKey(wish.id)) throw const NotFoundException();
    _items[wish.id] = wish;
    return wish;
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await _network();
    if (_items.remove(id) == null) throw const NotFoundException();
  }
}
