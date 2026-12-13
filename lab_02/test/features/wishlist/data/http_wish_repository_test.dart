import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wishlist_app/core/api/api_client.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/features/wishlist/data/http_wish_repository.dart';
import 'package:wishlist_app/features/wishlist/models/wish.dart';

import '../../../fixtures/json_fixtures.dart';

HttpWishRepository _repo(MockClientHandler handler) => HttpWishRepository(
      ApiClient(MockClient(handler), host: 'abc.mockapi.io'),
      basePath: '/api/v1',
    );

void main() {
  test('create → POST /api/v1/wishes without id; returns the server item',
      () async {
    final repo = _repo((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/wishes');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body.containsKey('id'), isFalse); // the server picks the id
      return http.Response(jsonEncode({...body, 'id': '42'}), 201);
    });
    final draft = Wish.fromJson(wishJson()).copyWith(id: '');

    final saved = await repo.create(draft);

    expect(saved.id, '42');
  });

  test('update → PUT /api/v1/wishes/{id} → 200', () async {
    final repo = _repo((request) async {
      expect(request.method, 'PUT');
      expect(request.url.path, '/api/v1/wishes/1');
      return http.Response(request.body, 200);
    });
    final saved =
        await repo.update(Wish.fromJson(wishJson()).copyWith(bought: true));
    expect(saved.bought, isTrue);
  });

  test('delete → DELETE /api/v1/wishes/{id} → 200 is success', () async {
    final repo = _repo((request) async {
      expect(request.method, 'DELETE');
      return http.Response(jsonEncode(wishJson()), 200);
    });
    await repo.delete('1');
  });

  test('getById of a deleted item → NotFoundException', () async {
    final repo = _repo((_) async => http.Response('"Not found"', 404));
    await expectLater(repo.getById('9'), throwsA(isA<NotFoundException>()));
  });

  test('getAll on a 500 → ServerException', () async {
    final repo = _repo((_) async => http.Response('', 500));
    await expectLater(repo.getAll(), throwsA(isA<ServerException>()));
  });
}
