import '../../../core/api/api_exception.dart';
import '../models/product.dart';
import 'fake_products.dart';
import 'product_repository.dart';

/// R7: deterministic, no network, and can fail on demand:
///   repo.failWith = const NoConnectionException();
class FakeProductRepository implements ProductRepository {
  FakeProductRepository({
    List<Product>? items,
    this.delay = Duration.zero,
    this.failWith,
  }) : _items = items ?? fakeProducts;

  final List<Product> _items;
  Duration delay;
  ApiException? failWith;

  /// How many times search() was called (tests check debounce / double taps).
  int calls = 0;

  @override
  Future<CatalogueResult> search({String query = '', String? category}) async {
    calls++;
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
    final q = query.trim().toLowerCase();
    final found = [
      for (final p in _items)
        if ((q.isEmpty || p.title.toLowerCase().contains(q)) &&
            (q.isNotEmpty || category == null || p.category == category))
          p,
    ];
    return (items: found, fromCache: false, savedAt: null);
  }

  @override
  Future<Product> getById(int id) async {
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
    for (final p in _items) {
      if (p.id == id) return p;
    }
    throw const NotFoundException();
  }
}
