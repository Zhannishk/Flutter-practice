/// The only file that reads --dart-define values (R41).
/// Set them with --dart-define-from-file=env/dev.json, or one by one.
abstract final class Env {
  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// The team's CRUD mock, e.g. abc123.mockapi.io. No scheme, no path.
  static const String collectionHost = String.fromEnvironment('COLLECTION_HOST', defaultValue: '');

  /// The public catalogue API host.
  static const String catalogueHost =
      String.fromEnvironment('CATALOGUE_HOST', defaultValue: 'restcountries.com');

  /// Runs the whole app on the in-memory fakes, with no network (R19).
  static const bool useFakes = bool.fromEnvironment('USE_FAKES', defaultValue: false);
}
