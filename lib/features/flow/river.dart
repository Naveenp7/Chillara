import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/bake.dart';
import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../engine/flow.dart';

/// Where every stream runs. One scale for all, so widths can be compared.
class RiverPlan {
  RiverPlan(Size size, Stream from) : height = size.height {
    final kids = from.kids;
    total = kids.fold(0, (a, k) => a + math.max(0, k.paise));
    final room = size.width - 12, least = math.min(64.0, room / math.max(1, kids.length) - 6);
    double need(double k) => kids.fold(-6.0, (a, s) => a + math.max(least, width(s, k)) + 6);
    // The widest scale at which streams and their labels fit side by side.
    var lo = 0.0, hi = total == 0 ? 0.0 : size.width * .62 / total;
    if (need(hi) > room) {
      for (var i = 0; i < 40; i++) {
        final mid = (lo + hi) / 2;
        need(mid) > room ? hi = mid : lo = mid;
      }
      scale = lo;
    } else {
      scale = hi;
    }
    source = total * scale;
    left = (size.width - source) / 2;
    var x = left, at = (size.width - need(scale)) / 2;
    for (final k in kids) {
      final w = width(k, scale), slot = math.max(least, w);
      streams.add((stream: k, top: x + w / 2, bottom: at + slot / 2, width: w, slot: slot));
      x += w;
      at += slot + 6;
    }
  }

  static double width(Stream s, double k) => math.max(0, s.paise) * k;

  final double height;
  late final int total;
  late final double scale, source, left;
  final streams = <({Stream stream, double top, double bottom, double width, double slot})>[];
  double get lip => height * .22;

  /// Centre line of a stream, t from the lip to its pool.
  Offset along(double top, double bottom, double t) {
    final u = 1 - t, y0 = lip, y3 = height - 12, m = (y0 + y3) / 2;
    return Offset(
      (u * u * u + 3 * u * u * t) * top + (3 * u * t * t + t * t * t) * bottom,
      u * u * u * y0 + 3 * u * u * t * m + 3 * u * t * t * m + t * t * t * y3,
    );
  }

  Path ribbon(double top, double bottom, double w) {
    final y0 = lip, y3 = height - 12, m = (y0 + y3) / 2, h = math.max(1.5, w / 2);
    return Path()
      ..moveTo(top - h, y0)
      ..cubicTo(top - h, m, bottom - h, m, bottom - h, y3)
      ..lineTo(bottom + h, y3)
      ..cubicTo(bottom + h, m, top + h, m, top + h, y0)
      ..close();
  }

  int? hit(Offset p) {
    for (final (i, s) in streams.indexed) {
      if (p.dy > lip && ribbon(s.top, s.bottom, math.max(30, s.width)).contains(p)) return i;
    }
    return null;
  }
}

class RiverPainter extends CustomPainter {
  RiverPainter({required this.bake, required this.dpr, required this.plan, required this.colour, required this.untracked, required this.time, required this.grow, required Listenable repaint}) : super(repaint: repaint);

  /// Holds the still water between frames.
  final Bake bake;
  final double dpr;
  final RiverPlan plan;
  final Color colour;

