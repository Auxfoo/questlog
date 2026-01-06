import 'package:flutter/material.dart';
import 'dart:ui';

/// Application theme configuration.
/// Premium "Apple-like" dual-mode design system with smooth transitions.
abstract class AppTheme {
  // ═══════════════════════════════════════════════════════════════
  // TRANSITION DURATION
  // ═══════════════════════════════════════════════════════════════

  static const Duration themeTransitionDuration = Duration(milliseconds: 400);
  static const Curve themeTransitionCurve = Curves.easeInOut;

  // ═══════════════════════════════════════════════════════════════
  // SHARED ACCENT (4.5:1 contrast on both modes)
  // ═══════════════════════════════════════════════════════════════

  static const Color zenAccent = Color(0xFF34C759); // Sage Green
  static const Color zenAccentSoft = Color(0x2034C759); // 12% opacity
  static const Color zenAccentMuted = Color(0xFF30D158); // Brighter variant

  // ═══════════════════════════════════════════════════════════════
  // LIGHT MODE PALETTE
  // ═══════════════════════════════════════════════════════════════

  // Backgrounds
  static const Color lightCanvas = Color(0xFFFFFFFF); // Pure white
  static const Color lightSurface = Color(0xFFF5F5F7); // Off-white
  static const Color lightCard = Color(0xFFFFFFFF); // Card background
  static const Color lightCardElevated = Color(0xFFFFFFFF); // Same, uses shadow

  // Text
  static const Color lightTextPrimary = Color(0xFF1D1D1F); // Jet Black
  static const Color lightTextSecondary = Color(0xFF86868B); // Slate Gray
  static const Color lightTextMuted = Color(0xFFAEAEB2); // Light gray

  // Borders & Dividers
  static const Color lightBorder = Color(0xFFE5E5EA); // Light border
  static const Color lightDivider = Color(0xFFD1D1D6); // Divider

  // ═══════════════════════════════════════════════════════════════
  // DARK MODE PALETTE (OLED Optimized)
  // ═══════════════════════════════════════════════════════════════

  // Backgrounds
  static const Color darkCanvas = Color(0xFF000000); // True OLED black
  static const Color darkSurface = Color(0xFF0D0D0D); // Slightly lifted
  static const Color darkCard = Color(0xFF1C1C1E); // Elevated cards
  static const Color darkCardElevated = Color(0xFF2C2C2E); // Higher elevation

  // Text
  static const Color darkTextPrimary =
      Color(0xFFF5F5F7); // High-emittance white
  static const Color darkTextSecondary = Color(0xFFA1A1A6); // Muted silver
  static const Color darkTextMuted = Color(0xFF636366); // Dim gray

  // Borders & Dividers (subtle white)
  static const Color darkBorder = Color(0x1AFFFFFF); // 10% white
  static const Color darkDivider = Color(0x33FFFFFF); // 20% white

  // ═══════════════════════════════════════════════════════════════
  // LEGACY ALIASES (for compatibility)
  // ═══════════════════════════════════════════════════════════════

  static const Color primaryColor = zenAccent;
  static const Color primaryLight = zenAccentMuted;
  static const Color primaryDark = Color(0xFF248A3D);
  static const Color accentColor = zenAccent;
  static const Color accentLight = zenAccentMuted;

  // Legacy background aliases
  static const Color lightBackground = lightCanvas;
  static const Color darkBackground = darkCanvas;

  // Status colors
  static const Color successColor = zenAccent;
  static const Color warningColor = Color(0xFFFF9F0A);
  static const Color errorColor = Color(0xFFFF453A);
  static const Color infoColor = Color(0xFF5E5CE6);

  // Game status (unified accent)
  static const Color playingColor = zenAccent;
  static const Color completedColor = zenAccent;
  static const Color backlogColor = Color(0xFF8E8E93);
  static const Color droppedColor = Color(0xFF636366);

  // ═══════════════════════════════════════════════════════════════
  // HELPER: Get elevation (shadow for light, border for dark)
  // ═══════════════════════════════════════════════════════════════

