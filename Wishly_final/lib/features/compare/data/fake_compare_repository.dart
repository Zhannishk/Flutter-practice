import '../../catalogue/models/product.dart';
import 'compare_repository.dart';

/// In memory, deterministic: for tests and USE_FAKES=true.
class FakeCompareRepository implements CompareRepository {
  FakeCompareRepository([List<Product> initial = const []])
      : saved = [...initial];

  /// What the "disk" holds — tests read it to prove save() was called.
  List<Product> saved;

  @override
  Future<List<Product>> load() async => [...saved];

  @override
  Future<void> save(List<Product> products) async => saved = [...products];
}
