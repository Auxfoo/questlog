import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A slider widget for tracking game completion progress.
class ProgressSlider extends StatefulWidget {
  const ProgressSlider({
    super.key,
    required this.initialProgress,
    required this.onChanged,
    required this.onChangeEnd,
    this.isSaving = false,
  });

  final int initialProgress;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onChangeEnd;
  final bool isSaving;

  @override
  State<ProgressSlider> createState() => _ProgressSliderState();
}

class _ProgressSliderState extends State<ProgressSlider> {
  late double _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.initialProgress.toDouble();
  }

  @override
  void didUpdateWidget(ProgressSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialProgress != widget.initialProgress) {
      _currentValue = widget.initialProgress.toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _currentValue.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress label with percentage
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress: $progress%',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            if (widget.isSaving)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Text(
                _getProgressLabel(progress),
                style: TextStyle(
                  color: _getProgressColor(progress),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // The slider
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: _getProgressColor(progress),
            inactiveTrackColor: Colors.grey.shade300,
            thumbColor: _getProgressColor(progress),
            overlayColor: _getProgressColor(progress).withValues(alpha: 0.2),
            trackHeight: 8,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
          ),
          child: Slider(
            value: _currentValue,
            min: 0,
            max: 100,
            divisions: 20,
            label: '$progress%',
            onChanged: widget.isSaving
                ? null
                : (value) {
                    setState(() {
                      _currentValue = value;
                    });
                    widget.onChanged(value.round());
                  },
            onChangeEnd: widget.isSaving
                ? null
                : (value) {
                    widget.onChangeEnd(value.round());
                  },
          ),
        ),

        // Progress bar visualization
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: _currentValue / 100,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(
              _getProgressColor(progress),
            ),
            minHeight: 8,
          ),
        ),

        // Milestone markers
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildMilestone('0%', progress >= 0),
            _buildMilestone('25%', progress >= 25),
            _buildMilestone('50%', progress >= 50),
            _buildMilestone('75%', progress >= 75),
            _buildMilestone('100%', progress >= 100),
          ],
        ),
      ],
    );
  }

  Widget _buildMilestone(String label, bool reached) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        color: reached ? AppTheme.primaryColor : Colors.grey,
        fontWeight: reached ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  String _getProgressLabel(int progress) {
    if (progress == 0) return 'Not started';
    if (progress < 25) return 'Just started';
    if (progress < 50) return 'In progress';
    if (progress < 75) return 'Halfway there';
    if (progress < 100) return 'Almost done';
    return 'Completed! 🎉';
  }

  Color _getProgressColor(int progress) {
    if (progress < 25) return Colors.red.shade400;
    if (progress < 50) return Colors.orange.shade400;
    if (progress < 75) return Colors.blue.shade400;
    if (progress < 100) return Colors.green.shade400;
    return AppTheme.primaryColor;
  }
}
