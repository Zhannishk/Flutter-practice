import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/token_store.dart';
import 'api_exception.dart';

enum _Method { get, post, put, delete }

/// R5: the only class that talks HTTP. One instance per host
/// (dummyjson.com for the catalogue, MockAPI for the wishlist).
///
/// _send   → timeout + SocketException/TimeoutException → NoConnectionException
/// _check  → 401 / 404 / other 4xx / 5xx → the sealed ApiException family
/// _decode → FormatException → BadResponseException
class ApiClient {
  /// [client] is injectable: the app passes null (a real http.Client),
  /// tests pass a MockClient from package:http/testing.
  ApiClient(
    http.Client? client, {
    required this.host,
    TokenStore? store,
    this.timeout = defaultTimeout,
  })  : _client = client ?? http.Client(),
        _store = store;

  /// THE one place where the timeout lives (defence task 3).
  static const defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final TokenStore? _store;
  final String host;
  final Duration timeout;

  /// F3: called on EVERY 401 from this host. main.dart points it at
  /// AuthNotifier.sessionExpired, so an expired token anywhere in the app
  /// signs the user out and the AuthGate opens the login screen.
  void Function()? onUnauthorized;

  // ---------------------------------------------------------------- public

  Future<Object?> get(String path, {Map<String, String>? query}) async {
    final response = await _send(_Method.get, path, query: query);
    _check(response, expected: const {200});
    return _decode(response);
  }

  Future<Object?> post(
    String path,
    Map<String, Object?> body, {
    Set<int> expected = const {201},
  }) async {
    final response = await _send(_Method.post, path, body: body);
    _check(response, expected: expected);
    return _decode(response);
  }

  Future<Object?> put(String path, Map<String, Object?> body) async {
    final response = await _send(_Method.put, path, body: body);
    _check(response, expected: const {200});
    return _decode(response);
  }

  Future<void> delete(String path) async {
    final response = await _send(_Method.delete, path);
    _check(response, expected: const {200, 204});
  }

  /// R9: signs in and keeps the token to itself. The caller gets the rest
  /// of the server's answer (name, avatar…) with the token keys removed.
  Future<Map<String, Object?>> signIn(
    String path,
    Map<String, Object?> credentials,
  ) async {
    final json = await post(path, credentials, expected: const {200});
    if (json is! Map<String, Object?>) {
      throw const BadResponseException('login: expected an object');
    }
    final token = json['accessToken'] ?? json['token'];
    if (token is! String || token.isEmpty) {
      throw const BadResponseException('login: no accessToken in the answer');
    }
    await _store?.saveToken(token);
    return {
      for (final entry in json.entries)
        if (!const {'accessToken', 'refreshToken', 'token'}.contains(entry.key))
          entry.key: entry.value,
    };
  }

  /// Sign out: the token is deleted from secure storage.
  Future<void> signOut() async {
    await _store?.clear();
  }

  void close() => _client.close();

  // --------------------------------------------------------------- private

  Uri _uri(String path, Map<String, String>? query) =>
      Uri.https(host, path, (query == null || query.isEmpty) ? null : query);

  Future<Map<String, String>> _headers({required bool json}) async {
    final token = await _store?.readToken();
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _send(
    _Method method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    final uri = _uri(path, query);
    final headers = await _headers(json: body != null);
    final watch = Stopwatch()..start();
    final verb = method.name.toUpperCase();
    try {
      final Future<http.Response> call = switch (method) {
        _Method.get => _client.get(uri, headers: headers),
        _Method.post =>
          _client.post(uri, headers: headers, body: jsonEncode(body)),
        _Method.put =>
          _client.put(uri, headers: headers, body: jsonEncode(body)),
        _Method.delete => _client.delete(uri, headers: headers),
      };
      final response = await call.timeout(timeout);
      _log(verb, uri.path, '${response.statusCode}', watch);
      return response;
    } on SocketException {
      _log(verb, uri.path, 'offline', watch);
      throw const NoConnectionException();
    } on TimeoutException {
      _log(verb, uri.path, 'timeout', watch);
      throw const NoConnectionException();
    } on http.ClientException {
      _log(verb, uri.path, 'offline', watch);
      throw const NoConnectionException();
    }
  }

  /// R11: method, path, status and time — only in debug, never the token,
  /// never the headers. In release kDebugMode is a const false and the
  /// compiler removes the call.
  void _log(String method, String path, String status, Stopwatch watch) {
    if (!kDebugMode) return;
    developer.log(
      '$method $path → $status (${watch.elapsedMilliseconds} ms)',
      name: 'api',
    );
  }

  void _check(http.Response response, {required Set<int> expected}) {
    final status = response.statusCode;
    if (expected.contains(status)) return;
    if (status == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) throw RequestException(status, _serverMessage(response));
    throw BadResponseException('expected $expected, got $status');
  }

  /// dummyjson answers errors with {"message": "..."}.
  String? _serverMessage(http.Response response) {
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is String && json.isNotEmpty) return json; // MockAPI style
      if (json is Map && json['message'] is String) {
        return json['message'] as String;
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('invalid JSON: ${e.message}');
    }
  }
}
