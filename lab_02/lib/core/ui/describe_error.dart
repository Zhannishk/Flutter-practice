import '../api/api_exception.dart';

/// One sentence per failure, for SnackBars and error views.
/// R6: an exhaustive switch — no `default`. Add a subclass to
/// ApiException and this file stops compiling until it is handled.
String describeError(ApiException error) => switch (error) {
      NoConnectionException() =>
        'No connection. Check the internet and try again.',
      UnauthorizedException() => 'Your session has expired. Sign in again.',
      NotFoundException() => 'It no longer exists on the server.',
      RequestException(:final status, :final message) =>
        message ?? 'The server refused the request ($status).',
      ServerException(:final status) =>
        'Server error $status. Try again in a minute.',
      BadResponseException() => 'The server sent data we did not expect.',
    };
