import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class PauseMenu extends StatefulWidget {
  const PauseMenu({super.key});

  @override
  State<PauseMenu> createState() => _PauseMenuState();
}

class _PauseMenuState extends State<PauseMenu> {
  bool _confirmRestart = false;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();

    return Container(
      color: Colors.black.withValues(alpha: 0.8),
      alignment: Alignment.center,
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: const Color(0xFF18181B),
          border: Border.all(color: const Color(0xFF27272A)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _confirmRestart ? 'RESET GAME?' : 'PAUSED',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 24),
            if (_confirmRestart)
              ..._confirmButtons(game)
            else
              ..._mainButtons(game),
          ],
        ),
      ).animate().scale(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1, 1),
            duration: 200.ms,
          ),
    );
  }

  List<Widget> _mainButtons(GameProvider game) {
    return [
      _menuButton('RESUME', game.resume, primary: true),
      _menuButton('LOAD CHECKPOINT', () => game.loadGame()),
      _menuButton('RESTART GAME', () => setState(() => _confirmRestart = true),
          danger: true),
      _menuButton('EXIT TO MENU', game.exitToMenu, muted: true),
    ];
  }

  List<Widget> _confirmButtons(GameProvider game) {
    return [
      const Padding(
        padding: EdgeInsets.only(bottom: 22),
        child: Text(
          'This erases all progress and saved data, and starts the game over '
          'from the very beginning. This cannot be undone.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFA1A1AA),
            fontSize: 13.5,
            height: 1.5,
          ),
        ),
      ),
      _menuButton('DELETE & RESTART', () => game.restartGame(), danger: true),
      _menuButton('CANCEL', () => setState(() => _confirmRestart = false),
          muted: true),
    ];
  }

  Widget _menuButton(
    String label,
    VoidCallback onTap, {
    bool primary = false,
    bool danger = false,
    bool muted = false,
  }) {
    Color bg;
    Color fg;
    Color? border;
    if (primary) {
      bg = Colors.white;
      fg = Colors.black;
    } else if (danger) {
      bg = const Color(0x33991B1B);
      fg = const Color(0xFFEF4444);
      border = const Color(0x80991B1B);
    } else if (muted) {
      bg = const Color(0xFF18181B);
      fg = const Color(0xFF71717A);
      border = const Color(0xFF27272A);
    } else {
      bg = const Color(0xFF27272A);
      fg = Colors.white;
      border = const Color(0xFF3F3F46);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: border != null
                  ? BorderSide(color: border)
                  : BorderSide.none,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight:
                  primary ? FontWeight.bold : FontWeight.w500,
              letterSpacing: 1,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
