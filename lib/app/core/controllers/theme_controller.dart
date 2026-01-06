import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Theme Controller - Manages app theme state and persistence.
class ThemeController extends GetxController {
  static ThemeController get to => Get.find();

  final _storage = GetStorage();
  static const String _themeKey = 'theme_mode';

  // Observable theme mode
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  /// Load saved theme preference
  void _loadTheme() {
    final savedTheme = _storage.read<String>(_themeKey);
    if (savedTheme != null) {
      themeMode.value = _stringToThemeMode(savedTheme);
    }
  }

  /// Set theme mode and persist
  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    _storage.write(_themeKey, _themeModeToString(mode));
    Get.changeThemeMode(mode);
  }

  /// Toggle between light and dark (skips system)
  void toggleTheme() {
    if (themeMode.value == ThemeMode.dark) {
      setThemeMode(ThemeMode.light);
    } else {
      setThemeMode(ThemeMode.dark);
    }
  }

  /// Check if current theme is dark
  bool get isDark {
    if (themeMode.value == ThemeMode.system) {
      return Get.isPlatformDarkMode;
    }
    return themeMode.value == ThemeMode.dark;
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _stringToThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
