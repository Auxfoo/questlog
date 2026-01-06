import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/progress_slider.dart';
import '../../../core/widgets/shimmer_loader.dart';
import '../widgets/quick_update_slider.dart';
import '../../../data/models/library_item_model.dart';
import '../controllers/library_controller.dart';

/// Library screen view - Premium dual-mode design.
/// Adapts seamlessly between Light and Dark modes.
class LibraryView extends GetView<LibraryController> {
  const LibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          // Minimal stats header
          _buildStatsHeader(context),

          const SizedBox(height: 24),

          // Animated tab bar
          _buildZenTabBar(context),

          const SizedBox(height: 20),

          // Tab content with smooth transitions
          Expanded(
            child: TabBarView(
              controller: controller.tabController,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildGameList(context, () => controller.playingGames),
                _buildGameList(context, () => controller.backlogGames),
                _buildGameList(context, () => controller.completedGames),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Obx(() => controller.showSearch.value
          ? TextField(
              autofocus: true,
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search games...',
                hintStyle: TextStyle(
                  color:
                      isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                ),
                border: InputBorder.none,
              ),
              onChanged: controller.onSearchChanged,
            )
          : Text(
              'Library',
              style: TextStyle(
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            )),
      actions: [
        IconButton(
          icon: Obx(() => Icon(
                controller.showSearch.value ? Icons.close : Icons.search,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
              )),
          onPressed: controller.toggleSearch,
        ),
        PopupMenuButton<SortMode>(
          icon: Icon(
            Icons.sort_rounded,
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
          onSelected: controller.setSortMode,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: SortMode.dateAdded,
              child: Text('Date Added'),
            ),
            const PopupMenuItem(
              value: SortMode.nameAsc,
              child: Text('Name (A-Z)'),
            ),
            const PopupMenuItem(
              value: SortMode.nameDesc,
              child: Text('Name (Z-A)'),
            ),
            const PopupMenuItem(
              value: SortMode.progressAsc,
              child: Text('Progress (Low-High)'),
            ),
            const PopupMenuItem(
              value: SortMode.progressDesc,
              child: Text('Progress (High-Low)'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AnimatedContainer(
          duration: AppTheme.themeTransitionDuration,
          curve: AppTheme.themeTransitionCurve,
          padding: const EdgeInsets.all(24),
          decoration: AppTheme.cardDecoration(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                  context, 'Total', controller.totalGames.toString()),
              AnimatedContainer(
                duration: AppTheme.themeTransitionDuration,
                width: 1,
                height: 40,
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
              _buildStatItem(
                  context, 'Done', controller.totalCompleted.toString()),
              AnimatedContainer(
                duration: AppTheme.themeTransitionDuration,
                width: 1,
                height: 40,
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
              _buildStatItem(
                context,
                'Progress',
                '${controller.completionRate.toStringAsFixed(0)}%',
                isHighlighted: true,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildStatItem(BuildContext context, String label, String value,
      {bool isHighlighted = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        AnimatedDefaultTextStyle(
          duration: AppTheme.themeTransitionDuration,
          style: TextStyle(
            color: isHighlighted
                ? AppTheme.zenAccent
                : (isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary),
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
          child: Text(value),
        ),
        const SizedBox(height: 4),
        AnimatedDefaultTextStyle(
          duration: AppTheme.themeTransitionDuration,
          style: TextStyle(
            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          child: Text(label),
        ),
      ],
    );
  }

  Widget _buildZenTabBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AnimatedContainer(
        duration: AppTheme.themeTransitionDuration,
        curve: AppTheme.themeTransitionCurve,
        height: 48,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          borderRadius: BorderRadius.circular(14),
          border: isDark ? Border.all(color: AppTheme.darkBorder) : null,
        ),
        child: TabBar(
          controller: controller.tabController,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          indicator: BoxDecoration(
            color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
            borderRadius: BorderRadius.circular(12),
            border: isDark ? Border.all(color: AppTheme.darkBorder) : null,
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          indicatorPadding: const EdgeInsets.all(4),
          labelColor:
              isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          unselectedLabelColor:
              isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: -0.3,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          tabs: const [
            Tab(text: 'Playing'),
            Tab(text: 'Backlog'),
            Tab(text: 'Done'),
          ],
        ),
      ),
    );
  }

  Widget _buildGameList(
      BuildContext context, List<LibraryItem> Function() getItems) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (controller.isLoading.value) {
        return const ShimmerList(itemCount: 5, itemHeight: 100);
      }

      final items = getItems();

      if (items.isEmpty) {
        return _buildEmptyState(context);
      }

      return RefreshIndicator(
        onRefresh: controller.onRefresh,
        color: AppTheme.zenAccent,
        backgroundColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          physics: const BouncingScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = items[index];
            return Dismissible(
              key: Key(item.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.delete_outline,
                    color: Colors.white, size: 30),
              ),
              confirmDismiss: (direction) async {
                return await Get.dialog<bool>(AlertDialog(
                  backgroundColor:
                      isDark ? AppTheme.darkCard : AppTheme.lightCard,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  title: Text('Delete Game?',
                      style: TextStyle(
                          color: isDark
                              ? AppTheme.darkTextPrimary
                              : AppTheme.lightTextPrimary)),
                  content: Text('Remove "${item.gameName}" from your library?',
                      style: TextStyle(
                          color: isDark
                              ? AppTheme.darkTextSecondary
                              : AppTheme.lightTextSecondary)),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(result: false),
                      child: Text('Cancel',
                          style: TextStyle(
                              color: isDark
                                  ? AppTheme.darkTextMuted
                                  : AppTheme.lightTextMuted)),
                    ),
                    TextButton(
                      onPressed: () => Get.back(result: true),
                      child: const Text('Delete',
                          style: TextStyle(color: AppTheme.errorColor)),
                    ),
                  ],
                ));
              },
              onDismissed: (direction) {
                controller.removeFromLibrary(item.id);
              },
              child: _buildZenGameCard(context, item),
            );
          },
        ),
      );
    });
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: AppTheme.themeTransitionDuration,
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.cardDecoration(context),
            child: Icon(
              Icons.library_books_outlined,
              size: 48,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
          ),
          const SizedBox(height: 20),
          AnimatedDefaultTextStyle(
            duration: AppTheme.themeTransitionDuration,
            style: TextStyle(
              fontSize: 18,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
              fontWeight: FontWeight.w600,
            ),
            child: const Text('No games found'),
          ),
          const SizedBox(height: 8),
          AnimatedDefaultTextStyle(
            duration: AppTheme.themeTransitionDuration,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
            child: const Text('Try adding some games or changing search'),
          ),
        ],
      ),
    );
  }

  /// Theme-responsive game card with long-press for details
  Widget _buildZenGameCard(BuildContext context, LibraryItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isExpanded = false.obs;

    return Obx(() {
      final currentProgress =
          controller.progressUpdates[item.id] ?? item.progress;
      final isSaving = controller.savingItems.contains(item.id);

      return GestureDetector(
        onLongPress: () {
          HapticFeedback.mediumImpact();
          isExpanded.value = !isExpanded.value;
        },
        onTap: () => controller.openGameDetail(item),
        child: AnimatedContainer(
          duration: AppTheme.themeTransitionDuration,
          curve: AppTheme.themeTransitionCurve,
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main row: Image + Title + Progress
              Row(
                children: [
                  // Game image with dimmer in dark mode
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ImageDimmer(
                      dimAmount: 0.12,
                      child: item.gameImage != null
                          ? CachedNetworkImage(
                              imageUrl: item.gameImage!,
                              width: 60,
                              height: 80,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                width: 60,
                                height: 80,
                                color: isDark
                                    ? AppTheme.darkSurface
                                    : AppTheme.lightSurface,
                              ),
                            )
                          : Container(
                              width: 60,
                              height: 80,
                              color: isDark
                                  ? AppTheme.darkSurface
                                  : AppTheme.lightSurface,
                              child: Icon(
                                Icons.gamepad_rounded,
                                color: isDark
                                    ? AppTheme.darkTextMuted
                                    : AppTheme.lightTextMuted,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Title and progress
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: AppTheme.themeTransitionDuration,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: isDark
                                ? AppTheme.darkTextPrimary
                                : AppTheme.lightTextPrimary,
                            letterSpacing: -0.3,
                          ),
                          child: Text(
                            item.gameName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Progress bar
                        _buildProgressBar(context, currentProgress),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Progress percentage
                  // Quick Update Slider (One-Tap Interaction)
                  QuickUpdateSlider(
                    initialProgress: currentProgress,
                    isDark: isDark,
                    onChanged: (val) {
                      // Update transient state for standard progress bar
                      controller.onProgressChanged(item.id, val);
                    },
                    onSave: (val) {
                      // Save to backend
                      controller.saveProgress(item.id, val);
                    },
                  ),
                ],
              ),

              // Expandable details (shown on long press)
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: _buildExpandedDetails(
                    context, item, currentProgress, isSaving),
                crossFadeState: isExpanded.value
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 250),
                sizeCurve: Curves.easeOutCubic,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildProgressBar(BuildContext context, int progress) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: AppTheme.themeTransitionDuration,
      height: 6,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress / 100,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.zenAccent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedDetails(BuildContext context, LibraryItem item,
      int currentProgress, bool isSaving) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Divider
          AnimatedContainer(
            duration: AppTheme.themeTransitionDuration,
            height: 1,
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
          const SizedBox(height: 16),

          // Status chip and actions
          Row(
            children: [
              _buildStatusChip(context, item.status),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.swap_horiz,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                  size: 22,
                ),
                onPressed: () => controller.showStatusDialog(item),
                tooltip: 'Change status',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.errorColor, size: 22),
                onPressed: () => _showRemoveDialog(context, item),
                tooltip: 'Remove',
              ),
            ],
          ),

          // Progress slider (for non-completed games)
          if (item.status != GameStatus.completed) ...[
            const SizedBox(height: 12),
            ProgressSlider(
              initialProgress: currentProgress,
              isSaving: isSaving,
              onChanged: (value) {
                controller.onProgressChanged(item.id, value);
              },
              onChangeEnd: (value) {
                controller.saveProgress(item.id, value);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, GameStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getStatusColor(GameStatus status) {
    switch (status) {
      case GameStatus.playing:
        return AppTheme.zenAccent;
      case GameStatus.completed:
        return AppTheme.zenAccent;
      case GameStatus.backlog:
        return AppTheme.backlogColor;
      case GameStatus.dropped:
        return AppTheme.droppedColor;
    }
  }

  void _showRemoveDialog(BuildContext context, LibraryItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      AlertDialog(
        backgroundColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove Game',
          style: TextStyle(
            color:
                isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
        ),
        content: Text(
          'Remove "${item.gameName}" from your library?',
          style: TextStyle(
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.removeFromLibrary(item.id);
            },
            child: const Text(
              'Remove',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}
