import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/home_controller.dart';
import 'home_content.dart';
import '../../search/views/search_view.dart';
import '../../library/views/library_view.dart';
import '../../profile/views/profile_view.dart';

/// Home screen view - Main Shell with Persistent Bottom Navigation
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
      extendBody: true, // For frosted glass effect

      // IndexedStack preserves state of each tab
      body: Obx(() => IndexedStack(
            index: controller.currentNavIndex.value,
            children: const [
              HomeContent(),
              SearchView(),
              LibraryView(),
              ProfileView(),
            ],
          )),

      bottomNavigationBar: _buildFrostedBottomNav(context),
    );
  }

  /// Frosted glass bottom navigation bar
  Widget _buildFrostedBottomNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() => ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: AnimatedContainer(
              duration: AppTheme.themeTransitionDuration,
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas)
                    .withValues(alpha: 0.85),
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                    width: 0.5,
                  ),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: BottomNavigationBar(
                    currentIndex: controller.currentNavIndex.value,
                    onTap: controller.onNavTap,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    type:
                        BottomNavigationBarType.fixed, // Ensure all items show
                    selectedItemColor: AppTheme.zenAccent,
                    unselectedItemColor: isDark
                        ? AppTheme.darkTextMuted
                        : AppTheme.lightTextMuted,
                    selectedLabelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    showUnselectedLabels: true,
                    items: const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home_outlined),
                        activeIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.search_outlined),
                        activeIcon: Icon(Icons.search_rounded),
                        label: 'Search',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.library_books_outlined),
                        activeIcon: Icon(Icons.library_books_rounded),
                        label: 'Library',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.person_outline_rounded),
                        activeIcon: Icon(Icons.person_rounded),
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ));
  }
}
