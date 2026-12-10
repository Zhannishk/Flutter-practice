/// Every failure the data layer reports. Screens switch on it with no default branch (R6).
/// All subclasses live in this file because a sealed class only allows subclasses in its own library.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No network, DNS failure, or the request timed out.
final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection to the server']);
}

/// 401: the token is missing, expired or rejected.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Please sign in again']);
}

/// 404: the resource does not exist.
final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

/// Any other 4xx: the request itself was wrong.
final class RequestRejectedException extends ApiException {
  const RequestRejectedException(this.statusCode, [super.message = 'The server rejected the request']);

  final int statusCode;
}

/// 5xx: the server failed.
final class ServerException extends ApiException {
  const ServerException(this.statusCode, [super.message = 'The server failed. Try again in a moment.']);

  final int statusCode;
}

/// The body was not JSON, had the wrong shape, or had an unexpected status for the call.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
