import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/product.dart';
import 'product_cache.dart';
import 'product_repository.dart';

/// The real catalogue: dummyjson.com through [ApiClient], with an offline cache.
///   GET /products?limit=30&skip=0            (next page: skip=30, 60, …)
///   GET /products/search?q=phone&limit=30&skip=0
///   GET /products/category/laptops?limit=30&skip=0
/// Every answer carries "total" — the notifier stops asking when it has all.
///   GET /products/{id}
class HttpProductRepository implements ProductRepository {
  HttpProductRepository(this._api, this._cache);

  final ApiClient _api;
  final ProductCache _cache;

  static const pageSize = 30;

  @override
  Future<CatalogueResult> search({
    String query = '',
    String? category,
    int skip = 0,
  }) async {
    try {
      final (items, total) = await _fetch(query.trim(), category, skip);
      // only the first page is the "last good list" for offline start
      if (skip == 0) await _cache.save(items);
      return (items: items, total: total, fromCache: false, savedAt: null);
    } on NoConnectionException {
      // the next page cannot come from the cache → the honest error
      if (skip > 0) rethrow;
      // R30: offline → the last good list, flagged; no cache → honest error.
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (
        items: saved.items,
        total: saved.items.length, // nothing more to page offline
        fromCache: true,
        savedAt: saved.savedAt,
      );
    }
  }

  Future<(List<Product>, int)> _fetch(
      String query, String? category, int skip) async {
    final limit = {'limit': '$pageSize', 'skip': '$skip'};
    final (path, params) = query.isNotEmpty
        ? ('/products/search', {...limit, 'q': query})
        : category != null
            ? ('/products/category/$category', limit)
            : ('/products', limit);
    final json = await _api.get(path, query: params);
    return _parse('products', () {
      final map = json as Map<String, dynamic>;
      final list = map['products'] as List<dynamic>;
      final items = [
        for (var i = 0; i < list.length; i++)
          _parse('products[$i]',
              () => Product.fromJson(list[i] as Map<String, dynamic>)),
      ];
      // "total" is a number in dummyjson; if it is missing, no more pages
      final total = (map['total'] as num?)?.toInt() ?? skip + items.length;
      return (items, total);
    });
  }

  @override
  Future<Product> getById(int id) async {
    final json = await _api.get('/products/$id');
    return _parse(
        'products/$id', () => Product.fromJson(json as Map<String, dynamic>));
  }

  /// R15: the server broke the contract → our own exception with the
  /// resource and the field in the message, never a red screen.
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
