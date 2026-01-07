import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/game_card.dart';
import '../../../core/widgets/shimmer_loader.dart';
import '../../../data/models/game_model.dart';
import '../controllers/home_controller.dart';

class HomeContent extends GetView<HomeController> {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          Colors.transparent, // Transparent to show parent bg if needed
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: controller.onRefresh,
        color: AppTheme.zenAccent,
        backgroundColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Offline banner
            _buildOfflineBanner(context),

            // Welcome section
            _buildWelcomeSection(context),

            // Trending Games Section
            _buildSectionHeader(context, 'Trending'),
            _buildTrendingGames(context),

            // New Releases Section
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'New Releases'),
            _buildHorizontalGameList(
              context,
              controller.newReleases,
              controller.isLoadingNewReleases,
            ),

            // Upcoming Games Section
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'Coming Soon'),
            _buildHorizontalGameList(
              context,
              controller.upcomingGames,
              controller.isLoadingUpcoming,
            ),

            // 1. Top Rated
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'All-Time Top Rated'),
            _buildHorizontalGameList(
              context,
              controller.topRatedGames,
              controller.isLoading,
            ),

            // 2. Indie
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'Indie Darlings'),
            _buildHorizontalGameList(
              context,
              controller.indieGames,
              controller.isLoading,
            ),

            // 3. RPG
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'Epic RPGs'),
            _buildHorizontalGameList(
              context,
              controller.rpgGames,
              controller.isLoading,
            ),

            // 4. Action
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'High-Octane Action'),
            _buildHorizontalGameList(
              context,
              controller.actionGames,
              controller.isLoading,
            ),

            // 5. Puzzle
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'Brain Teasers'),
            _buildHorizontalGameList(
              context,
              controller.puzzleGames,
              controller.isLoading,
            ),

            // 6. Shooters
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'Trigger Happy'),
            _buildHorizontalGameList(
              context,
              controller.shooterGames,
              controller.isLoading,
            ),

            // 7. Racing
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'Need for Speed'),
            _buildHorizontalGameList(
              context,
              controller.racingGames,
              controller.isLoading,
            ),

            // 8. Platformers
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            _buildSectionHeader(context, 'Platformer Classics'),
            _buildHorizontalGameList(
              context,
              controller.platformerGames,
              controller.isLoading,
            ),

            // Bottom padding for frosted nav
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.zenAccent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.gamepad_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          AnimatedDefaultTextStyle(
            duration: AppTheme.themeTransitionDuration,
            style: TextStyle(
              color:
                  isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
            child: const Text('QuestLog'),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            Icons.search_rounded,
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
          onPressed: () => controller.onNavTap(1), // Switch to Search tab
        ),
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          onSelected: (value) {
            if (value == 'settings') {
              Get.toNamed('/settings');
            } else if (value == 'logout') {
              controller.logout();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'settings',
              child: Row(
                children: [
                  Icon(
                    Icons.settings_outlined,
                    size: 20,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Settings',
                    style: TextStyle(
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(
                    Icons.logout,
                    size: 20,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Logout',
                    style: TextStyle(
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: AnimatedDefaultTextStyle(
          duration: AppTheme.themeTransitionDuration,
          style: TextStyle(
            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          child: const Text('Discover your next adventure'),
        ),
      ),
    );
  }

  Widget _buildOfflineBanner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (!controller.isOfflineMode.value) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }

      return SliverToBoxAdapter(
        child: AnimatedContainer(
          duration: AppTheme.themeTransitionDuration,
          margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 18,
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: AppTheme.themeTransitionDuration,
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                    fontSize: 13,
                  ),
                  child: const Text('Offline mode — showing cached data'),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSectionHeader(BuildContext context, String title,
      {String? category}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AnimatedDefaultTextStyle(
              duration: AppTheme.themeTransitionDuration,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary,
                letterSpacing: -0.5,
              ),
              child: Text(title),
            ),
            GestureDetector(
              onTap: () => controller.navigateToCategory(title, category),
              child: const Text(
                'See all',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.zenAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingGames(BuildContext context) {
    return Obx(() {
      // Loading state
      if (controller.isLoading.value) {
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 14,
              mainAxisSpacing: 20,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => const ShimmerGameCard(),
              childCount: 6,
            ),
          ),
        );
      }

      // Error state
      if (controller.hasError.value && controller.trendingGames.isEmpty) {
        return SliverFillRemaining(
          child: _buildErrorWidget(context),
        );
      }

      // Success state
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.72,
            crossAxisSpacing: 14,
            mainAxisSpacing: 20,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final game = controller.trendingGames[index];
              return GameCard(
                game: game,
                onTap: () => controller.openGameDetail(game),
              );
            },
            childCount: controller.trendingGames.length.clamp(0, 6),
          ),
        ),
      );
    });
  }

  Widget _buildHorizontalGameList(
      BuildContext context, RxList<Game> games, RxBool isLoading) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SliverToBoxAdapter(
      child: SizedBox(
        height: 200,
        child: Obx(() {
          if (isLoading.value) {
            return const ShimmerHorizontalList();
          }

          if (games.isEmpty) {
            return Center(
              child: AnimatedDefaultTextStyle(
                duration: AppTheme.themeTransitionDuration,
                style: TextStyle(
                  color:
                      isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                ),
                child: const Text('No games available'),
              ),
            );
          }

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: games.length.clamp(0, 10),
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final game = games[index];
              return GameCardHorizontal(
                game: game,
                onTap: () => controller.openGameDetail(game),
              );
            },
          );
        }),
      ),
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
            AnimatedContainer(
              duration: AppTheme.themeTransitionDuration,
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.cardDecoration(context),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ),
            const SizedBox(height: 24),
            Obx(() => AnimatedDefaultTextStyle(
                  duration: AppTheme.themeTransitionDuration,
                  style: TextStyle(
                    fontSize: 15,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                  ),
                  child: Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                  ),
                )),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: controller.onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.zenAccent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
