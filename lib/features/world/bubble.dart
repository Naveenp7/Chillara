import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// A soap-soft pill in a creature's colour.
class BubblePainter extends CustomPainter {
  BubblePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(math.min(24, size.height / 2)));
    canvas
      ..drawRRect(
        r.shift(const Offset(3, 6)),
        Paint()
          ..color = color.withValues(alpha: .28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..drawRRect(
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.4, -.8),
            radius: 1.6,
            colors: [Tint.paper, Color.lerp(color, Tint.paper, .62)!],
          ).createShader(Offset.zero & size),
      )
      ..drawOval(Rect.fromLTWH(16, 5, 18, 6), Paint()..color = const Color(0xE6FFFFFF));
  }

  @override
  bool shouldRepaint(BubblePainter old) => old.color != color;
}