  /// Share of the source with no known income, drawn grey.
  final double untracked;
  final double Function() time;
  final double Function() grow;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time(), g = grow();
    if (plan.total == 0) return;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(-20, 0, size.width + 40, size.height * g + 12));

    for (final (i, s) in plan.streams.indexed) {
      if (s.stream.paise <= 0) continue;
      final c = Color(s.stream.colour);
      // Pool with slow rings.
      final pool = Offset(s.bottom, size.height - 12);
      for (var k = 0; k < 2; k++) {
        final q = (t * .35 + k * .5 + i * .21) % 1;
        canvas.drawOval(
          Rect.fromCenter(center: pool, width: s.width + 14 + 26 * q, height: 11 + 9 * q),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = c.withValues(alpha: .4 * (1 - q)),
        );
      }
    }
    bake.paint(canvas, size, dpr, plan, _still, spill: 24);
    for (final s in plan.streams) {
      if (s.width < 5 || s.stream.paise <= 0) continue;
      final h = s.width / 2;
      final streak = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.min(3, 1 + h * .05)
        ..color = const Color(0x80FFFFFF);
      for (var k = 0; k < 3 + s.width ~/ 14; k++) {
        final q = (t * (.16 + .05 * (k % 3)) + k * .618) % 1, dx = h * (((k * .377) % 1) * 1.5 - .75);
        final a = plan.along(s.top, s.bottom, q), b = plan.along(s.top, s.bottom, math.min(1, q + .045));
        canvas.drawLine(a + Offset(dx, 0), b + Offset(dx, 0), streak);
      }
    }

    // The waterfall.
    final fall = Rect.fromLTWH(plan.left, 0, plan.source, plan.lip + 2);
    void drop(Rect r, Color c) {
      canvas
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.topRight, [Color.lerp(c, Tint.paper, .18)!, Color.lerp(c, Tint.paper, .42)!, c, Color.lerp(c, Tint.ink, .22)!], const [0, .22, .7, 1]))
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, const [Color(0x99FFFFFF), Color(0x00FFFFFF)]));
      canvas
        ..save()
        ..clipRect(r);
      final p = Paint()
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x8CFFFFFF);
      for (var k = 0; k < 4 + r.width ~/ 12; k++) {
        final x = r.left + r.width * ((k * .618 + .1) % 1), len = 16.0 + (k * 29 % 26);
        final y = ((t * (1.1 + (k % 3) * .25) + k * .37) % 1) * (r.height + len) - len;
        canvas.drawLine(Offset(x, y), Offset(x, y + len), p..strokeWidth = 1.5 + k % 3);
      }
      canvas.restore();
    }

    final grey = fall.width * untracked;
    drop(Rect.fromLTRB(fall.left, 0, fall.right - grey, fall.bottom), colour);
    if (grey > 0) drop(Rect.fromLTRB(fall.right - grey, 0, fall.right, fall.bottom), const Color(riverColoursUntracked));
    // Foam where it lands.
    for (var k = 0; k < 4 + fall.width ~/ 16; k++) {
      final x = fall.left + fall.width * ((k + .5) / (4 + fall.width ~/ 16));
      canvas.drawCircle(Offset(x, plan.lip + 2 * math.sin(t * 3 + k * 1.7)), 6 + 2 * math.sin(t * 2.3 + k), Paint()..color = const Color(0xB3FFFFFF));
    }
    canvas.restore();
  }

  /// Everything about the streams that never moves.
  void _still(Canvas canvas) {
    final size = Size(0, plan.height);
    for (final s in plan.streams) {
      if (s.stream.paise <= 0) continue;
      final c = Color(s.stream.colour), path = plan.ribbon(s.top, s.bottom, s.width), h = math.max(1.5, s.width / 2);
      final pool = Offset(s.bottom, size.height - 12);
      canvas
        ..drawPath(path.shift(const Offset(3, 5)), Paint()..color = const Color(0x1F2A3A4A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
        ..drawPath(
          path,
          Paint()..shader = ui.Gradient.linear(Offset(0, plan.lip), Offset(0, size.height), [Color.lerp(c, Tint.paper, .55)!, c, Color.lerp(c, Tint.paper, .16)!], const [0, .22, 1]),
        );
      canvas.drawOval(Rect.fromCenter(center: pool, width: s.width + 12, height: 12), Paint()..color = c);
      if (s.width < 5) continue;
      // Round banks: dark on the right, light on the left, then streaks.
      final shade = Path();
      for (var k = 0; k <= 24; k++) {
        final p = plan.along(s.top, s.bottom, k / 24) + Offset(h * .82, 0);
        k == 0 ? shade.moveTo(p.dx, p.dy) : shade.lineTo(p.dx, p.dy);
      }
      canvas
        ..save()
        ..clipPath(path)
        ..drawPath(
          shade,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = h * .7
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * .16)
            ..color = Color.lerp(c, Tint.ink, .5)!.withValues(alpha: .34),
        )
        ..restore();
      final shine = Path();
      for (var k = 0; k <= 24; k++) {
        final p = plan.along(s.top, s.bottom, k / 24) - Offset(h * .66, 0);
        k == 0 ? shine.moveTo(p.dx, p.dy) : shine.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        shine,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.min(16, h * .36)
          ..strokeCap = StrokeCap.round
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * .10)
          ..color = const Color(0x66FFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(RiverPainter old) => old.plan != plan || old.colour != colour || old.untracked != untracked;
}

const riverColoursUntracked = 0xFF8B97A6;

/// Eases the fall of new water; done when it reaches 1.
double growth(double v) => Curves.easeInOutCubic.transform(clamp01(v));
