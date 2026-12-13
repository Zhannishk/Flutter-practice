import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/product.dart';
import 'product_cache.dart';
import 'product_repository.dart';

/// The real catalogue: dummyjson.com through [ApiClient], with an offline cache.
///   GET /products?limit=30
///   GET /products/search?q=phone&limit=30
///   GET /products/category/laptops?limit=30
///   GET /products/{id}
class HttpProductRepository implements ProductRepository {
  HttpProductRepository(this._api, this._cache);

  final ApiClient _api;
  final ProductCache _cache;

  static const pageSize = 30;

  @override
  Future<CatalogueResult> search({String query = '', String? category}) async {
    try {
      final fresh = await _fetch(query.trim(), category);
      await _cache.save(fresh);
      return (items: fresh, fromCache: false, savedAt: null);
    } on NoConnectionException {
      // R30: offline → the last good list, flagged; no cache → honest error.
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved.items, fromCache: true, savedAt: saved.savedAt);
    }
  }

  Future<List<Product>> _fetch(String query, String? category) async {
    final limit = {'limit': '$pageSize'};
    final (path, params) = query.isNotEmpty
        ? ('/products/search', {...limit, 'q': query})
        : category != null
            ? ('/products/category/$category', limit)
            : ('/products', limit);
    final json = await _api.get(path, query: params);
    return _parse('products', () {
      final list = (json as Map<String, dynamic>)['products'] as List<dynamic>;
      return [
        for (var i = 0; i < list.length; i++)
          _parse('products[$i]',
              () => Product.fromJson(list[i] as Map<String, dynamic>)),
      ];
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
