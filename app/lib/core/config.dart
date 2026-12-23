/// Where the app finds our server. Override at build time with:
///   flutter run --dart-define=API_BASE=http://10.0.2.2:8888
class AppConfig {
  static const apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://gaza-prices-app.netlify.app',
  );
  static const requestTimeout = Duration(seconds: 12);
}
