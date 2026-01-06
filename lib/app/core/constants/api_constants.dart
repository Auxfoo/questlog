/// API constants for RAWG.io and custom backend.
abstract class ApiConstants {
  // RAWG.io API
  static const String rawgBaseUrl = 'https://api.rawg.io/api';
  static const String rawgApiKey = '828ab23a2a144aa1b0eb37cbfae2ff15';

  // Custom Backend API - Change this to your server URL
  // For local development: http://localhost:3000/api
  // For Chrome web: http://127.0.0.1:3000/api
  // For Android emulator: http://10.0.2.2:3000/api
  static const String backendBaseUrl = 'http://10.0.2.2:3000/api';

  // Endpoints
  static const String games = '/games';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String profile = '/auth/me';
  static const String library = '/library';

  // Request timeout
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
