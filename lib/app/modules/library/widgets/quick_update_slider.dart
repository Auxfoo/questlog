import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class QuickUpdateSlider extends StatelessWidget {
  final int progress;
  final bool isDark;

  const QuickUpdateSlider({
    super.key,
    required this.progress,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // Determine text style based on state
    final Color textColor =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return Container(
      height: 48, // Fixed height to prevent layout jumps
      alignment: Alignment.centerLeft,
      child: Text(
        '$progress%',
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 18,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
