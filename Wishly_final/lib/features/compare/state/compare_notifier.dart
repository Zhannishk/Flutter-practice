import 'package:flutter/foundation.dart';

import '../../catalogue/models/product.dart';
import '../data/compare_repository.dart';
import '../models/comparison.dart';

/// R17: the products picked for comparison. Every change is saved through
/// the repository, so the comparison survives a restart.
class CompareNotifier extends ChangeNotifier {
  CompareNotifier(this._repo);

  final CompareRepository _repo;

  Comparison _comparison = const Comparison([]);

  Comparison get comparison => _comparison;
  int get count => _comparison.count;
  bool contains(int productId) => _comparison.contains(productId);

  /// Reads the saved list. The first notify comes after an await, so this
  /// is safe to start from a Provider's create.
  Future<void> load() async {
    final products = await _repo.load();
    _comparison = Comparison(products);
    notifyListeners();
  }

  /// Adds the product, or removes it if it is already there.
  /// Returns false when the comparison is full (the screen says why).
  Future<bool> toggle(Product product) async {
    if (contains(product.id)) {
      await remove(product.id);
      return true;
    }
    if (_comparison.isFull) return false;
    await _set([..._comparison.products, product]);
    return true;
  }

  Future<void> remove(int productId) => _set([
        for (final p in _comparison.products)
          if (p.id != productId) p,
      ]);

  Future<void> clear() => _set(const []);

  Future<void> _set(List<Product> products) async {
    _comparison = _comparison.copyWith(products: products);
    notifyListeners();
    await _repo.save(products);
  }
}
