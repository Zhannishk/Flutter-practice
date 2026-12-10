/// A successful response: the status code and the decoded JSON body (null for an empty body, e.g. 204).
final class ApiResponse {
  const ApiResponse(this.statusCode, this.body);

  final int statusCode;
  final Object? body;
}
