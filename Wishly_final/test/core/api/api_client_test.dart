import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wishlist_app/core/api/api_client.dart';
import 'package:wishlist_app/core/api/api_exception.dart';
import 'package:wishlist_app/core/storage/token_store.dart';

import '../../fakes/memory_token_store.dart';

ApiClient _api(MockClientHandler handler, {TokenStore? store}) =>
    ApiClient(MockClient(handler), host: 'example.test', store: store);

void main() {
  group('ApiClient: status → exception (R5)', () {
    test('404 → NotFoundException', () async {
      final api = _api((_) async => http.Response('{}', 404));
      await expectLater(api.get('/x'), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException(500)', () async {
      final api = _api((_) async => http.Response('oops', 500));
      await expectLater(
          api.get('/x'),
          throwsA(
              isA<ServerException>().having((e) => e.status, 'status', 500)));
    });

    test('SocketException → NoConnectionException', () async {
      final api = _api((_) async => throw const SocketException('down'));
      await expectLater(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('400 with {"message"} → RequestException with the server text',
        () async {
      final api = _api(
          (_) async => http.Response('{"message":"Invalid credentials"}', 400));
      await expectLater(
        api.post('/auth/login', {'username': 'x'}, expected: const {200}),
        throwsA(isA<RequestException>()
            .having((e) => e.message, 'message', 'Invalid credentials')),
      );
    });

    test('invalid JSON → BadResponseException', () async {
      final api = _api((_) async => http.Response('<html>', 200));
      await expectLater(api.get('/x'), throwsA(isA<BadResponseException>()));
    });
  });

  group('ApiClient: the token (R9)', () {
    test('adds "Authorization: Bearer" from secure storage', () async {
      final api = _api((request) async {
        expect(request.headers['Authorization'], 'Bearer abc');
        return http.Response('[]', 200);
      }, store: MemoryTokenStore('abc'));
      await api.get('/wishes');
    });

    test('no token → no Authorization header', () async {
      final api = _api((request) async {
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response('[]', 200);
      }, store: MemoryTokenStore());
      await api.get('/wishes');
    });

    test('signIn keeps accessToken in the store and hides it from the caller',
        () async {
      final store = MemoryTokenStore();
      final api = _api(
          (_) async => http.Response(
              jsonEncode({'id': 1, 'username': 'emilys', 'accessToken': 'jwt'}),
              200),
          store: store);

      final answer = await api.signIn('/auth/login', {'username': 'emilys'});

      expect(store.token, 'jwt');
      expect(answer.containsKey('accessToken'), isFalse);
      expect(answer['username'], 'emilys');
    });
  });

  test('POST sends JSON with Content-Type and expects 201 (R8)', () async {
    final api = _api((request) async {
      expect(request.method, 'POST');
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(request.body), {'title': 'a'});
      return http.Response('{"id":"1","title":"a"}', 201);
    });
    final json = await api.post('/wishes', {'title': 'a'});
    expect((json as Map)['id'], '1');
  });

  test('200 where 201 was expected → BadResponseException', () async {
    final api = _api((_) async => http.Response('{}', 200));
    await expectLater(
        api.post('/wishes', {'a': 1}), throwsA(isA<BadResponseException>()));
  });

  test('F3: every 401 calls onUnauthorized, then throws', () async {
    var calls = 0;
    final api = _api((_) async => http.Response('{}', 401))
      ..onUnauthorized = () => calls++;

    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    expect(calls, 1);
  });
}
