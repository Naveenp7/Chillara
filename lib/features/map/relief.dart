import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../engine/geo.dart';

/// Camera over the flat map, tilted towards the reader.
class Eye {
  Eye(this.x, this.y, this.zoom);

  /// Centre in Mercator radians and the logarithm of pixels per radian.
  double x, y, zoom;
  static const tilt = .80;
  double get scale => math.exp(zoom);

  Offset to(double px, double py, Size s) => Offset((px - x) * scale + s.width / 2, (py - y) * scale * tilt + s.height / 2);
  (double, double) from(Offset p, Size s) => ((p.dx - s.width / 2) / scale + x, (p.dy - s.height / 2) / scale / tilt + y);
}

/// One raised piece of land, ready to draw.
class Slab {
  Slab(this.name, this.rings, {required this.height, required this.color, this.fog = 0, this.path, this.rim = true});

  final String name;

  /// Screen corners on the ground.
  final List<Float64List> rings;

  /// The same outline, drawn once per level.
  final Path? path;
  final double height;
  final Color color;

  /// 0 clear, 1 covered.
  final double fog;
  final bool rim;

  Path get outline => path ?? (Path()..addPolygon([for (var i = 0; i < rings.first.length; i += 2) Offset(rings.first[i], rings.first[i + 1])], true));
}

/// Draws blocks of different heights in the right order: from low to high,
/// first the walls of one storey, then the roofs that end there. A taller block
/// in front hides what is behind it, and a lower one in front never does.
void paintSlabs(Canvas canvas, List<Slab> slabs, {ui.FragmentShader? mist, Size size = Size.zero, double time = 0}) {
  final by = slabs.where((s) => s.height >= 0).toList()..sort((a, b) => a.height.compareTo(b.height));
  // Shadow on the water, away from the light.
  final shade = Paint()
    ..color = const Color(0x24304A5A)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
  // Flat land shares one shadow, so it is blurred once and not per piece.
  final flat = Path();
  var any = false;
  for (final s in by) {
    final o = Offset(3, 7 + s.height * .12);
    if (s.height > 12) {
      canvas.drawPath(s.outline.shift(o), shade);
    } else {
      any = true;
      flat.addPath(s.outline, o);
    }
  }
  if (any) canvas.drawPath(flat, shade);
  var from = 0.0, i = 0;
  while (i < by.length) {
    final to = by[i].height;
    if (to > from) _walls(canvas, by, i, from, to);
    while (i < by.length && by[i].height <= to + .4) {
      final s = by[i];
      final roof = s.outline.shift(Offset(0, -s.height));
      final b = roof.getBounds();
      canvas.drawPath(
        roof,
        Paint()
          ..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, [Color.lerp(s.color, Tint.paper, .30)!, s.color]),
      );
      if (s.fog > 0 && mist != null) {
        mist
          ..setFloat(0, size.width)
          ..setFloat(1, size.height)
          ..setFloat(2, time)
          ..setFloat(3, .90)
          ..setFloat(4, .95)
          ..setFloat(5, .98)
          ..setFloat(6, .55 * s.fog);
        canvas.drawPath(roof, Paint()..shader = mist);
      }
      if (s.rim) {
        canvas.drawPath(
          roof,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 1.2
            ..color = Tint.paper.withValues(alpha: .8),
        );
      }
      i++;
    }
    from = to;
  }
}

void _walls(Canvas canvas, List<Slab> by, int first, double low, double high) {
  final edges = <(double, double, double, double, double, Color)>[];
  for (var k = first; k < by.length; k++) {
    final s = by[k];
    for (final r in s.rings) {
      for (var i = 0; i < r.length; i += 2) {
        final j = i + 2 == r.length ? 0 : i + 2;
        final x0 = r[i], y0 = r[i + 1], x1 = r[j], y1 = r[j + 1];
        // Only walls that face the reader.
        if (x1 >= x0) continue;
        final len = math.sqrt((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0));
        // Light from the left; walls turned right are darker.
        final side = (y0 - y1) / len;
        edges.add((math.max(y0, y1), x0, y0, x1, y1, Color.lerp(s.color, const Color(0xFF3A2A40), (.25 + .10 * -side).clamp(.08, .5))!));
      }
    }
  }
  if (edges.isEmpty) return;
  edges.sort((a, b) => a.$1.compareTo(b.$1));
  final xy = Float32List(edges.length * 12), colors = Int32List(edges.length * 6);
  for (final (n, e) in edges.indexed) {
    final (_, x0, y0, x1, y1, c) = e;
    final o = n * 12;
    // A hair of overlap closes the seams between storeys.
    final a0 = y0 - low + .4, a1 = y1 - low + .4, b0 = y0 - high, b1 = y1 - high;
    xy.setAll(o, [x0, a0, x1, a1, x1, b1, x0, a0, x1, b1, x0, b0]);
    colors.fillRange(n * 6, n * 6 + 6, c.toARGB32());
  }
  final v = ui.Vertices.raw(VertexMode.triangles, xy, colors: colors);
  canvas.drawVertices(v, BlendMode.dst, Paint());
  v.dispose();
}

/// Little to much: green land warms up to orange.
Color heat(double t) {
  const steps = [Color(0xFFBFE6B4), Color(0xFFF6DD7C), Color(0xFFFFB45C), Color(0xFFF07F58)];
  final v = clamp01(t) * (steps.length - 1), i = math.min(v.floor(), steps.length - 2);
  return Color.lerp(steps[i], steps[i + 1], v - i)!;
}

const fogLand = Color(0xFFBCD2D8);

/// Screen rings of a region.
List<Float64List> ringsOf(Region r, Eye e, Size s) => [
  for (final ring in r.rings)
    () {
      final out = Float64List(ring.length);
      final k = e.scale, kt = k * Eye.tilt, dx = s.width / 2 - e.x * k, dy = s.height / 2 - e.y * kt;
      for (var i = 0; i < ring.length; i += 2) {
        out[i] = ring[i] * k + dx;
        out[i + 1] = ring[i + 1] * kt + dy;
      }
      return out;
    }(),
];

Path pathOf(List<Float64List> rings) {
  final p = Path()..fillType = PathFillType.evenOdd;
  for (final r in rings) {
    p.moveTo(r[0], r[1]);
    for (var i = 2; i < r.length; i += 2) {
      p.lineTo(r[i], r[i + 1]);
    }
    p.close();
  }
  return p;
}

/// Six corners, turned so the walls face outwards like the regions.
Float64List hexRing(Offset c, double r) {
  final out = Float64List(12);
  for (var i = 0; i < 6; i++) {
    final a = math.pi / 3 * i + math.pi / 6;
    out[i * 2] = c.dx + r * math.cos(a);
    out[i * 2 + 1] = c.dy + r * math.sin(a) * Eye.tilt;
  }
  return out;
}