  static BoxDecoration cardDecoration(BuildContext context,
      {double radius = 20}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BoxDecoration(
      color: isDark ? darkCard : lightCard,
      borderRadius: BorderRadius.circular(radius),
      border: isDark ? Border.all(color: darkBorder, width: 1) : null,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 30,
                offset: const Offset(0, 10),
                spreadRadius: 0,
              ),
            ],
    );
  }

  static BoxDecoration cardDecorationElevated(BuildContext context,
      {double radius = 20}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BoxDecoration(
      color: isDark ? darkCardElevated : lightCard,
      borderRadius: BorderRadius.circular(radius),
      border: isDark ? Border.all(color: darkBorder, width: 1) : null,
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 40,
                offset: const Offset(0, 15),
                spreadRadius: 0,
              ),
            ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // LIGHT THEME
  // ═══════════════════════════════════════════════════════════════

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: zenAccent,
      scaffoldBackgroundColor: lightCanvas,
      colorScheme: const ColorScheme.light(
        primary: zenAccent,
        primaryContainer: zenAccentSoft,
        secondary: zenAccent,
        secondaryContainer: zenAccentSoft,
        surface: lightSurface,
        error: errorColor,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: lightTextPrimary,
        titleTextStyle: TextStyle(
          color: lightTextPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: lightCard,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: zenAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: zenAccent,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: const BorderSide(color: lightBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: zenAccent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorColor, width: 1),
        ),
        hintStyle: const TextStyle(color: lightTextMuted),
        labelStyle: const TextStyle(color: lightTextSecondary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: zenAccent,
        unselectedItemColor: lightTextMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: zenAccentSoft,
        labelStyle:
            const TextStyle(color: zenAccent, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: lightDivider,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: zenAccent,
        linearTrackColor: lightBorder,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: zenAccent,
        inactiveTrackColor: lightBorder,
        thumbColor: zenAccent,
        overlayColor: zenAccent.withValues(alpha: 0.2),
        trackHeight: 4,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: lightTextPrimary,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: lightTextPrimary,
        unselectedLabelColor: lightTextMuted,
        indicator: BoxDecoration(
          color: lightCard,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DARK THEME (OLED Optimized)
  // ═══════════════════════════════════════════════════════════════

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: zenAccent,
      scaffoldBackgroundColor: darkCanvas,
      colorScheme: const ColorScheme.dark(
        primary: zenAccent,
        primaryContainer: Color(0xFF0A3D1A),
        secondary: zenAccent,
        secondaryContainer: Color(0xFF0A3D1A),
        surface: darkSurface,
        error: errorColor,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: darkTextPrimary,
        titleTextStyle: TextStyle(
          color: darkTextPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: darkCard,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: zenAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkTextSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCard,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: zenAccent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorColor, width: 1),
        ),
        hintStyle: const TextStyle(color: darkTextMuted),
        labelStyle: const TextStyle(color: darkTextSecondary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: zenAccent,
        unselectedItemColor: darkTextMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: zenAccentSoft,
        labelStyle:
            const TextStyle(color: zenAccentMuted, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: darkDivider,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: zenAccent,
        linearTrackColor: darkBorder,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: zenAccent,
        inactiveTrackColor: darkBorder,
        thumbColor: zenAccent,
        overlayColor: zenAccent.withValues(alpha: 0.2),
        trackHeight: 4,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkCard,
        contentTextStyle: const TextStyle(color: darkTextPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: darkTextPrimary,
        unselectedLabelColor: darkTextMuted,
        indicator: BoxDecoration(
          color: darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: darkBorder, width: 1),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════

/// Frosted glass container for navigation bars
class FrostedGlass extends StatelessWidget {
  const FrostedGlass({
    super.key,
    required this.child,
    this.blur = 20,
    this.opacity = 0.8,
  });

  final Widget child;
  final double blur;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: (isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas)
                .withValues(alpha: opacity),
            border: Border(
              top: BorderSide(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                width: 0.5,
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Image dimmer for dark mode (reduces brightness of game art)
class ImageDimmer extends StatelessWidget {
  const ImageDimmer({
    super.key,
    required this.child,
    this.dimAmount = 0.15,
  });

  final Widget child;
  final double dimAmount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        child,
        if (isDark)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: dimAmount),
              ),
            ),
          ),
      ],
    );
  }
}
