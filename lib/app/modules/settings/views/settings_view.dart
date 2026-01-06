import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/controllers/theme_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../controllers/settings_controller.dart';

/// Settings screen view - Premium dual-mode design.
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
      appBar: _buildAppBar(context),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        physics: const BouncingScrollPhysics(),
        children: [
          // Account Section
          _buildAccountSection(context),

          const SizedBox(height: 28),

          // Appearance Section
          _buildSectionHeader(context, 'Appearance'),
          _buildThemeSelector(context),

          const SizedBox(height: 28),

          // Preferences Section
          _buildSectionHeader(context, 'Preferences'),
          _buildPreferencesSection(context),

          const SizedBox(height: 28),

          // Data Section
          _buildSectionHeader(context, 'Data & Privacy'),
          _buildDataSection(context),

          const SizedBox(height: 28),

          // About Section
          _buildSectionHeader(context, 'About'),
          _buildAboutSection(context),

          const SizedBox(height: 40),

          // Logout / Login Button
          _buildAuthButton(context),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios,
          color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
        ),
        onPressed: () => Get.back(),
      ),
      title: AnimatedDefaultTextStyle(
        duration: AppTheme.themeTransitionDuration,
        style: TextStyle(
          color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        child: const Text('Settings'),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: AnimatedDefaultTextStyle(
        duration: AppTheme.themeTransitionDuration,
        style: TextStyle(
          color:
              isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        child: Text(title.toUpperCase()),
      ),
    );
  }

  Widget _buildAccountSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (!controller.isLoggedIn.value) {
        return AnimatedContainer(
          duration: AppTheme.themeTransitionDuration,
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.cardDecoration(context),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  color:
                      isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: AppTheme.themeTransitionDuration,
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.lightTextPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                      child: const Text('Guest Mode'),
                    ),
                    const SizedBox(height: 4),
                    AnimatedDefaultTextStyle(
                      duration: AppTheme.themeTransitionDuration,
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkTextMuted
                            : AppTheme.lightTextMuted,
                        fontSize: 14,
                      ),
                      child: const Text('Sign in to sync your library'),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ],
          ),
        );
      }

      return AnimatedContainer(
        duration: AppTheme.themeTransitionDuration,
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.cardDecoration(context),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.zenAccent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  controller.username.value.isNotEmpty
                      ? controller.username.value[0].toUpperCase()
                      : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: AppTheme.themeTransitionDuration,
                    style: TextStyle(
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                    child: Text(controller.username.value),
                  ),
                  if (controller.email.value.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    AnimatedDefaultTextStyle(
                      duration: AppTheme.themeTransitionDuration,
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkTextMuted
                            : AppTheme.lightTextMuted,
                        fontSize: 14,
                      ),
                      child: Text(controller.email.value),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildThemeSelector(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeController = ThemeController.to;

    return AnimatedContainer(
      duration: AppTheme.themeTransitionDuration,
      decoration: AppTheme.cardDecoration(context),
      child: Obx(() => Column(
            children: [
              _buildThemeOption(
                context,
                icon: Icons.brightness_auto_rounded,
                title: 'System',
                subtitle: 'Follow device settings',
                isSelected: themeController.themeMode.value == ThemeMode.system,
                onTap: () => themeController.setThemeMode(ThemeMode.system),
                isFirst: true,
              ),
              Divider(
                height: 1,
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                indent: 56,
              ),
              _buildThemeOption(
                context,
                icon: Icons.light_mode_rounded,
                title: 'Light',
                subtitle: 'Bright and airy',
                isSelected: themeController.themeMode.value == ThemeMode.light,
                onTap: () => themeController.setThemeMode(ThemeMode.light),
              ),
              Divider(
                height: 1,
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                indent: 56,
              ),
              _buildThemeOption(
                context,
                icon: Icons.dark_mode_rounded,
                title: 'Dark',
                subtitle: 'OLED-optimized',
                isSelected: themeController.themeMode.value == ThemeMode.dark,
                onTap: () => themeController.setThemeMode(ThemeMode.dark),
                isLast: true,
              ),
            ],
          )),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.vertical(
        top: isFirst ? const Radius.circular(20) : Radius.zero,
        bottom: isLast ? const Radius.circular(20) : Radius.zero,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppTheme.zenAccent
                  : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: AppTheme.themeTransitionDuration,
                    style: TextStyle(
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    child: Text(title),
                  ),
                  AnimatedDefaultTextStyle(
                    duration: AppTheme.themeTransitionDuration,
                    style: TextStyle(
                      color: isDark
                          ? AppTheme.darkTextMuted
                          : AppTheme.lightTextMuted,
                      fontSize: 13,
                    ),
                    child: Text(subtitle),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.zenAccent,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: AppTheme.themeTransitionDuration,
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        children: [
          Obx(() => _buildSwitchTile(
                context,
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                subtitle: 'Get notified about new releases',
                value: controller.notificationsEnabled.value,
                onChanged: controller.toggleNotifications,
                isFirst: true,
              )),
          Divider(
            height: 1,
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            indent: 56,
          ),
          Obx(() => _buildSwitchTile(
                context,
                icon: Icons.sync_rounded,
                title: 'Auto-Sync',
                subtitle: 'Sync library in background',
                value: controller.autoSyncEnabled.value,
                onChanged: controller.toggleAutoSync,
              )),
          Divider(
            height: 1,
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            indent: 56,
          ),
          Obx(() => _buildSwitchTile(
                context,
                icon: Icons.celebration_outlined,
                title: 'Completion Animations',
                subtitle: 'Celebrate when you finish a game',
                value: controller.showCompletionAnimations.value,
                onChanged: controller.toggleCompletionAnimations,
                isLast: true,
              )),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedDefaultTextStyle(
                  duration: AppTheme.themeTransitionDuration,
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : AppTheme.lightTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  child: Text(title),
                ),
                AnimatedDefaultTextStyle(
                  duration: AppTheme.themeTransitionDuration,
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextMuted
                        : AppTheme.lightTextMuted,
                    fontSize: 13,
                  ),
                  child: Text(subtitle),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppTheme.zenAccent,
            thumbColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return null;
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDataSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: AppTheme.themeTransitionDuration,
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        children: [
          Obx(() => _buildTile(
                context,
                icon: Icons.download_rounded,
                title: 'Export Data',
                subtitle: 'Download your library as JSON',
                trailing: controller.isExporting.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                onTap:
                    controller.isExporting.value ? null : controller.exportData,
                isFirst: true,
              )),
          Divider(
            height: 1,
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            indent: 56,
          ),
          Obx(() => _buildTile(
                context,
                icon: Icons.delete_outline_rounded,
                title: 'Clear Cache',
                subtitle: 'Free up storage space',
                trailing: controller.isClearingCache.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                onTap: controller.isClearingCache.value
                    ? null
                    : controller.clearCache,
                isLast: true,
              )),
        ],
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: AppTheme.themeTransitionDuration,
      decoration: AppTheme.cardDecoration(context),
      child: Obx(() => _buildTile(
            context,
            icon: Icons.info_outline_rounded,
            title: 'Version',
            trailing: AnimatedDefaultTextStyle(
              duration: AppTheme.themeTransitionDuration,
              style: TextStyle(
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                fontSize: 15,
              ),
              child: Text(controller.appVersion.value),
            ),
            isFirst: true,
            isLast: true,
          )),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.vertical(
        top: isFirst ? const Radius.circular(20) : Radius.zero,
        bottom: isLast ? const Radius.circular(20) : Radius.zero,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: AppTheme.themeTransitionDuration,
                    style: TextStyle(
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    child: Text(title),
                  ),
                  if (subtitle != null)
                    AnimatedDefaultTextStyle(
                      duration: AppTheme.themeTransitionDuration,
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkTextMuted
                            : AppTheme.lightTextMuted,
                        fontSize: 13,
                      ),
                      child: Text(subtitle),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing,
            if (onTap != null && trailing == null)
              Icon(
                Icons.chevron_right_rounded,
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthButton(BuildContext context) {
    return Obx(() {
      if (controller.isLoggedIn.value) {
        return OutlinedButton(
          onPressed: controller.logout,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.errorColor,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            side: const BorderSide(color: AppTheme.errorColor),
          ),
          child: const Text(
            'Sign Out',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }

      return ElevatedButton(
        onPressed: controller.goToLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.zenAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Sign In',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    });
  }
}
