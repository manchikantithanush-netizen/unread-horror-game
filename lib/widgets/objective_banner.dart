import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'scramble_text.dart';

/// In-world HUD for the current objective. Shows as a full banner for ~5s,
/// then retracts into a small circular tab the player can tap to re-expand.
/// Styling is matte and restrained — no glow.
class ObjectiveBanner extends StatelessWidget {
  const ObjectiveBanner({super.key});

  // Muted, matte palette.
  static const _surface = Color(0xF216181C);
  static const _surfaceSolid = Color(0xFF1C1F24);
  static const _badge = Color(0xFF262A31);
  static const _icon = Color(0xFFAAB4C5);
  static const _label = Color(0xFF8A93A3);
  static const _hairline = Color(0x14FFFFFF);

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    if (!game.hasObjective) return const SizedBox.shrink();

    final topInset = MediaQuery.of(context).padding.top;
    final expanded = game.objectiveExpanded;

    return Stack(
      children: [
        // Expanded banner — slides down from the top.
        Positioned(
          top: topInset + 8,
          left: 12,
          right: 56, // leave the pause button reachable
          child: IgnorePointer(
            ignoring: !expanded,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              offset: expanded ? Offset.zero : const Offset(0, -0.35),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: expanded ? 1 : 0,
                child: _card(game),
              ),
            ),
          ),
        ),

        // Collapsed tab — a circle docked on the left edge.
        Positioned(
          top: topInset + 60,
          left: 12,
          child: IgnorePointer(
            ignoring: expanded,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              scale: expanded ? 0.5 : 1,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: expanded ? 0 : 1,
                child: _circle(game),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(GameProvider game) {
    return Frosted(
      blur: 18,
      tint: _surface,
      radius: BorderRadius.circular(16),
      border: Border.all(color: _hairline),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _badgeIcon(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OBJECTIVE',
                    style: AppText.body(
                      size: 10,
                      weight: FontWeight.w600,
                      color: _label,
                      spacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 3),
                  ScrambleText(
                    text: game.objectiveTitle ?? '',
                    style: AppText.body(size: 14.5, weight: FontWeight.w600),
                  ),
                  if (game.objectiveDetail != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      game.objectiveDetail!,
                      style: AppText.body(
                        size: 12.5,
                        color: AppColors.textSecondary,
                        height: 1.25,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: game.toggleObjective,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(Icons.expand_less, color: _label, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(GameProvider game) {
    return GestureDetector(
      onTap: game.toggleObjective,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _surfaceSolid,
          border: Border.all(color: _hairline),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.flag_rounded, color: _icon, size: 20),
      ),
    );
  }

  Widget _badgeIcon() {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: _badge,
      ),
      child: const Icon(Icons.flag_rounded, color: _icon, size: 18),
    );
  }
}
