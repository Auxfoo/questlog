import 'dart:io';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/profile_controller.dart';

/// Profile screen view - Shows user info, avatar, and statistics.
class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProfileHeader(context),
                  const SizedBox(height: 32),
                  _buildStatsCards(context),
                  const SizedBox(height: 32),
                  _buildCompletionChart(context),
                  const SizedBox(height: 32),
                  _buildGameBreakdown(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SliverAppBar(
      backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
      elevation: 0,
      floating: true,
      title: Text(
        'Profile',
        style: TextStyle(
          color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            Icons.refresh_rounded,
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
          onPressed: controller.refreshStats,
        ),
      ],
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Avatar
        Obx(() => GestureDetector(
              onTap: controller.showAvatarOptions,
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.zenAccent,
                      border: Border.all(
                        color: AppTheme.zenAccent,
                        width: 3,
                      ),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color:
                                    AppTheme.zenAccent.withValues(alpha: 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                    ),
                    child: ClipOval(
                      child: _buildProfileImage(),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkCard : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.camera_alt_rounded,
                        size: 18,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 20),

        // Username
        Obx(() => Text(
              controller.username.value,
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            )),
        const SizedBox(height: 4),

        // Email
        Obx(() => Text(
              controller.email.value.isNotEmpty
                  ? controller.email.value
                  : 'Guest User',
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
                fontSize: 16,
              ),
            )),
        const SizedBox(height: 8),

        // Member since
        Obx(() => controller.memberSince.value != null
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.zenAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Member since ${DateFormat('MMM yyyy').format(controller.memberSince.value!)}',
                  style: const TextStyle(
                    color: AppTheme.zenAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            : const SizedBox.shrink()),
      ],
    );
  }

  /// Builds the profile image widget, handling both web and native platforms
  Widget _buildProfileImage() {
    // Priority: 1. New Upload (Bytes) -> 2. Remote URL (Supabase) -> 3. Local File -> 4. Initials
    if (controller.profileImageBytes.value != null) {
      return Image.memory(
        controller.profileImageBytes.value!,
        fit: BoxFit.cover,
        width: 120,
        height: 120,
      );
    } else if (controller.profileImageUrl.value != null) {
      // Show Supabase Image
      return CachedNetworkImage(
        imageUrl: controller.profileImageUrl.value!,
        fit: BoxFit.cover,
        width: 120,
        height: 120,
        placeholder: (context, url) => const CircularProgressIndicator(),
        errorWidget: (context, url, error) => const Icon(Icons.error),
      );
    } else if (!kIsWeb && controller.profileImagePath.value != null) {
      // Only use File on non-web platforms (Legacy/Offline)
      return Image.file(
        File(controller.profileImagePath.value!),
        fit: BoxFit.cover,
        width: 120,
        height: 120,
      );
    } else {
      // Default avatar with initials
      return Center(
        child: Text(
          controller.username.value.isNotEmpty
              ? controller.username.value[0].toUpperCase()
              : 'G',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 48,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
  }

  Widget _buildStatsCards(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gaming Stats',
            style: TextStyle(
              color:
                  isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Obx(() => _buildStatBox(
                      context,
                      label: 'Total Games',
                      value: '${controller.totalGames.value}',
                      icon: Icons.gamepad_rounded,
                      color: AppTheme.zenAccent,
                    )),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() => _buildStatBox(
                      context,
                      label: 'Completed',
                      value: '${controller.completedCount.value}',
                      icon: Icons.check_circle_rounded,
                      color: Colors.green,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Obx(() => _buildStatBox(
                      context,
                      label: 'Playing',
                      value: '${controller.playingCount.value}',
                      icon: Icons.play_circle_rounded,
                      color: Colors.blue,
                    )),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() => _buildStatBox(
                      context,
                      label: 'Backlog',
                      value: '${controller.backlogCount.value}',
                      icon: Icons.bookmark_rounded,
                      color: Colors.orange,
                    )),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color:
                  isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionChart(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Completion Rate',
                style: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Obx(() => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.zenAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${controller.completionRate.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: AppTheme.zenAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 20,
            child: Obx(() => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: controller.completionRate / 100,
                    backgroundColor:
                        isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppTheme.zenAccent),
                  ),
                )),
          ),
          const SizedBox(height: 16),
          Obx(() => Text(
                '${controller.completedCount.value} of ${controller.totalGames.value} games completed',
                style: TextStyle(
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                  fontSize: 14,
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildGameBreakdown(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Library Breakdown',
            style: TextStyle(
              color:
                  isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Obx(() {
              if (controller.totalGames.value == 0) {
                return Center(
                  child: Text(
                    'No games in library yet',
                    style: TextStyle(
                      color: isDark
                          ? AppTheme.darkTextMuted
                          : AppTheme.lightTextMuted,
                    ),
                  ),
                );
              }

              return PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 50,
                  sections: [
                    if (controller.playingCount.value > 0)
                      PieChartSectionData(
                        value: controller.playingCount.value.toDouble(),
                        color: Colors.blue,
                        title: '${controller.playingCount.value}',
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        radius: 60,
                      ),
                    if (controller.completedCount.value > 0)
                      PieChartSectionData(
                        value: controller.completedCount.value.toDouble(),
                        color: Colors.green,
                        title: '${controller.completedCount.value}',
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        radius: 60,
                      ),
                    if (controller.backlogCount.value > 0)
                      PieChartSectionData(
                        value: controller.backlogCount.value.toDouble(),
                        color: Colors.orange,
                        title: '${controller.backlogCount.value}',
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        radius: 60,
                      ),
                    if (controller.droppedCount.value > 0)
                      PieChartSectionData(
                        value: controller.droppedCount.value.toDouble(),
                        color: Colors.red,
                        title: '${controller.droppedCount.value}',
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        radius: 60,
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          // Legend
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildLegendItem(context, 'Playing', Colors.blue),
              _buildLegendItem(context, 'Completed', Colors.green),
              _buildLegendItem(context, 'Backlog', Colors.orange),
              _buildLegendItem(context, 'Dropped', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
