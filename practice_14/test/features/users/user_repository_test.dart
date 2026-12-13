import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

import '../../fakes/memory_users_cache.dart';
import '../../fixtures/users_json.dart';

/// A real HttpUserRepository whose "network" is a MockClient.
HttpUserRepository _repo(MockClientHandler handler,
        [MemoryUsersCache? cache]) =>
    HttpUserRepository(
      ApiClient(client: MockClient(handler)),
      cache ?? MemoryUsersCache(),
    );

void main() {
  group('HttpUserRepository: status → exception', () {
    test('404 → NotFoundException', () async {
      final repo = _repo((request) async {
        expect(request.url.path, '/users/99');
        return http.Response('{"error":"gone"}', 404);
      });

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException(500)', () async {
      final repo = _repo((_) async => http.Response('oops', 500));

      await expectLater(
        repo.getById(1),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('SocketException → NoConnectionException', () async {
      final repo = _repo((_) async => throw const SocketException('down'));

      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
  });

  group('HttpUserRepository.getAll', () {
    test('200 → two users, not from cache', () async {
      final repo = _repo((_) async => http.Response(usersJson, 200));

      final result = await repo.getAll();

      expect(result.items, hasLength(2));
      expect(result.fromCache, isFalse);
    });

    test('offline with a saved list → the saved list, fromCache', () async {
      final saved = [
        User.fromJson(jsonDecode(user1Json) as Map<String, dynamic>),
      ];
      final repo = _repo((_) async => throw const SocketException('down'),
          MemoryUsersCache(saved));

      final result = await repo.getAll();

      expect(result.items, saved);
      expect(result.fromCache, isTrue);
    });

    test('Level 5: "lat" as a number → BadResponseException, not a crash',
        () async {
      final list = jsonDecode(usersJson) as List<dynamic>;
      list[0]['address']['geo']['lat'] =
          -37.3159; // the server broke the contract
      final repo = _repo((_) async => http.Response(jsonEncode(list), 200));

      await expectLater(
        repo.getAll(),
        throwsA(isA<BadResponseException>()
            .having((e) => e.detail, 'detail', contains('users'))),
      );
    });
  });
}
