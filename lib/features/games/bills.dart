import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// A curled paper bill, drawn around the middle. It carries no number.
void paintBill(Canvas canvas, Size size, {Color head = Tint.gold}) {
  final w = size.width, h = size.height, u = w / 60;
  canvas
    ..save()
    ..translate(-w / 2, -h / 2);
  final p = Path()
    ..moveTo(0, 6 * u)
    ..quadraticBezierTo(0, 0, 6 * u, 0)
    ..lineTo(w - 6 * u, 0)
    ..quadraticBezierTo(w, 0, w, 6 * u)
    ..lineTo(w, h - 5 * u);
  for (var i = 0; i < 6; i++) {
    p.lineTo(w - w * (i + .5) / 6, h - (i.isEven ? 0 : 5 * u));
  }
  p
    ..lineTo(0, h - 5 * u)
    ..close();
  canvas
    ..drawPath(p.shift(Offset(3 * u, 5 * u)), Paint()..color = const Color(0x2E805A20)..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * u))
    ..drawPath(p, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFFFFF), Color(0xFFFFF3DC), Color(0xFFEFD9B0)]).createShader(Offset.zero & size));
  void bar(double x, double y, double len, Color c, double thick) => canvas.drawLine(
    Offset(x * u, y * u),
    Offset((x + len) * u, y * u),
    Paint()
      ..color = c
      ..strokeWidth = thick * u
      ..strokeCap = StrokeCap.round,
  );
  bar(15, 11, 30, head, 6);
  for (var i = 0; i < 3; i++) {
    bar(9, 24 + i * 9, const [20.0, 15.0, 23.0][i], const Color(0xFFD9CDB6), 3.6);
    bar(43, 24 + i * 9, 8, const Color(0xFFD9CDB6), 3.6);
  }
  bar(9, 54, 13, Tint.ink, 4.6);
  bar(37, 54, 14, Tint.backwater, 6);
  canvas.restore();
}

class BillIcon extends CustomPainter {
  const BillIcon();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..rotate(-.16);
    paintBill(canvas, Size(size.width * .82, size.height * .92));
    canvas.drawLine(
      Offset(-size.width * .5, size.height * .24),
      Offset(size.width * .5, -size.height * .20),
      Paint()
        ..color = Tint.laterite
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(BillIcon old) => false;
}

/// A glassy ball that holds a creature.
void paintBall(Canvas canvas, double r, Color c, {bool back = true}) {
  if (back) {
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()..shader = RadialGradient(center: const Alignment(-.35, -.45), radius: 1.1, colors: [Color.lerp(c, Colors.white, .82)!, Color.lerp(c, Colors.white, .52)!, Color.lerp(c, Colors.white, .12)!], stops: const [0, .55, 1]).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    return;
  }
  canvas
    ..drawCircle(
      Offset.zero,
      r - r * .03,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .06
        ..color = Color.lerp(c, const Color(0xFF3A2418), .18)!.withValues(alpha: .55),
    )
    ..drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * .80),
      math.pi * 1.08,
      math.pi * .34,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .11
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xB3FFFFFF),
    );
}

class JarIcon extends CustomPainter {
  const JarIcon();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    for (final (x, y, r, c) in [(.32, .76, .19, const Color(0xFFFF8A3C)), (.68, .74, .22, const Color(0xFF6CC04A)), (.48, .46, .16, const Color(0xFF7C5CE0))]) {
      canvas
        ..save()
        ..translate(w * x, h * y);
      paintBall(canvas, w * r, c);
      paintBall(canvas, w * r, c, back: false);
      canvas.restore();
    }
    final jar = RRect.fromRectAndCorners(Rect.fromLTRB(w * .06, h * .16, w * .94, h * .97), topLeft: Radius.circular(w * .10), topRight: Radius.circular(w * .10), bottomLeft: Radius.circular(w * .24), bottomRight: Radius.circular(w * .24));
    canvas
      ..drawRRect(jar, Paint()..color = const Color(0x338FC7DE))
      ..drawRRect(jar, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.4..color = const Color(0xFF7DB4CB))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(0, h * .06, w, h * .19), const Radius.circular(6)), Paint()..color = const Color(0xFFE0AC6C));
  }

  @override
  bool shouldRepaint(JarIcon old) => false;
}
