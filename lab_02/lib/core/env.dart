/// R41: the ONLY file that calls fromEnvironment.
/// `grep -rn fromEnvironment lib/` prints only this file.
///
/// Values come from `--dart-define-from-file=env/dev.json` (or prod.json)
/// and `--dart-define=USE_FAKES=true`. They are compile-time constants:
/// baked into the binary by `flutter build`, never changed at runtime.
abstract final class Env {
  /// dev / prod — shown on the About screen.
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// The public read-only catalogue API.
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'dummyjson.com',
  );

  /// Our CRUD backend (MockAPI.io project host, without https://).
  static const host = String.fromEnvironment(
    'MOCK_HOST',
    defaultValue: 'REPLACE_ME.mockapi.io',
  );

  /// MockAPI puts every resource under /api/v1.
  static const mockPath = String.fromEnvironment(
    'MOCK_PATH',
    defaultValue: '/api/v1',
  );

  /// true → the whole app runs on Fake… repositories, no network (defence).
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
