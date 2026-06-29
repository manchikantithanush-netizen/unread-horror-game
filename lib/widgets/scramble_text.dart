import 'dart:math';
import 'package:flutter/material.dart';

/// "Decoding" text effect — characters flicker through random glyphs and lock
/// into the real string left-to-right. Replays whenever [text] changes.
class ScrambleText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Duration duration;

  const ScrambleText({
    super.key,
    required this.text,
    required this.style,
    this.duration = const Duration(milliseconds: 850),
  });

  @override
  State<ScrambleText> createState() => _ScrambleTextState();
}

class _ScrambleTextState extends State<ScrambleText>
    with SingleTickerProviderStateMixin {
  static const _glyphs = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789#%&@/\\*';
  final _rand = Random();
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration)
      ..forward();
  }

  @override
  void didUpdateWidget(ScrambleText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      _c
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String _render(double p) {
    final src = widget.text;
    final locked = (src.length * p).floor();
    final buf = StringBuffer();
    for (var i = 0; i < src.length; i++) {
      final ch = src[i];
      if (i < locked || ch == ' ') {
        buf.write(ch);
      } else {
        buf.write(_glyphs[_rand.nextInt(_glyphs.length)]);
      }
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Text(
        _render(_c.value),
        style: widget.style,
      ),
    );
  }
}
