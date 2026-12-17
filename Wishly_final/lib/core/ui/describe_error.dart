import 'package:flutter/foundation.dart';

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
      // F10: in debug the field that broke is shown too (release: generic)
      BadResponseException(:final detail) => kDebugMode && detail != null
          ? 'The server sent data we did not expect.\n$detail'
          : 'The server sent data we did not expect.',
    };
