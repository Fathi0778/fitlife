/// Settings for the FitLife API backend service (separate repository:
/// https://github.com/Fathi0778/fitlife-api).
///
/// The address can be changed without editing code:
///   flutter run --dart-define=API_BASE_URL=https://example.com/api
///
/// The default is the live server hosted on Render. To use the API
/// started with "npm start" on the same computer as the Android emulator:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://fitlife-api-0flf.onrender.com/api',
  );

  /// How long to wait for the server before showing an error. The free
  /// hosting plan puts the server to sleep when it is not used, and the
  /// first request after that can take about a minute.
  static const Duration timeout = Duration(seconds: 75);

  /// After this long, the screen explains that the server is waking up.
  static const Duration slowResponseHint = Duration(seconds: 5);
}
