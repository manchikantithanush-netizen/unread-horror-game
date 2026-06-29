import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

/// Cinematic full-screen chapter title card.
class ChapterTitleOverlay extends StatelessWidget {
  final String title;
  final String subtitle;
  const ChapterTitleOverlay({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: GoogleFonts.notoSerif(
              color: Colors.white,
              fontSize: 46,
              letterSpacing: 8,
            ),
          )
              .animate()
              .fadeIn(duration: 900.ms)
              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
          const SizedBox(height: 16),
          Container(height: 1, color: const Color(0xFFDC2626))
              .animate()
              .custom(
                duration: 1000.ms,
                delay: 500.ms,
                builder: (context, value, child) => SizedBox(
                  width: 240 * value,
                  child: child,
                ),
              ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            style: GoogleFonts.notoSerif(
              color: const Color(0xFF94A3B8),
              fontSize: 18,
              fontStyle: FontStyle.italic,
            ),
          ).animate().fadeIn(delay: 1000.ms, duration: 600.ms).moveY(
                begin: 20,
                end: 0,
                delay: 1000.ms,
                duration: 600.ms,
              ),
        ],
      ),
    );
  }
}
