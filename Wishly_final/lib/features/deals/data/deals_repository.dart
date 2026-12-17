import '../models/deal.dart';

/// R7: where the deals come from. Real: JoinedDealsRepository (built from
/// the wishlist and catalogue repositories). Tests: FakeDealsRepository.
abstract interface class DealsRepository {
  Future<List<Deal>> load();
}
