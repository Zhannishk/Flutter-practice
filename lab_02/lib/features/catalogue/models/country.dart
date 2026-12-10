import 'package:travel_planner/features/catalogue/models/flag.dart';

/// A country from restcountries.com, parsed from the API's nested JSON (R13).
/// A wrong type makes fromJson throw a TypeError; the repository turns that into BadResponseException (R15).
final class Country {
  const Country({
    required this.code,
    required this.name,
    required this.officialName,
    required this.capital,
    required this.region,
    required this.population,
    required this.flag,
  });

  factory Country.fromJson(Map<String, Object?> json) {
    final names = json['name'] as Map<String, Object?>;
    final capitals = json['capital'] as List<Object?>?;
    return Country(
      code: json['cca2'] as String,
      name: names['common'] as String,
      officialName: names['official'] as String,
      capital: capitals == null || capitals.isEmpty ? null : capitals.first as String,
      region: json['region'] as String,
      population: (json['population'] as num).toInt(),
      flag: Flag.fromJson(json['flags'] as Map<String, Object?>),
    );
  }

  final String code;
  final String name;
  final String officialName;
  final String? capital;
  final String region;
  final int population;
  final Flag flag;

  /// Derived here, not in build (R16).
  String get populationLabel => population >= 1000000
      ? '${(population / 1000000).toStringAsFixed(1)} M'
      : '$population';

  Map<String, Object?> toJson() => {
        'cca2': code,
        'name': {'common': name, 'official': officialName},
        'capital': capital == null ? <Object?>[] : <Object?>[capital],
        'region': region,
        'population': population,
        'flags': flag.toJson(),
      };
}
