/// The only file that knows the build-time variable names.
///
/// Values are baked in by `--dart-define` or `--dart-define-from-file`
/// when the app is built; they cannot change while the app runs.
abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
