import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/storage/in_memory_token_store.dart';
import 'package:travel_planner/features/catalogue/repositories/http_country_repository.dart';

ApiClient _api(http.Client mock) =>
    ApiClient(host: 'countries.test', tokens: InMemoryTokenStore(), httpClient: mock);

void main() {
  test('a 404 from the name search means no matches, not an error', () async {
    final repo = HttpCountryRepository(
      _api(MockClient((_) async => http.Response('{"message":"Not Found"}', 404))),
    );
    expect(await repo.search('nowhere'), isEmpty);
  });

  test('a country with a wrong field type becomes BadResponseException', () async {
    final body = jsonEncode([
      {
        'cca2': 'KZ',
        'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
        'capital': ['Astana'],
        'region': 'Asia',
        'population': 'many',
        'flags': {'png': 'https://flagcdn.com/w320/kz.png'},
      },
    ]);
    final repo = HttpCountryRepository(
      _api(MockClient((_) async => http.Response(body, 200))),
    );
    await expectLater(repo.search(''), throwsA(isA<BadResponseException>()));
  });
}
