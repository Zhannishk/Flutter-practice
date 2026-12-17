/// R41: the ONLY file that calls fromEnvironment.
/// `grep -rn fromEnvironment lib/` prints only this file.
///
/// Values come from `--dart-define-from-file=env/dev.json` (or prod.json)
/// and `--dart-define=USE_FAKES=true`. They are compile-time constants:
/// baked into the binary by `flutter build`, never changed at runtime.
/// The defaults below are used when the app is started with no flags
/// (e.g. the Run button in Android Studio).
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
    defaultValue: '6b1e2b577933f61bef1bdf41.mockapi.io',
  );

  /// Path prefix of the MockAPI project ('' = resources at the root).
  static const mockPath = String.fromEnvironment(
    'MOCK_PATH',
    defaultValue: '',
  );

  /// true → the whole app runs on Fake… repositories, no network (defence).
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
