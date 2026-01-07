import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/game_card.dart';
import '../../../core/widgets/shimmer_loader.dart';
import '../controllers/category_games_controller.dart';

/// View for displaying all games in a category.
class CategoryGamesView extends GetView<CategoryGamesController> {
  const CategoryGamesView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color:
                isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
          onPressed: () => Get.back(),
        ),
        title: Obx(() => Text(
              controller.categoryTitle.value,
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            )),
      ),
      body: Obx(() {
        // Loading state
        if (controller.isLoading.value) {
          return _buildLoadingGrid(context);
        }

        // Error state
        if (controller.hasError.value) {
          return _buildErrorWidget(context);
        }

        // Empty state
        if (controller.games.isEmpty) {
          return _buildEmptyWidget(context);
        }

        // Success state
        return RefreshIndicator(
          onRefresh: controller.onRefresh,
          color: AppTheme.zenAccent,
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 200) {
                controller.loadMore();
              }
              return false;
            },
            child: GridView.builder(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 14,
                mainAxisSpacing: 20,
              ),
              itemCount: controller.games.length +
                  (controller.hasMorePages.value ? 1 : 0),
              itemBuilder: (context, index) {
                // Loading indicator at the end
                if (index >= controller.games.length) {
                  return Obx(() => controller.isLoadingMore.value
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(
                              color: AppTheme.zenAccent,
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : const SizedBox.shrink());
                }

                final game = controller.games[index];
                return GameCard(
                  game: game,
                  onTap: () => controller.openGameDetail(game),
                );
              },
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLoadingGrid(BuildContext context) {
    return GridView.builder(
      clipBehavior: Clip.none,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 14,
        mainAxisSpacing: 20,
      ),
      itemCount: 8,
      itemBuilder: (context, index) => const ShimmerGameCard(),
    );
  }

  Widget _buildErrorWidget(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
            const SizedBox(height: 16),
            Text(
              controller.errorMessage.value,
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: controller.onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.zenAccent,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.gamepad_outlined,
              size: 64,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'No games found',
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
