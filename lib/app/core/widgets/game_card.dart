import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/models/game_model.dart';
import '../theme/app_theme.dart';

/// Theme-responsive game card with hover/press animations.
class GameCard extends StatefulWidget {
  const GameCard({
    super.key,
    required this.game,
    required this.onTap,
  });

  final Game game;
  final VoidCallback onTap;

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _liftAnimation;
  late Animation<double> _glowAnimation;
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    // Lift effect - moves card up slightly
    _liftAnimation = Tween<double>(begin: 0.0, end: -6.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    // Glow intensity
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHoverChange(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _controller.forward();
    } else if (!_isPressed) {
      _controller.reverse();
    }
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    if (!_isHovered) {
      _controller.reverse();
    }
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    if (!_isHovered) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Padding to allow room for lift animation
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: MouseRegion(
        onEnter: (_) => _onHoverChange(true),
        onExit: (_) => _onHoverChange(false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _liftAnimation.value),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: isDark
                        ? Border.all(
                            color: Color.lerp(
                              AppTheme.darkBorder,
                              AppTheme.zenAccent,
                              _glowAnimation.value * 0.6,
                            )!,
                            width: 1 + (_glowAnimation.value * 1),
                          )
                        : null,
                    boxShadow: [
                      if (isDark)
                        BoxShadow(
                          color: AppTheme.zenAccent
                              .withValues(alpha: _glowAnimation.value * 0.35),
                          blurRadius: 20 * _glowAnimation.value,
                          spreadRadius: 2 * _glowAnimation.value,
                        )
                      else
                        BoxShadow(
                          color: Colors.black.withValues(
                              alpha: 0.08 + (_glowAnimation.value * 0.12)),
                          blurRadius: 25 + (15 * _glowAnimation.value),
                          offset: Offset(0, 8 + (6 * _glowAnimation.value)),
                        ),
                    ],
                  ),
                  child: child,
                ),
              );
            },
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

                  // Hover highlight overlay
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _isHovered || _isPressed ? 1.0 : 0.0,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.zenAccent.withValues(alpha: 0.4),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(20),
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
                          widget.game.name,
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
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _isHovered || _isPressed
                                    ? AppTheme.zenAccent.withValues(alpha: 1.0)
                                    : AppTheme.zenAccent,
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: _isHovered || _isPressed
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.zenAccent
                                              .withValues(alpha: 0.5),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : null,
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
                                    widget.game.rating.toStringAsFixed(1),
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
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.game.backgroundImage == null) {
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
          imageUrl: widget.game.backgroundImage!,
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
        // Hover brightness effect
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          color: _isHovered || _isPressed
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.transparent,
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

/// Horizontal game card for lists with hover/press animations
class GameCardHorizontal extends StatefulWidget {
  const GameCardHorizontal({
    super.key,
    required this.game,
    required this.onTap,
  });

  final Game game;
  final VoidCallback onTap;

  @override
  State<GameCardHorizontal> createState() => _GameCardHorizontalState();
}

class _GameCardHorizontalState extends State<GameCardHorizontal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _liftAnimation;
  late Animation<double> _glowAnimation;
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _liftAnimation = Tween<double>(begin: 0.0, end: -4.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHoverChange(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _controller.forward();
    } else if (!_isPressed) {
      _controller.reverse();
    }
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    if (!_isHovered) {
      _controller.reverse();
    }
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    if (!_isHovered) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Padding to allow room for lift animation
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: MouseRegion(
        onEnter: (_) => _onHoverChange(true),
        onExit: (_) => _onHoverChange(false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _liftAnimation.value),
                child: Container(
                  width: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: isDark
                        ? Border.all(
                            color: Color.lerp(
                              AppTheme.darkBorder,
                              AppTheme.zenAccent,
                              _glowAnimation.value * 0.6,
                            )!,
                            width: 1 + (_glowAnimation.value * 1),
                          )
                        : null,
                    boxShadow: [
                      if (isDark)
                        BoxShadow(
                          color: AppTheme.zenAccent
                              .withValues(alpha: _glowAnimation.value * 0.3),
                          blurRadius: 16 * _glowAnimation.value,
                          spreadRadius: 1 * _glowAnimation.value,
                        )
                      else
                        BoxShadow(
                          color: Colors.black.withValues(
                              alpha: 0.06 + (_glowAnimation.value * 0.1)),
                          blurRadius: 20 + (12 * _glowAnimation.value),
                          offset: Offset(0, 6 + (4 * _glowAnimation.value)),
                        ),
                    ],
                  ),
                  child: child,
                ),
              );
            },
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

                  // Hover border overlay
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _isHovered || _isPressed ? 1.0 : 0.0,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.zenAccent.withValues(alpha: 0.5),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),

                  // Title only
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Text(
                      widget.game.name,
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
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.game.backgroundImage == null) {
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
          imageUrl: widget.game.backgroundImage!,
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
        // Hover brightness effect
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          color: _isHovered || _isPressed
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.transparent,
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
