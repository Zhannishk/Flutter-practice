import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/api/api_response.dart';
import 'package:travel_planner/core/storage/token_store.dart';

/// The one place that talks HTTP (R5, R9, R11).
/// Repositories depend on this class; nothing else in lib/ imports package:http.
class ApiClient {
  ApiClient({
    required this.host,
    required TokenStore tokens,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 10),
  })  : _tokens = tokens,
        _http = httpClient ?? http.Client();

  final String host;
  final Duration timeout;
  final TokenStore _tokens;
  final http.Client _http;

  /// Sends one request over https. Throws an [ApiException] subclass for every failure.
  Future<ApiResponse> send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool authorized = false,
  }) async {
    final uri = Uri.https(host, path, query);
    final request = http.Request(method, uri)..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    if (authorized) {
      final token = await _tokens.read();
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
    }

    final stopwatch = Stopwatch()..start();
    final response = await _dispatch(request);
    // Debug builds only. The token is never logged (R11).
    assert(() {
      developer.log(
        '$method $path -> ${response.statusCode} in ${stopwatch.elapsedMilliseconds} ms',
        name: 'api',
      );
      return true;
    }());

    _check(response.statusCode, path);
    return ApiResponse(response.statusCode, _decode(response.bodyBytes, path));
  }

  void close() => _http.close();

  Future<http.Response> _dispatch(http.Request request) async {
    try {
      final streamed = await _http.send(request).timeout(timeout);
      return await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException catch (e) {
      throw NoConnectionException(e.message);
    } on TimeoutException {
      throw const NoConnectionException('The server took too long to answer');
    } on http.ClientException catch (e) {
      throw NoConnectionException(e.message);
    }
  }

  void _check(int status, String path) {
    if (status >= 200 && status < 300) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw NotFoundException('$path was not found');
    if (status >= 500) throw ServerException(status);
    throw RequestRejectedException(status, 'Request rejected ($status) for $path');
  }

  Object? _decode(List<int> bytes, String path) {
    if (bytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw BadResponseException('$path returned something that is not JSON');
    }
  }
}
