import 'package:travel_planner/features/catalogue/models/country.dart';

/// Read-only access to the public catalogue.
abstract interface class CountryRepository {
  /// Countries whose name contains [query]. An empty query returns the full list.
  Future<List<Country>> search(String query);
}
