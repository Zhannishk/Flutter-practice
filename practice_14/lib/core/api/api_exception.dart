sealed class ApiException implements Exception {
  const ApiException();
}

class NoConnectionException extends ApiException {
  const NoConnectionException();

  @override
  String toString() => 'NoConnectionException';
}

class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;

  @override
  String toString() => 'ServerException($status)';
}

class NotFoundException extends ApiException {
  const NotFoundException();

  @override
  String toString() => 'NotFoundException';
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException();

  @override
  String toString() => 'UnauthorizedException';
}

class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;

  @override
  String toString() => 'BadResponseException(${detail ?? ''})';
}
