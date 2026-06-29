import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A single iMessage-style bubble. Sent bubbles use the blue gradient;
/// received bubbles use the dark grey fill. [tail] draws the little curl at
/// the bottom corner — only the last bubble in a sender-group shows it.
class ChatBubble extends StatelessWidget {
  final String text;
  final bool isMe;
  final bool tail;

  const ChatBubble({
    super.key,
    required this.text,
    required this.isMe,
    this.tail = true,
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.74;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: CustomPaint(
          painter: _BubblePainter(isMe: isMe, tail: tail),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            child: Text(
              text,
              style: AppText.body(
                size: 16,
                height: 1.32,
                color: isMe ? Colors.white : const Color(0xFFEAEAEB),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  final bool isMe;
  final bool tail;
  const _BubblePainter({required this.isMe, required this.tail});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint();
    if (isMe) {
      paint.shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: AppColors.sentGradient,
      ).createShader(rect);
    } else {
      paint.color = AppColors.received;
    }

    const r = Radius.circular(18);
    final tailCorner = const Radius.circular(6);
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: r,
      topRight: r,
      bottomLeft: (!isMe && tail) ? tailCorner : r,
      bottomRight: (isMe && tail) ? tailCorner : r,
    );
    canvas.drawRRect(rrect, paint);

    if (tail) {
      final path = Path();
      final h = size.height;
      if (isMe) {
        final w = size.width;
        path.moveTo(w - 6, h - 16);
        path.quadraticBezierTo(w - 2, h - 1, w + 7, h - 1);
        path.quadraticBezierTo(w + 1, h - 3, w - 1, h - 9);
        path.close();
      } else {
        path.moveTo(6, h - 16);
        path.quadraticBezierTo(2, h - 1, -7, h - 1);
        path.quadraticBezierTo(1, h - 3, 1, h - 9);
        path.close();
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.isMe != isMe || old.tail != tail;
}
