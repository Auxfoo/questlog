import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../../../core/utils/storage_service.dart';
import '../../../routes/app_routes.dart';

/// Controller for splash screen.
/// Handles initialization and routing based on auth state.
class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    // Use addPostFrameCallback to ensure navigation happens after first frame
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    try {
      debugPrint('SplashController: Starting initialization...');

      // Wait for splash animation
      await Future.delayed(const Duration(seconds: 2));

      debugPrint('SplashController: Delay complete, checking auth...');

      // Check auth state and navigate
      bool isAuthenticated = false;

      try {
        if (Get.isRegistered<StorageService>()) {
          final storage = Get.find<StorageService>();
          isAuthenticated = storage.isAuthenticated;
          debugPrint('SplashController: isAuthenticated = $isAuthenticated');
        } else {
          debugPrint('SplashController: StorageService not registered');
        }
      } catch (e) {
        debugPrint('SplashController: Error checking auth: $e');
        isAuthenticated = false;
      }

      debugPrint(
          'SplashController: Navigating to ${isAuthenticated ? "home" : "login"}...');

      if (isAuthenticated) {
        Get.offAllNamed(AppRoutes.home);
      } else {
        Get.offAllNamed(AppRoutes.login);
      }

      debugPrint('SplashController: Navigation called');
    } catch (e) {
      debugPrint('SplashController: Initialization error: $e');
      // Navigate to login on any error
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
