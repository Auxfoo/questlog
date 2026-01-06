import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';

class QuickUpdateSlider extends StatefulWidget {
  final int initialProgress;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onSave;
  final bool isDark;

  const QuickUpdateSlider({
    super.key,
    required this.initialProgress,
    required this.onChanged,
    required this.onSave,
    required this.isDark,
  });

  @override
  State<QuickUpdateSlider> createState() => _QuickUpdateSliderState();
}

class _QuickUpdateSliderState extends State<QuickUpdateSlider>
    with SingleTickerProviderStateMixin {
  late double _currentProgress;
  bool _isEditing = false;
  Timer? _inactivityTimer;

  // Animation for the text scaling
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _currentProgress = widget.initialProgress.toDouble();
    _scaleController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
        CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack));
  }

  @override
  void didUpdateWidget(QuickUpdateSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing && widget.initialProgress != oldWidget.initialProgress) {
      _currentProgress = widget.initialProgress.toDouble();
    }
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    _scaleController.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() => _isEditing = true);
    _scaleController.forward();
    _resetInactivityTimer();
  }

  void _stopEditing() {
    if (!mounted) return;
    widget.onSave(_currentProgress.round());
    _scaleController.reverse();
    setState(() => _isEditing = false);
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(seconds: 3), _stopEditing);
  }

  @override
  Widget build(BuildContext context) {
    final progressVal = _currentProgress.round();
    final isComplete = progressVal == 100;

    // Determine text style based on state
    final Color textColor = _isEditing || isComplete
        ? AppTheme.zenAccent
        : (widget.isDark
            ? AppTheme.darkTextSecondary
            : AppTheme.lightTextSecondary);

    return GestureDetector(
      onTap: _startEditing,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 48, // Fixed height to prevent layout jumps
        alignment: Alignment.centerLeft,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            // The Slider (visible only when editing)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _isEditing ? 1.0 : 0.0,
              child: SizedBox(
                width: 150, // Limit width of slider
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppTheme.zenAccent,
                    inactiveTrackColor: widget.isDark
                        ? Colors.grey.shade800
                        : Colors.grey.shade300,
                    thumbColor: AppTheme.zenAccent,
                    overlayColor: AppTheme.zenAccent.withValues(alpha: 0.2),
                    trackHeight: 6,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 10),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 20),
                  ),
                  child: Slider(
                    value: _currentProgress,
                    min: 0,
                    max: 100,
                    divisions: 100,
                    onChanged: (val) {
                      _resetInactivityTimer();
                      setState(() => _currentProgress = val);
                      widget.onChanged(val.round());
                      HapticFeedback.selectionClick();
                    },
                    onChangeEnd: (val) {
                      // Keep editing mode open for a moment
                      _resetInactivityTimer();
                      // Save optional here if we want instant save on drag end
                      widget.onSave(val.round());
                    },
                  ),
                ),
              ),
            ),

            // The Text (Animates position and scale)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              left: _isEditing ? 160 : 0, // Move text right when slider appears
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Text(
                  '$progressVal%',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    letterSpacing: -0.5,
                    shadows: (_isEditing || isComplete)
                        ? [
                            BoxShadow(
                              color: AppTheme.zenAccent.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
