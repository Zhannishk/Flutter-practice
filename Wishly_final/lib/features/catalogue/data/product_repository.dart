import '../models/product.dart';

/// What the catalogue screen gets: one page of items, how many exist in
/// total (for infinite scroll), and whether they came from the offline
/// cache (then savedAt says when they were saved).
typedef CatalogueResult = ({
  List<Product> items,
  int total,
  bool fromCache,
  DateTime? savedAt,
});

/// R7: the contract the CatalogueNotifier depends on.
/// Real: HttpProductRepository. Defence / tests: FakeProductRepository.
abstract interface class ProductRepository {
  /// R22 / F4: search, filter and PAGE through the API's own query
  /// (`limit` + `skip`), never by fetching everything.
  /// [query] wins over [category]; both empty → all products.
  Future<CatalogueResult> search({
    String query = '',
    String? category,
    int skip = 0,
  });

  Future<Product> getById(int id);
}
