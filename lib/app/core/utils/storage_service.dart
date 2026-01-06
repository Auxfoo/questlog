import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../constants/app_constants.dart';
import '../../data/models/game_model.dart';
import '../../data/models/library_item_model.dart';
import '../../data/models/user_model.dart';

/// Service for local storage operations using GetStorage.
/// Handles caching of games, user data, and app preferences.
class StorageService extends GetxService {
  late final GetStorage _box;

  /// Initialize storage - must be called before use.
  Future<StorageService> init() async {
    _box = GetStorage();
    return this;
  }

  // ═══════════════════════════════════════════════════════════════
  // AUTHENTICATION
  // ═══════════════════════════════════════════════════════════════

  /// Save JWT token
  Future<void> saveToken(String token) async {
    await _box.write(AppConstants.tokenKey, token);
  }

  /// Get stored JWT token
  String? getToken() {
    return _box.read<String>(AppConstants.tokenKey);
  }

  /// Remove token (logout)
  Future<void> removeToken() async {
    await _box.remove(AppConstants.tokenKey);
  }

  /// Check if user is authenticated
  bool get isAuthenticated => getToken() != null;

  /// Save user data
  Future<void> saveUser(User user) async {
    await _box.write(AppConstants.userKey, jsonEncode(user.toJson()));
  }

  /// Get stored user data
  User? getUser() {
    final String? data = _box.read<String>(AppConstants.userKey);
    if (data != null) {
      return User.fromJson(jsonDecode(data) as Map<String, dynamic>);
    }
    return null;
  }

  /// Clear user data
  Future<void> removeUser() async {
    await _box.remove(AppConstants.userKey);
  }

  // ═══════════════════════════════════════════════════════════════
  // GAME CACHING
  // ═══════════════════════════════════════════════════════════════

  /// Save trending games for offline use
  Future<void> saveTrendingGames(List<Game> games) async {
    final List<Map<String, dynamic>> jsonList =
        games.map((g) => g.toJson()).toList();
    await _box.write(AppConstants.trendingGamesKey, jsonEncode(jsonList));
  }

  /// Get cached trending games
  List<Game> getTrendingGames() {
    final String? data = _box.read<String>(AppConstants.trendingGamesKey);
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data) as List<dynamic>;
      return jsonList
          .map((json) => Game.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // LIBRARY CACHING
  // ═══════════════════════════════════════════════════════════════

  /// Save user's library for offline use
  Future<void> saveLibrary(List<LibraryItem> items) async {
    final List<Map<String, dynamic>> jsonList =
        items.map((item) => item.toJson()).toList();
    await _box.write(AppConstants.libraryKey, jsonEncode(jsonList));
  }

  /// Get cached library
  List<LibraryItem> getLibrary() {
    final String? data = _box.read<String>(AppConstants.libraryKey);
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data) as List<dynamic>;
      return jsonList
          .map((json) => LibraryItem.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // APP PREFERENCES
  // ═══════════════════════════════════════════════════════════════

  /// Save theme mode preference
  Future<void> saveThemeMode(String mode) async {
    await _box.write(AppConstants.themeKey, mode);
  }

  /// Get theme mode preference
  String getThemeMode() {
    return _box.read<String>(AppConstants.themeKey) ?? 'system';
  }

  /// Check if onboarding is complete
  bool get isOnboardingComplete {
    return _box.read<bool>(AppConstants.onboardingKey) ?? false;
  }

  /// Mark onboarding as complete
  Future<void> completeOnboarding() async {
    await _box.write(AppConstants.onboardingKey, true);
  }

  // ═══════════════════════════════════════════════════════════════
  // UTILITY
  // ═══════════════════════════════════════════════════════════════

  /// Clear all cached data (full logout)
  Future<void> clearAll() async {
    await _box.erase();
  }

  /// Clear only cache, keep user preferences
  Future<void> clearCache() async {
    await _box.remove(AppConstants.trendingGamesKey);
    await _box.remove(AppConstants.libraryKey);
  }
}
