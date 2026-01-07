import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/core/controllers/theme_controller.dart';
import 'app/core/theme/app_theme.dart';
import 'app/core/utils/network_service.dart';
import 'app/core/utils/storage_service.dart';
import 'app/core/widgets/celebration_overlay.dart';
import 'app/routes/app_pages.dart';

/// Custom ScrollBehavior to enable mouse drag scrolling on web
/// This fixes horizontal scrolling issues in Chrome/web browsers
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize GetStorage for local persistence
  await GetStorage.init();

  // Initialize Supabase with hardcoded credentials from .env
  await Supabase.initialize(
    url: 'https://bwtlywavfunqtjxnpjuu.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ3dGx5d2F2ZnVucXRqeG5wanV1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc2NDg3MjEsImV4cCI6MjA4MzIyNDcyMX0.8MWnJTA29wD0m6K616dzFrhUDpZfjINHmcqFwPfgaL0',
  );

  // Register global services (permanent = true means they persist across the entire app lifecycle)
  await Get.putAsync<StorageService>(() => StorageService().init(),
      permanent: true);
  await Get.putAsync<NetworkService>(() => NetworkService().init(),
      permanent: true);

  // Initialize ThemeController globally
  Get.put(ThemeController(), permanent: true);

  runApp(const QuestLogApp());
}

/// QuestLog - A Goodreads for Video Games
/// Track your gaming journey, manage your backlog, and celebrate completions!
class QuestLogApp extends StatelessWidget {
  const QuestLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.to;

    return Obx(() => GetMaterialApp(
          // App info
          title: 'QuestLog',
          debugShowCheckedModeBanner: false,

          // Enable mouse/trackpad drag scrolling on web
          scrollBehavior: AppScrollBehavior(),

          // Theme configuration - reactive to ThemeController
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.themeMode.value,

          // Route configuration
          initialRoute: AppPages.initial,
          getPages: AppPages.routes,

          // Transition settings
          defaultTransition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 300),

          // Localization (can be extended)
          locale: Get.deviceLocale,
          fallbackLocale: const Locale('en', 'US'),

          // Error handling
          builder: (context, child) {
            // Set system UI overlay style based on theme
            final isDark = Theme.of(context).brightness == Brightness.dark;
            SystemChrome.setSystemUIOverlayStyle(
              SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
                systemNavigationBarColor:
                    isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
                systemNavigationBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
              ),
            );

            return CelebrationOverlay(
              child: child ?? const SizedBox.shrink(),
            );
          },
        ));
  }
}
