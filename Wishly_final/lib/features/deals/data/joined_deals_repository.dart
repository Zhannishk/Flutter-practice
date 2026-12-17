import '../../../core/api/api_exception.dart';
import '../../catalogue/data/product_repository.dart';
import '../../catalogue/models/product.dart';
import '../../wishlist/data/wish_repository.dart';
import '../models/deal.dart';
import 'deals_repository.dart';

/// F5: talks to BOTH resources through their own repositories — no HTTP
/// here. 1) all wishes from MockAPI, 2) the current product for each one
/// from dummyjson, in parallel, 3) Deal.join in the model.
/// Works with the Http… and the Fake… repositories alike, so USE_FAKES
/// needs no separate Deals fake.
class JoinedDealsRepository implements DealsRepository {
  JoinedDealsRepository(this._wishes, this._products);

  final WishRepository _wishes;
  final ProductRepository _products;

  @override
  Future<List<Deal>> load() async {
    final wishes = await _wishes.getAll();
    final ids = {
      for (final w in wishes)
        if (!w.bought) w.productId,
    };
    final products = await Future.wait([for (final id in ids) _product(id)]);
    return Deal.join(wishes, [
      for (final p in products)
        if (p != null) p,
    ]);
  }

  /// A product deleted from the catalogue is not an error for the whole
  /// screen: that one deal shows "price unavailable". Any other failure
  /// (offline, 5xx) fails the load — the screen shows it with Retry.
  Future<Product?> _product(int id) async {
    try {
      return await _products.getById(id);
    } on NotFoundException {
      return null;
    }
  }
}
