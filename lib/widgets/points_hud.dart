import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// Small always-on HUD showing the two point pools (Charisma / Intuition).
/// Flashes a "+N" next to the relevant pool whenever points are gained.
class PointsHud extends StatelessWidget {
  const PointsHud({super.key});

  static const _charismaColor = Color(0xFFFFC93C);
  static const _intuitionColor = Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    return Frosted(
      blur: 24,
      tint: Colors.black.withValues(alpha: 0.32),
      radius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 0.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row(
              icon: Icons.auto_awesome,
              color: _charismaColor,
              value: game.charismaPoints,
              flash: game.lastPointsType == PointType.charisma,
              tick: game.pointsTick,
              amount: game.lastPointsAmount,
            ),
            const SizedBox(height: 7),
            _row(
              icon: Icons.psychology,
              color: _intuitionColor,
              value: game.intuitionPoints,
              flash: game.lastPointsType == PointType.intuition,
              tick: game.pointsTick,
              amount: game.lastPointsAmount,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required Color color,
    required int value,
    required bool flash,
    required int tick,
    required int amount,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        SizedBox(
          width: 26,
          child: Text(
            '$value',
            style: AppText.body(
                size: 14,
                weight: FontWeight.w700,
                color: Colors.white),
          ),
        ),
        // "+N" flash — replays whenever pointsTick changes for this pool.
        if (flash && tick > 0)
          Text(
            '+$amount',
            key: ValueKey('flash-$tick'),
            style: AppText.body(
                size: 12, weight: FontWeight.w700, color: color),
          )
              .animate()
              .fadeIn(duration: 150.ms)
              .moveY(begin: 6, end: -8, duration: 900.ms)
              .fadeOut(delay: 600.ms, duration: 300.ms)
        else
          const SizedBox(width: 0),
      ],
    );
  }
}
