import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/api/api_response.dart';
import 'package:travel_planner/features/catalogue/models/country.dart';
import 'package:travel_planner/features/catalogue/repositories/country_repository.dart';

/// restcountries.com v3.1 through ApiClient. Answers 404 when nothing matches, which means an empty list.
final class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api);

  final ApiClient _api;
  static const _fields = 'cca2,name,capital,region,population,flags';

  @override
  Future<List<Country>> search(String query) async {
    final term = query.trim().replaceAll('/', ' ');
    try {
      final response = await _fetch(term);
      final body = response.body;
      if (body is! List<Object?>) {
        throw const BadResponseException('countries: expected a JSON list');
      }
      return body.map(_parse).toList(growable: false);
    } on NotFoundException {
      return const [];
    }
  }

  Future<ApiResponse> _fetch(String term) {
    if (term.isEmpty) {
      return _api.send('GET', '/v3.1/all', query: {'fields': _fields});
    }
    return _api.send('GET', '/v3.1/name/$term', query: {'fields': _fields});
  }

  Country _parse(Object? json) {
    try {
      return Country.fromJson(json as Map<String, Object?>);
    } on TypeError catch (e) {
      throw BadResponseException('country: unexpected field shape ($e)');
    }
  }
}
