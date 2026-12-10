import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/models/country.dart';

Map<String, Object?> _sample() => {
      'cca2': 'KZ',
      'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
      'capital': ['Astana'],
      'region': 'Asia',
      'population': 20000000,
      'flags': {'png': 'https://flagcdn.com/w320/kz.png', 'alt': 'A light blue flag'},
    };

void main() {
  group('Country', () {
    test('fromJson parses the nested name and flag objects', () {
      final country = Country.fromJson(_sample());
      expect(country.code, 'KZ');
      expect(country.name, 'Kazakhstan');
      expect(country.officialName, 'Republic of Kazakhstan');
      expect(country.capital, 'Astana');
      expect(country.flag.pngUrl, 'https://flagcdn.com/w320/kz.png');
      expect(country.flag.alt, 'A light blue flag');
    });

    test('toJson round-trips through fromJson', () {
      final original = Country.fromJson(_sample());
      final again = Country.fromJson(original.toJson());
      expect(again.code, original.code);
      expect(again.name, original.name);
      expect(again.capital, original.capital);
      expect(again.population, original.population);
      expect(again.flag.pngUrl, original.flag.pngUrl);
    });

    test('a wrong type in a field throws TypeError', () {
      final broken = _sample()..['population'] = 'many';
      expect(() => Country.fromJson(broken), throwsA(isA<TypeError>()));
    });

    test('populationLabel is derived in the model, in millions above one million', () {
      expect(Country.fromJson(_sample()).populationLabel, '20.0 M');
    });
  });
}
