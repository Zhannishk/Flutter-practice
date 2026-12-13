import 'package:wishlist_app/features/catalogue/data/product_cache.dart';
import 'package:wishlist_app/features/catalogue/models/product.dart';

/// The offline cache for tests: a field instead of a file.
class MemoryProductCache implements ProductCache {
  MemoryProductCache([this.saved]);

  CachedProducts? saved;

  @override
  Future<void> save(List<Product> items) async =>
      saved = (items: items, savedAt: DateTime.utc(2026, 12, 13, 9));

  @override
  Future<CachedProducts?> load() async => saved;
}
