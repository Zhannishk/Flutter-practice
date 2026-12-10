import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/storage/in_memory_token_store.dart';

ApiClient _client(http.Client mock, {InMemoryTokenStore? tokens, Duration? timeout}) {
  return ApiClient(
    host: 'api.test',
    tokens: tokens ?? InMemoryTokenStore(),
    httpClient: mock,
    timeout: timeout ?? const Duration(seconds: 10),
  );
}

void main() {
  group('ApiClient', () {
    test('a 200 with JSON returns the decoded body', () async {
      final api = _client(MockClient((_) async => http.Response('{"ok":true}', 200)));
      final response = await api.send('GET', '/x');
      expect(response.statusCode, 200);
      expect(response.body, {'ok': true});
    });

    test('a 404 becomes NotFoundException', () async {
      final api = _client(MockClient((_) async => http.Response('{}', 404)));
      await expectLater(api.send('GET', '/x'), throwsA(isA<NotFoundException>()));
    });

    test('a 401 becomes UnauthorizedException', () async {
      final api = _client(MockClient((_) async => http.Response('{}', 401)));
      await expectLater(api.send('GET', '/x'), throwsA(isA<UnauthorizedException>()));
    });

    test('a 422 becomes RequestRejectedException with its status', () async {
      final api = _client(MockClient((_) async => http.Response('{}', 422)));
      await expectLater(
        api.send('POST', '/x'),
        throwsA(isA<RequestRejectedException>().having((e) => e.statusCode, 'statusCode', 422)),
      );
    });

    test('a 500 becomes ServerException with its status', () async {
      final api = _client(MockClient((_) async => http.Response('boom', 500)));
      await expectLater(
        api.send('GET', '/x'),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500)),
      );
    });

    test('a SocketException becomes NoConnectionException', () async {
      final api = _client(
        MockClient((_) async => throw SocketException('network is down')),
      );
      await expectLater(api.send('GET', '/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a request that never answers times out as NoConnectionException', () async {
      final api = _client(
        MockClient((_) => Completer<http.Response>().future),
        timeout: const Duration(milliseconds: 50),
      );
      await expectLater(api.send('GET', '/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a body that is not JSON becomes BadResponseException', () async {
      final api = _client(MockClient((_) async => http.Response('<html>', 200)));
      await expectLater(api.send('GET', '/x'), throwsA(isA<BadResponseException>()));
    });

    test('the bearer token from the store is added to authorized requests only', () async {
      final tokens = InMemoryTokenStore();
      await tokens.write('secret-token');
      final seen = <String, String>{};
      final api = _client(
        MockClient((request) async {
          seen.addAll(request.headers);
          return http.Response('{}', 200);
        }),
        tokens: tokens,
      );

      await api.send('GET', '/public');
      expect(seen.containsKey('Authorization'), isFalse);

      await api.send('GET', '/private', authorized: true);
      expect(seen['Authorization'], 'Bearer secret-token');
    });
  });
}
