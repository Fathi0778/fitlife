/// Settings for the FitLife API backend service (separate repository:
/// https://github.com/Fathi0778/fitlife-api).
///
/// The address can be changed without editing code:
///   flutter run --dart-define=API_BASE_URL=https://example.com/api
///
/// The default, 10.0.2.2, is how the Android emulator reaches the
/// computer it runs on, so the app talks to the API started with
/// "npm start" on the same computer.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  /// How long to wait for the server before showing an error.
  static const Duration timeout = Duration(seconds: 15);
}
