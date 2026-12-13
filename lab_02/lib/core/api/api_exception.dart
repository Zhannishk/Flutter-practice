/// R6: every failure the app can show. `sealed` → a `switch` over it must
/// list every subclass, so adding a new one (e.g. 429) breaks the build in
/// every screen until it is handled. No `default:` anywhere.
sealed class ApiException implements Exception {
  const ApiException();
}

/// No network, DNS failure, or no answer within the timeout.
class NoConnectionException extends ApiException {
  const NoConnectionException();

  @override
  String toString() => 'NoConnectionException';
}

/// 401: the token is missing, wrong or expired.
class UnauthorizedException extends ApiException {
  const UnauthorizedException();

  @override
  String toString() => 'UnauthorizedException';
}

/// 404: the resource does not exist (any more).
class NotFoundException extends ApiException {
  const NotFoundException();

  @override
  String toString() => 'NotFoundException';
}

/// Any other 4xx: the server refused the request (e.g. 400 bad login).
/// [message] is the server's own text when it sends one.
class RequestException extends ApiException {
  const RequestException(this.status, [this.message]);

  final int status;
  final String? message;

  @override
  String toString() => 'RequestException($status, ${message ?? ''})';
}

/// 5xx: the server failed.
class ServerException extends ApiException {
  const ServerException(this.status);

  final int status;

  @override
  String toString() => 'ServerException($status)';
}

/// The server answered, but not with what the contract promised:
/// invalid JSON, a wrong type in a field, an unexpected status.
class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);

  final String? detail;

  @override
  String toString() => 'BadResponseException(${detail ?? ''})';
}
