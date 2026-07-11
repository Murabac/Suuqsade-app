/// Laravel API base URL.
///
/// Override at run time:
/// - Desktop / iOS simulator: `--dart-define=API_BASE_URL=http://127.0.0.1:8000`
/// - Android emulator:       `--dart-define=API_BASE_URL=http://10.0.2.2:8000`
/// - Physical phone:         `--dart-define=API_BASE_URL=http://YOUR_PC_LAN_IP:8000`
///
/// Start API so the phone can reach it:
/// `php artisan serve --host=0.0.0.0 --port=8000`
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static String get apiUrl => '$baseUrl/api';
}
