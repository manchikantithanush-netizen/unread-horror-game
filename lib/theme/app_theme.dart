import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central design language for UNREAD's in-world phone UI.
///
/// The look targets a believable modern iOS messaging app: true blacks,
/// frosted-glass chrome, iMessage-style bubbles and the SF-like Inter face.
class AppColors {
  // Surfaces
  static const Color black = Color(0xFF000000);
  static const Color chatBg = Color(0xFF000000);
  static const Color listBg = Color(0xFF0B0B0D);

  // Bubbles
  static const Color received = Color(0xFF2C2C2E); // iOS systemGray5 (dark)
  static const List<Color> sentGradient = [
    Color(0xFF0A84FF), // top — iOS blue
    Color(0xFF0066FF), // bottom
  ];

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8E93); // iOS systemGray
  static const Color textTertiary = Color(0xFF636366);

  // Accents
  static const Color blue = Color(0xFF0A84FF);
  static const Color green = Color(0xFF30D158);
  static const Color separator = Color(0x1AFFFFFF);
  static const Color hairline = Color(0x33FFFFFF);
}

/// SF Pro is proprietary; Inter is the closest open face and reads as native.
class AppText {
  static TextStyle body({
    double size = 16,
    Color color = AppColors.textPrimary,
    FontWeight weight = FontWeight.w400,
    double height = 1.3,
    double? spacing,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        letterSpacing: spacing,
      );
}

/// Frosted-glass bar — a real blur of whatever sits behind it, with a
/// translucent tint on top. Used for nav bars, input docks and the home dock.
class Frosted extends StatelessWidget {
  final Widget child;
  final double blur;
  final Color tint;
  final BorderRadius? radius;
  final Border? border;

  const Frosted({
    super.key,
    required this.child,
    this.blur = 22,
    this.tint = const Color(0xCC0A0A0C),
    this.radius,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final clip = radius ?? BorderRadius.zero;
    return ClipRRect(
      borderRadius: clip,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: clip,
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}
