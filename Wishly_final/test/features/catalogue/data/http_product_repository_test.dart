import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wishlist_app/core/api/api_client.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/catalogue/data/http_product_repository.dart';
import 'package:wishlist_app/features/catalogue/models/product.dart';

import '../../../fakes/memory_product_cache.dart';
import '../../../fixtures/json_fixtures.dart';

HttpProductRepository _repo(MockClientHandler handler,
        [MemoryProductCache? cache]) =>
    HttpProductRepository(
      ApiClient(MockClient(handler), host: 'dummyjson.com'),
      cache ?? MemoryProductCache(),
    );

void main() {
  test('search uses the API query: /products/search?q=', () async {
    final repo = _repo((request) async {
      expect(request.url.path, '/products/search');
      expect(request.url.queryParameters['q'], 'mascara');
      return http.Response(searchBody([productJson()]), 200);
    });

    final result = await repo.search(query: 'mascara');

    expect(result.items, hasLength(1));
    expect(result.fromCache, isFalse);
  });

  test('a category uses /products/category/{slug}', () async {
    final repo = _repo((request) async {
      expect(request.url.path, '/products/category/beauty');
      return http.Response(searchBody([productJson()]), 200);
    });
    await repo.search(category: 'beauty');
  });

  test('offline with a cache → the cached list, flagged, with its time (R30)',
      () async {
    final cached = [Product.fromJson(productJson())];
    final saved = DateTime.utc(2026, 12, 13, 7);
    final repo = _repo((_) async => throw const SocketException('metro'),
        MemoryProductCache((items: cached, savedAt: saved)));

    final result = await repo.search();

    expect(result.fromCache, isTrue);
    expect(result.items, cached);
    expect(result.savedAt, saved);
  });

  test('offline with no cache → NoConnectionException (honest offline view)',
      () async {
    final repo = _repo((_) async => throw const SocketException('metro'));
    await expectLater(repo.search(), throwsA(isA<NoConnectionException>()));
  });

  test('a broken field → BadResponseException naming resource and field (R15)',
      () async {
    final broken = productJson()..['price'] = 'free';
    final repo = _repo((_) async => http.Response(searchBody([broken]), 200));

    await expectLater(
      repo.search(),
      throwsA(isA<BadResponseException>().having((e) => e.detail, 'detail',
          allOf(contains('products[0]'), contains('price')))),
    );
  });

  test('F4: the next page sends skip and is not written to the cache',
      () async {
    final cache = MemoryProductCache();
    final repo = _repo((request) async {
      expect(request.url.queryParameters['skip'], '30');
      expect(request.url.queryParameters['limit'], '30');
      return http.Response(searchBody([productJson(id: 31)]), 200);
    }, cache);

    final result = await repo.search(skip: 30);

    expect(result.items.single.id, 31);
    expect(cache.saved, isNull); // only page one is the offline copy
  });
}
