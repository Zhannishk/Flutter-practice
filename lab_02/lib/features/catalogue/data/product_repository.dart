import '../models/product.dart';

/// What the catalogue screen gets: the items, and whether they came
/// from the offline cache (then savedAt says when they were saved).
typedef CatalogueResult = ({
  List<Product> items,
  bool fromCache,
  DateTime? savedAt,
});

/// R7: the contract the CatalogueNotifier depends on.
/// Real: HttpProductRepository. Defence / tests: FakeProductRepository.
abstract interface class ProductRepository {
  /// R22: search/filter through the API's own query, never by fetching all.
  /// [query] wins over [category]; both empty → the first page.
  Future<CatalogueResult> search({String query = '', String? category});

  Future<Product> getById(int id);
}
