import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/audio_service.dart';

/// Opening cinematic: "An Indie Experience" -> "BY THANUSH" -> flash.
class CinematicIntroScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const CinematicIntroScreen({super.key, required this.onComplete});

  @override
  State<CinematicIntroScreen> createState() => _CinematicIntroScreenState();
}

class _CinematicIntroScreenState extends State<CinematicIntroScreen> {
  int _step = 0;
  final _audio = AudioService.instance;
  final List<Timer> _timers = [];

  @override
  void initState() {
    super.initState();
    _run();
  }

  void _run() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _step = 1);
    _audio.playSend();

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _step = 3);
    _audio.playReceive();

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    widget.onComplete();
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: _buildStep(),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 1:
        return Text(
          'AN INDIE EXPERIENCE',
          key: const ValueKey('s1'),
          style: GoogleFonts.robotoMono(
            color: const Color(0xFF6B7280),
            fontSize: 14,
            letterSpacing: 6,
            fontWeight: FontWeight.w300,
          ),
        ).animate().fadeIn(duration: 1500.ms);
      case 3:
        return Container(
          key: const ValueKey('s3'),
          color: Colors.white.withValues(alpha: 0.05),
        ).animate().fadeIn(duration: 300.ms);
      default:
        return const SizedBox.shrink();
    }
  }
}
