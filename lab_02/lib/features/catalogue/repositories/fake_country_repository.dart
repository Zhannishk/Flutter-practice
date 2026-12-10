import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/models/country.dart';
import 'package:travel_planner/features/catalogue/models/flag.dart';
import 'package:travel_planner/features/catalogue/repositories/country_repository.dart';

/// Deterministic sample data. Fails with NoConnectionException when [failOnDemand] is set.
final class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({this.failOnDemand = false});

  bool failOnDemand;

  static const List<Country> _countries = [
    Country(
      code: 'KZ',
      name: 'Kazakhstan',
      officialName: 'Republic of Kazakhstan',
      capital: 'Astana',
      region: 'Asia',
      population: 20000000,
      flag: Flag(pngUrl: 'https://flagcdn.com/w320/kz.png', alt: 'Flag of Kazakhstan'),
    ),
    Country(
      code: 'JP',
      name: 'Japan',
      officialName: 'Japan',
      capital: 'Tokyo',
      region: 'Asia',
      population: 124000000,
      flag: Flag(pngUrl: 'https://flagcdn.com/w320/jp.png', alt: 'Flag of Japan'),
    ),
    Country(
      code: 'FR',
      name: 'France',
      officialName: 'French Republic',
      capital: 'Paris',
      region: 'Europe',
      population: 68000000,
      flag: Flag(pngUrl: 'https://flagcdn.com/w320/fr.png', alt: 'Flag of France'),
    ),
    Country(
      code: 'PE',
      name: 'Peru',
      officialName: 'Republic of Peru',
      capital: 'Lima',
      region: 'Americas',
      population: 34000000,
      flag: Flag(pngUrl: 'https://flagcdn.com/w320/pe.png', alt: 'Flag of Peru'),
    ),
  ];

  @override
  Future<List<Country>> search(String query) async {
    if (failOnDemand) throw const NoConnectionException();
    final term = query.trim().toLowerCase();
    return _countries
        .where((country) => term.isEmpty || country.name.toLowerCase().contains(term))
        .toList(growable: false);
  }
}
