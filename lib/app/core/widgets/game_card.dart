import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/models/game_model.dart';
import '../theme/app_theme.dart';

/// Theme-responsive game card with shadows (light) or borders (dark).
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.game,
    required this.onTap,
  });

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.themeTransitionDuration,
        curve: AppTheme.themeTransitionCurve,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: isDark ? Border.all(color: AppTheme.darkBorder) : null,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 25,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image with dark mode dimming
              _buildImage(context),

              // Gradient overlay - subtle and elegant
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.3),
                      Colors.black.withValues(alpha: 0.85),
                    ],
                    stops: const [0.35, 0.6, 1.0],
                  ),
                ),
              ),

              // Content - simplified information hierarchy
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Game title only
                    Text(
                      game.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Minimal rating chip with accent color
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.zenAccent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                game.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (game.backgroundImage == null) {
      return AnimatedContainer(
        duration: AppTheme.themeTransitionDuration,
        color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
        child: Center(
          child: Icon(
            Icons.gamepad_rounded,
            size: 40,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: game.backgroundImage!,
          fit: BoxFit.cover,
          placeholder: (context, url) => AnimatedContainer(
            duration: AppTheme.themeTransitionDuration,
            color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.zenAccent,
                ),
              ),
            ),
          ),
          errorWidget: (context, url, error) => AnimatedContainer(
            duration: AppTheme.themeTransitionDuration,
            color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
            child: Center(
              child: Icon(
                Icons.broken_image_rounded,
                size: 40,
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ),
          ),
        ),
        // Image dimmer for dark mode
        if (isDark)
          Container(
            color: Colors.black.withValues(alpha: 0.12),
          ),
      ],
    );
  }
}

/// Horizontal game card for lists - even more minimal
class GameCardHorizontal extends StatelessWidget {
  const GameCardHorizontal({
    super.key,
    required this.game,
    required this.onTap,
  });

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.themeTransitionDuration,
        curve: AppTheme.themeTransitionCurve,
        width: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: isDark ? Border.all(color: AppTheme.darkBorder) : null,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image with dark mode dimming
              _buildImage(context),

              // Subtle gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.75),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),

              // Title only
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Text(
                  game.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (game.backgroundImage == null) {
      return AnimatedContainer(
        duration: AppTheme.themeTransitionDuration,
        color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
        child: Icon(
          Icons.gamepad_rounded,
          color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: game.backgroundImage!,
          fit: BoxFit.cover,
          placeholder: (context, url) => AnimatedContainer(
            duration: AppTheme.themeTransitionDuration,
            color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
          ),
          errorWidget: (context, url, error) => AnimatedContainer(
            duration: AppTheme.themeTransitionDuration,
            color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
            child: Icon(
              Icons.broken_image_rounded,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
          ),
        ),
        // Image dimmer for dark mode
        if (isDark)
          Container(
            color: Colors.black.withValues(alpha: 0.12),
          ),
      ],
    );
  }
}
