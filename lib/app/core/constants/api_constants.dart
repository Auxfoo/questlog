import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

/// API constants for RAWG.io and custom backend.
abstract class ApiConstants {
  // RAWG.io API
  static const String rawgBaseUrl = 'https://api.rawg.io/api';
  static const String rawgApiKey = '828ab23a2a144aa1b0eb37cbfae2ff15';

  // Custom Backend API - Auto-detected based on platform
  // Web/Chrome: http://localhost:3000/api
  // Android emulator: http://10.0.2.2:3000/api
  // Desktop/iOS: http://localhost:3000/api
  static String get backendBaseUrl {
    if (kIsWeb) {
      // Running in Chrome/Web browser
      return 'http://localhost:3000/api';
    } else if (Platform.isAndroid) {
      // Android emulator uses 10.0.2.2 to reach host machine
      return 'http://10.0.2.2:3000/api';
    } else {
      // iOS simulator, Windows, macOS, Linux
      return 'http://localhost:3000/api';
    }
  }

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
