import '../../catalogue/models/product.dart';

/// Where the products picked for comparison are kept between launches.
/// Real: FileCompareRepository (a JSON file). Tests / defence: the fake.
abstract interface class CompareRepository {
  Future<List<Product>> load();
  Future<void> save(List<Product> products);
}
