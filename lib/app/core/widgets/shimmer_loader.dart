import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_theme.dart';

/// Theme-responsive shimmer loader
class ShimmerGameCard extends StatelessWidget {
  const ShimmerGameCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
      highlightColor: isDark ? AppTheme.darkCardElevated : AppTheme.lightCard,
      child: AnimatedContainer(
        duration: AppTheme.themeTransitionDuration,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
          borderRadius: BorderRadius.circular(20),
          border: isDark ? Border.all(color: AppTheme.darkBorder) : null,
        ),
      ),
    );
  }
}

/// A generic shimmer container for custom layouts.
class ShimmerContainer extends StatelessWidget {
  const ShimmerContainer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
      highlightColor: isDark ? AppTheme.darkCardElevated : AppTheme.lightCard,
      child: AnimatedContainer(
        duration: AppTheme.themeTransitionDuration,
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
          borderRadius: BorderRadius.circular(borderRadius),
          border: isDark ? Border.all(color: AppTheme.darkBorder) : null,
        ),
      ),
    );
  }
}

/// Shimmer loader for a list of items.
class ShimmerList extends StatelessWidget {
  const ShimmerList({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 100,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        children: List.generate(
          itemCount,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ShimmerContainer(
              width: double.infinity,
              height: itemHeight,
              borderRadius: 20,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shimmer for horizontal game list
class ShimmerHorizontalList extends StatelessWidget {
  const ShimmerHorizontalList({
    super.key,
    this.itemCount = 5,
    this.itemWidth = 140,
    this.itemHeight = 200,
  });

  final int itemCount;
  final double itemWidth;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          return ShimmerContainer(
            width: itemWidth,
            height: itemHeight,
            borderRadius: 16,
          );
        },
      ),
    );
  }
}

/// Shimmer for game detail page
class ShimmerGameDetail extends StatelessWidget {
  const ShimmerGameDetail({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
      highlightColor: isDark ? AppTheme.darkCardElevated : AppTheme.lightCard,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header image
            AnimatedContainer(
              duration: AppTheme.themeTransitionDuration,
              height: 280,
              width: double.infinity,
              color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  AnimatedContainer(
                    duration: AppTheme.themeTransitionDuration,
                    height: 28,
                    width: 200,
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Rating & info
                  Row(
                    children: [
                      AnimatedContainer(
                        duration: AppTheme.themeTransitionDuration,
                        height: 28,
                        width: 70,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkCard
                              : AppTheme.lightSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 12),
                      AnimatedContainer(
                        duration: AppTheme.themeTransitionDuration,
                        height: 28,
                        width: 90,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkCard
                              : AppTheme.lightSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Description lines
                  ...List.generate(
                    4,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnimatedContainer(
                        duration: AppTheme.themeTransitionDuration,
                        height: 16,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkCard
                              : AppTheme.lightSurface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
