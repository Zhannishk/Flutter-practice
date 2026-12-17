import '../../../core/api/api_exception.dart';
import '../models/deal.dart';
import 'deals_repository.dart';

/// Deterministic deals for widget tests; fails on demand.
class FakeDealsRepository implements DealsRepository {
  FakeDealsRepository({this.deals = const [], this.failWith});

  List<Deal> deals;
  ApiException? failWith;

  @override
  Future<List<Deal>> load() async {
    await Future<void>.delayed(Duration.zero);
    final failure = failWith;
    if (failure != null) throw failure;
    return deals;
  }
}
