import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Glitching red "UNREAD" save signal — the same eerie indicator the startup
/// warning teaches the player to recognize. (Intentionally shows the game
/// title rather than the word "SAVING" — it's the in-world save glyph.)
class AutoSaveIndicator extends StatefulWidget {
  final bool large;
  const AutoSaveIndicator({super.key, this.large = false});

  @override
  State<AutoSaveIndicator> createState() => _AutoSaveIndicatorState();
}

class _AutoSaveIndicatorState extends State<AutoSaveIndicator> {
  static const _target = 'UNREAD';
  static const _chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*()';
  final _rng = Random();
  String _text = _target;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      setState(() {
        _text = _target.split('').map((letter) {
          if (_rng.nextDouble() > 0.7) {
            return _chars[_rng.nextInt(_chars.length)];
          }
          return letter;
        }).join();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.save,
            color: const Color(0xFFEF4444), size: widget.large ? 30 : 22),
        const SizedBox(width: 10),
        Text(
          _text,
          style: GoogleFonts.robotoMono(
            color: const Color(0xFFEF4444),
            fontWeight: FontWeight.bold,
            fontSize: widget.large ? 26 : 20,
            letterSpacing: 4,
          ),
        ),
      ],
    );
  }
}
