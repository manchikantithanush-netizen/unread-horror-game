import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/game_provider.dart';

/// Full-screen dim overlay with a single skip button between chapters.
class TimeSkipOverlay extends StatelessWidget {
  final TimeSkipTarget target;
  final VoidCallback onSkip;
  const TimeSkipOverlay({
    super.key,
    required this.target,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    // BUG FIX #1: label reflects the actual destination.
    final label = target == TimeSkipTarget.morning
        ? 'SKIP TO MORNING'
        : 'SKIP TO EVENING';

    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      alignment: Alignment.center,
      child: ElevatedButton.icon(
        onPressed: onSkip,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          padding:
              const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        icon: const Icon(Icons.fast_forward, size: 26),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ).animate().fadeIn(duration: 400.ms).scale(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1, 1),
          ),
    );
  }
}
