import 'package:travel_planner/core/api/api_exception.dart';

/// The one place that turns a failure into words for the user.
/// Exhaustive on purpose: a new ApiException subclass will not compile until it is handled here.
String describeError(ApiException error) => switch (error) {
      NoConnectionException() => 'You are offline. Check your connection and try again.',
      UnauthorizedException() => 'Your session has expired. Sign in again.',
      NotFoundException() => 'That item no longer exists on the server.',
      RequestRejectedException(:final statusCode) => 'The server rejected the request ($statusCode).',
      ServerException(:final statusCode) => 'The server failed ($statusCode). Try again in a moment.',
      BadResponseException() => 'The server sent data the app could not read.',
    };
