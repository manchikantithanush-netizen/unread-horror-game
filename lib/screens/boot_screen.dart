import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Power-on sequence for the in-world phone — the "Vanta X1" running
/// "VoidOS 13". Plays once when the player opens the phone, then hands off
/// to the home screen via [onComplete].
class BootScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const BootScreen({super.key, required this.onComplete});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  static const _accent = Color(0xFF2A8CFF);
  static const _accentLight = Color(0xFF7FD4FF);

  // Boot steps, paced across the loading bar's fill (progress 0.14 → 0.9).
  static const _steps = <String>[
    'Initializing VoidOS…',
    'Verifying system integrity…',
    'Mounting secure storage…',
    'Loading kernel modules…',
    'Starting services…',
    'Restoring session…',
  ];

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7600),
    )
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onComplete();
      })
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Maps progress [a..b] onto [0..1], clamped — used to stage each element.
  double _seg(double p, double a, double b) =>
      ((p - a) / (b - a)).clamp(0.0, 1.0);

  void _skip() {
    if (_c.value > 0.25 && _c.value < 0.9) {
      _c.animateTo(1.0, duration: const Duration(milliseconds: 320));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skip,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final p = _c.value;
          final logoIn = Curves.easeOut.transform(_seg(p, 0.0, 0.22));
          final logoScale =
              0.9 + 0.1 * Curves.easeOutBack.transform(_seg(p, 0.0, 0.4));
          final bar = Curves.easeInOutCubic.transform(_seg(p, 0.12, 0.9));
          final spin = p * math.pi * 4;
          final glow = 0.6 + 0.4 * math.sin(p * math.pi * 2);
          final fadeOut = 1 - _seg(p, 0.93, 1.0);

          return Opacity(
            opacity: fadeOut,
            child: Container(
              color: Colors.black,
              child: Stack(
                children: [
                  // Logo mark + wordmark, centred.
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Opacity(
                          opacity: logoIn,
                          child: Transform.scale(
                            scale: logoScale,
                            child: SizedBox(
                              width: 118,
                              height: 118,
                              child: CustomPaint(
                                painter: _VantaMark(spin: spin, glow: glow),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 34),
                        Opacity(
                          opacity: _seg(p, 0.12, 0.42),
                          child: _wordmark(),
                        ),
                      ],
                    ),
                  ),

                  // OS label + loading bar, near the bottom.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 88,
                    child: Opacity(
                      opacity: _seg(p, 0.18, 0.45),
                      child: Column(
                        children: [
                          Text(
                            'VoidOS 13',
                            style: AppText.body(
                              size: 12,
                              weight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.45),
                              spacing: 3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _progress(bar),
                          const SizedBox(height: 18),
                          _status(p),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _wordmark() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'VANTA',
          style: AppText.body(
            size: 27,
            weight: FontWeight.w300,
            spacing: 9,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 11),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.28), width: 1),
          ),
          child: Text(
            'X1',
            style: AppText.body(
              size: 11,
              weight: FontWeight.w500,
              spacing: 1.5,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _status(double p) {
    final t = _seg(p, 0.14, 0.9);
    final i =
        (t * _steps.length).floor().clamp(0, _steps.length - 1);
    final label = t >= 1.0 ? 'Welcome' : _steps[i];
    // Re-key on the step so each line crossfades as it swaps.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Text(
        label,
        key: ValueKey(label),
        style: AppText.body(
          size: 11.5,
          weight: FontWeight.w400,
          color: Colors.white.withValues(alpha: 0.35),
          spacing: 0.4,
        ),
      ),
    );
  }

  Widget _progress(double t) {
    return Container(
      width: 154,
      height: 3,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: t.clamp(0.001, 1.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: const LinearGradient(
                colors: [_accentLight, _accent],
              ),
              boxShadow: [
                BoxShadow(
                  color: _accent.withValues(alpha: 0.55),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The "Vanta" mark: a void core orbited by a glowing comet arc that doubles
/// as the boot spinner.
class _VantaMark extends CustomPainter {
  final double spin;
  final double glow;
  _VantaMark({required this.spin, required this.glow});

  static const _accent = Color(0xFF2A8CFF);
  static const _accentLight = Color(0xFF7FD4FF);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Soft halo behind the mark.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _accent.withValues(alpha: 0.20 * glow),
            _accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    final ringR = r * 0.66;
    final ringRect = Rect.fromCircle(center: c, radius: ringR);

    // Faint base ring.
    canvas.drawCircle(
      c,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.10),
    );

    // Orbiting comet arc (transparent tail → bright head).
    const sweep = math.pi * 0.85;
    canvas.drawArc(
      ringRect,
      spin,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          transform: GradientRotation(spin),
          colors: [
            _accent.withValues(alpha: 0.0),
            _accent,
            _accentLight,
          ],
          stops: const [0.0, 0.25, sweep / (math.pi * 2)],
        ).createShader(ringRect),
    );

    // Void core with a soft inner gradient.
    final coreR = ringR * 0.62;
    canvas.drawCircle(
      c,
      coreR,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          colors: [Color(0xFF15161E), Color(0xFF050508)],
        ).createShader(Rect.fromCircle(center: c, radius: coreR)),
    );
    // Core rim light.
    canvas.drawCircle(
      c,
      coreR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.06),
    );
    // Subtle top-left specular on the core.
    final hi = c.translate(-coreR * 0.3, -coreR * 0.38);
    canvas.drawCircle(
      hi,
      coreR * 0.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: hi, radius: coreR * 0.5)),
    );
  }

  @override
  bool shouldRepaint(_VantaMark old) => old.spin != spin || old.glow != glow;
}
