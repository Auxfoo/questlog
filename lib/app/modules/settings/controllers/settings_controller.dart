import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' if (dart.library.io) 'package:questlog/stub_html.dart'
    as html;
// Conditionally import dart:io for mobile/desktop only
import 'dart:io' if (dart.library.html) 'package:questlog/stub_io.dart' as io;

import '../../../core/controllers/theme_controller.dart';
import '../../../core/utils/storage_service.dart';
import '../../../routes/app_routes.dart';

/// Settings Controller - Manages settings screen logic with full functionality.
class SettingsController extends GetxController {
  final ThemeController themeController = ThemeController.to;
  final StorageService _storage = Get.find<StorageService>();
  final _box = GetStorage();

  // User info
  final username = ''.obs;
  final email = ''.obs;
  final isLoggedIn = false.obs;

  // Settings state
  final notificationsEnabled = true.obs;
  final autoSyncEnabled = true.obs;
  final showCompletionAnimations = true.obs;

  // Loading states
  final isExporting = false.obs;
  final isClearingCache = false.obs;

  // App version
  final appVersion = '1.0.0'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserInfo();
    _loadSettings();
  }

  void _loadUserInfo() {
    final token = _storage.getToken();
    isLoggedIn.value = token != null && token.isNotEmpty;

    if (isLoggedIn.value) {
      final user = _storage.getUser();
      if (user != null) {
        username.value = user.username;
        email.value = user.email;
      }
    }
  }

  void _loadSettings() {
    notificationsEnabled.value = _box.read('notifications_enabled') ?? true;
    autoSyncEnabled.value = _box.read('auto_sync_enabled') ?? true;
    showCompletionAnimations.value = _box.read('completion_animations') ?? true;
  }

  // ═══════════════════════════════════════════════════════════════
  // PREFERENCES TOGGLES
  // ═══════════════════════════════════════════════════════════════

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
    _box.write('notifications_enabled', value);

    // Show feedback
    Get.snackbar(
      value ? 'Notifications Enabled' : 'Notifications Disabled',
      value
          ? 'You will receive updates about new releases'
          : 'You won\'t receive notification alerts',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void toggleAutoSync(bool value) {
    autoSyncEnabled.value = value;
    _box.write('auto_sync_enabled', value);

    Get.snackbar(
      value ? 'Auto-Sync Enabled' : 'Auto-Sync Disabled',
      value
          ? 'Your library will sync automatically'
          : 'Sync manually to update your library',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void toggleCompletionAnimations(bool value) {
    showCompletionAnimations.value = value;
    _box.write('completion_animations', value);

    Get.snackbar(
      value ? 'Animations Enabled' : 'Animations Disabled',
      value
          ? 'Enjoy celebrations when completing games!'
          : 'Minimal mode enabled',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DATA & PRIVACY
  // ═══════════════════════════════════════════════════════════════

  /// Export library data as JSON file
  Future<void> exportData() async {
    try {
      isExporting.value = true;

      // Get library data
      final library = _storage.getLibrary();
      final user = _storage.getUser();

      // Create export object
      final exportData = {
        'exported_at': DateTime.now().toIso8601String(),
        'app_version': appVersion.value,
        'user': user?.toJson(),
        'library': library.map((item) => item.toJson()).toList(),
        'settings': {
          'theme_mode': themeController.themeMode.value.toString(),
          'notifications_enabled': notificationsEnabled.value,
          'auto_sync_enabled': autoSyncEnabled.value,
          'completion_animations': showCompletionAnimations.value,
        },
      };

      // Convert to JSON
      final jsonString = const JsonEncoder.withIndent('  ').convert(exportData);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'questlog_export_$timestamp.json';

      if (kIsWeb) {
        // Web: Use browser download
        await _downloadFileWeb(jsonString, filename);
      } else {
        // Mobile/Desktop: Use share_plus
        await _shareFileMobile(jsonString, filename);
      }

      Get.snackbar(
        'Export Successful',
        'Your library data has been exported',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Export Failed',
        'Unable to export data: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    } finally {
      isExporting.value = false;
    }
  }

  /// Download file on web using browser API
  Future<void> _downloadFileWeb(String content, String filename) async {
    // Use html package for web download
    final bytes = utf8.encode(content);
    final blob = html.Blob([bytes], 'application/json');
    final url = html.Url.createObjectUrlFromBlob(blob);

    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..style.display = 'none';

    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  }

  /// Share file on mobile/desktop using share_plus
  Future<void> _shareFileMobile(String content, String filename) async {
    final directory = await getTemporaryDirectory();
    final file = io.File('${directory.path}/$filename');
    await file.writeAsString(content);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'QuestLog Library Export',
      text: 'My QuestLog gaming library data',
    );
  }

  /// Clear cached data with confirmation
  Future<void> clearCache() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Clear Cache?'),
        content: const Text(
          'This will remove cached game data and images. Your library and account will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        isClearingCache.value = true;

        // Clear cached data
        await _storage.clearCache();

        // Also clear image cache
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();

        Get.snackbar(
          'Cache Cleared',
          'Temporary data has been removed',
          snackPosition: SnackPosition.BOTTOM,
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to clear cache',
          snackPosition: SnackPosition.BOTTOM,
        );
      } finally {
        isClearingCache.value = false;
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ABOUT SECTION
  // ═══════════════════════════════════════════════════════════════

  /// Open app store for rating
  Future<void> rateApp() async {
    // For Android
    const playStoreUrl =
        'https://play.google.com/store/apps/details?id=com.questlog.app';
    // For iOS
    const appStoreUrl = 'https://apps.apple.com/app/questlog/id000000000';

    // Use GetPlatform for web compatibility
    final url = GetPlatform.isIOS ? appStoreUrl : playStoreUrl;

    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: Copy message to clipboard
        await Clipboard.setData(
            const ClipboardData(text: 'Thank you for using QuestLog!'));
        Get.snackbar(
          'Thank You!',
          'We appreciate your support. Store link copied to clipboard.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Thank You!',
        'We appreciate your feedback!',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Open privacy policy
  Future<void> openPrivacyPolicy() async {
    const privacyUrl = 'https://questlog.app/privacy';

    try {
      final uri = Uri.parse(privacyUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppWebView);
      } else {
        Get.snackbar(
          'Privacy Policy',
          'Visit questlog.app/privacy for our privacy policy',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Unable to Open',
        'Please visit questlog.app/privacy',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Open terms of service
  Future<void> openTermsOfService() async {
    const termsUrl = 'https://questlog.app/terms';

    try {
      final uri = Uri.parse(termsUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppWebView);
      } else {
        Get.snackbar(
          'Terms of Service',
          'Visit questlog.app/terms for our terms',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Unable to Open',
        'Please visit questlog.app/terms',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // AUTHENTICATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text(
          'Your library data will be kept on this device, but you\'ll need to sign in again to sync.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storage.removeToken();
      await _storage.removeUser();
      Get.offAllNamed(Routes.login);
    }
  }

  void goToLogin() {
    Get.toNamed(Routes.login);
  }
}
