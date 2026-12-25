import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart' show shortDate;
import '../../core/money/money.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/geo.dart';
import '../../engine/keepsakes.dart';
import '../../engine/ledger.dart';
import '../map/relief.dart';

/// The Monthly Movie as a pure function of time. The screen and the saved
/// video draw the same frames. The canvas is always 360 wide.
class Film {
  Film(this.m, this.l, this.geo) {
    _scenes = [
      (4.0, _opening),
      (6.0, _podium),
      if (m.days.length >= 7) (6.0, _calendar),
      if (m.hottest != null && geo != null) (5.5, _map),
      if (m.biggest != null) (4.5, _moment),
      (_rest, _ending),
    ];
    final used = _scenes.fold(0.0, (s, x) => s + x.$1);
    // Missing scenes leave more time for the others.
    _stretch = (length - _rest) / (used - _rest);
  }

  static const length = 30.0, width = 360.0;
  static const _rest = 4.0;

  final Movie m;
  final Ledger l;
  final GeoMap? geo;

  /// Shown as dots, for sharing.
  bool hidden = false;

  late final List<(double, void Function(Canvas, double h, double s, double all))> _scenes;
  late final double _stretch;

  int get count => _scenes.length;

  double _len(int i) => i == _scenes.length - 1 ? _rest : _scenes[i].$1 * _stretch;
  double startOf(int i) => [for (var k = 0; k < i; k++) _len(k)].fold(0.0, (a, b) => a + b);
  int sceneAt(double t) {
    for (var i = _scenes.length - 1; i > 0; i--) {
      if (t >= startOf(i) - 1e-6) return i;
    }
    return 0;
  }

  /// A moment when a scene has settled, for people who prefer no motion.
  double restOf(int i) => startOf(i) + _len(i) * .80;

  Set<(String, List<String>)> get cast => {
    ('chillu', const ['happy', 'idle']),
    for (final t in m.top) (t.category.creatureId, const ['happy', 'idle', 'eat']),
    if (l.category(m.biggest?.categoryId) case final c?) (c.creatureId, const ['poke', 'idle', 'eat']),
    ('coin', const ['loop']),
    ('cloud1', const ['loop']),
  };

  Future<void> prepare() => Future.wait([for (final (s, clips) in cast) AtlasStore.instance.warm(s, clips)]);

  void paint(Canvas canvas, Size size, double t) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final k = size.width / width, h = size.height / k;
    canvas.scale(k);
    final i = sceneAt(t), s = t - startOf(i), all = _len(i);
    _scenes[i].$2(canvas, h, s, all);
    // Scenes change under a gold coin that grows and opens.
    void wipe(double p) => canvas.drawCircle(Offset(width / 2, h / 2), p * math.sqrt(width * width + h * h) / 2 * 1.02, Paint()..color = Tint.gold);
    if (i < _scenes.length - 1 && all - s < .28) wipe(Curves.easeIn.transform(clamp01(1 - (all - s) / .28)));
    if (i > 0 && s < .28) {
      canvas.saveLayer(null, Paint());
      canvas.drawColor(Tint.gold, BlendMode.src);
      final p = Curves.easeOut.transform(clamp01(s / .28));
      canvas.drawCircle(Offset(width / 2, h / 2), p * math.sqrt(width * width + h * h) / 2 * 1.02, Paint()..blendMode = BlendMode.clear);
      canvas.restore();
    }
    canvas.restore();
  }

  // ------------------------------------------------------------------ tools

  String money(int paise) => hidden ? '₹•••' : Money.format(paise - paise % 100);

  static double _ease(double t, double from, double over, [Curve c = Curves.easeOutCubic]) => c.transform(clamp01((t - from) / over));
  static double _pop(double t, double from) => _ease(t, from, .5, Curves.easeOutBack);

  void _sky(Canvas c, double h, Color a, Color b) => c.drawRect(Rect.fromLTWH(0, 0, width, h), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(width * .4, h), [a, b]));

  void _text(Canvas c, String s, Offset at, TextStyle style, {double room = 320, double opacity = 1, double scale = 1}) {
    if (opacity <= 0 || scale <= 0) return;
    final p = TextPainter(text: TextSpan(text: s, style: style.copyWith(color: (style.color ?? Tint.ink).withValues(alpha: opacity))), textDirection: TextDirection.ltr, textAlign: TextAlign.center, maxLines: 2, ellipsis: '…')..layout(maxWidth: room);
    c
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(scale);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    p.dispose();
  }

  void _actor(Canvas c, Critter who, String clip, double s, Offset feet, double w, {bool loop = true, double lift = 0}) {
    final info = AtlasStore.instance.sprites[who.sprite];
    final k = info?.clips[clip] ?? info?.clips['eat'] ?? info?.clips['idle'];
    if (info == null || k == null) return;
    final f = math.max(0, s) * (clip == 'idle' ? 11 : 20), n = f.floor();
    final frame = loop ? n % k.count : math.min(n, k.count - 1);
    final up = frame < k.height.length ? k.height[frame] : 0.0;
    paintContact(c, feet + const Offset(0, -2), info.foot * w * (1 - up * .3), who.color, 1 - up * .7);
    c
      ..save()
      ..translate(feet.dx - w / 2, feet.dy - w * info.ground - lift);
    paintFrame(c, Size.square(w), k, frame, 1, tint: who.tint);
    c.restore();
  }

  // ----------------------------------------------------------------- scenes

  void _opening(Canvas c, double h, double s, double all) {
    _sky(c, h, const Color(0xFFCDE9FF), const Color(0xFFFFF1D9));
    for (final (x, y, w, v) in const [(.10, .13, 150.0, 9.0), (.62, .20, 110.0, 14.0), (.30, .84, 170.0, 7.0)]) {
      final cl = AtlasStore.instance.sprites['cloud1']!;
      c
        ..save()
        ..translate(x * width + s * v - 20, y * h);
      paintFrame(c, Size(w, w / cl.aspect), cl.clips['loop']!, 0, 1);
      c.restore();
    }
    final a = _ease(s, .1, .6);
    _actor(c, Critter.income, 'happy', s, Offset(width / 2, h * .64 + (1 - a) * 200), 250);
    _text(c, '${shortDate(m.cycle.start.date)} – ${shortDate(m.cycle.end.date)}', Offset(width / 2, h * .20), Type.body(17, color: Tint.inkSoft, weight: 700), opacity: _ease(s, .5, .4));
    _text(c, 'My month', Offset(width / 2, h * .27), Type.display(54), scale: _pop(s, .6));
    final n = _ease(s, 1.2, 1.4);
    // Whole rupees counting up to the exact database figure.
    _text(c, money((m.total * n).round()), Offset(width / 2, h * .74), Type.display(48), opacity: _ease(s, 1.1, .3), room: 330);
    _text(c, m.free == 0 ? '${m.days.length} days' : '${m.days.length} days, ${m.free} without spending', Offset(width / 2, h * .81), Type.body(17, color: Tint.inkSoft, weight: 700), opacity: _ease(s, 2.3, .4));
  }

  void _podium(Canvas c, double h, double s, double all) {
    _sky(c, h, const Color(0xFFFFF0CF), const Color(0xFFFFD9A8));
    _text(c, 'Hungriest', Offset(width / 2, h * .13), Type.display(44), scale: _pop(s, .25));
    final floor = h * .82, most = m.top.first.paise;
    // Third, second, then the winner.
    final spots = [(1, .5), (0, .2), (2, .82)];
    for (var k = m.top.length - 1; k >= 0; k--) {
      final t = m.top[k], who = Critter.of(t.category);
      final from = .7 + (m.top.length - 1 - k) * 1.0;
      final x = width * spots.firstWhere((p) => p.$1 == (k == 0 ? 1 : (k == 1 ? 0 : 2))).$2;
      final tall = h * .30 * math.max(.26, t.paise / most) * _ease(s, from, .8);
      if (s < from) continue;
      final r = RRect.fromRectAndCorners(Rect.fromLTRB(x - 52, floor - tall, x + 52, floor), topLeft: const Radius.circular(16), topRight: const Radius.circular(16));
      c
        ..drawRRect(r.shift(const Offset(7, 8)), Paint()..color = const Color(0x33805020)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9))
        ..drawRRect(r, Paint()..shader = ui.Gradient.linear(r.outerRect.topLeft, r.outerRect.bottomRight, [Color.lerp(who.color, Colors.white, .45)!, who.color]));
      _actor(c, who, k == 0 && s > from + .9 ? 'happy' : 'idle', s - from, Offset(x, floor - tall + 5), k == 0 ? 168 : 132);
      _text(c, money(t.paise), Offset(x, floor + 24), Type.display(k == 0 ? 23 : 19), room: 112, opacity: _ease(s, from + .6, .3));
      _text(c, who.name, Offset(x, floor + 48), Type.body(14.5, weight: 700), room: 112, opacity: _ease(s, from + .6, .3));
    }
  }

  void _calendar(Canvas c, double h, double s, double all) {
    _sky(c, h, const Color(0xFFDDF6EE), const Color(0xFFBFE8E2));
    _text(c, 'Day by day', Offset(width / 2, h * .13), Type.display(44), scale: _pop(s, .2));
    final most = m.days.fold(1, math.max), first = m.cycle.start.weekday - 1;
    const cell = 46.0;
    final left = (width - cell * 7) / 2, rows = ((first + m.days.length) / 7).ceil();
    final top = h * .50 - rows * cell / 2;
    for (var i = 0; i < 7; i++) {
      _text(c, 'MTWTFSS'[i], Offset(left + cell * (i + .5), top - 14), Type.body(14, color: Tint.inkSoft, weight: 700), opacity: _ease(s, .3, .3));
    }
    for (final (i, v) in m.days.indexed) {
      final at = first + i, p = _pop(s, .5 + i * .085);
      if (p <= 0) continue;
      final o = Offset(left + cell * (at % 7 + .5), top + cell * (at ~/ 7 + .5));
      if (v <= 0) {
        // A free day is a small gold star of its own.
        c.drawCircle(o, 6.5 * p, Paint()..color = Tint.gold);
        continue;
      }
      final r = (7 + 14 * math.sqrt(v / most)) * p, col = heat(v / most);
      c
        ..drawCircle(o + const Offset(2.5, 4), r, Paint()..color = const Color(0x2E205048)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3))
        ..drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o - Offset(r * .35, r * .4), r * 1.5, [Color.lerp(col, Colors.white, .55)!, col]));
    }
    final end = .5 + m.days.length * .085 + .4;
    _text(c, m.free == 0 ? 'Busy every day' : (m.free == 1 ? '1 golden day off' : '${m.free} golden days off'), Offset(width / 2, h * .85), Type.display(27), opacity: _ease(s, end, .4));
  }

  void _map(Canvas c, double h, double s, double all) {
    _sky(c, h, const Color(0xFFE6F7FB), const Color(0xFF9FDBDD));
    final g = geo!, k = g.kerala, best = m.hottest!, size = Size(width, h);
    final spot = g.districts.firstWhere((d) => d.name == best.name);
    final z = _ease(s, .8, 2.2, Curves.easeInOutCubic);
    final far = math.log(h * .62 / ((k.bottom - k.top) * Eye.tilt));
    final eye = Eye(0, 0, far + z * .75);
    eye
      ..x = lerp(k.cx, spot.cx, z)
      ..y = lerp(k.cy, spot.cy, z) - h * .02 / eye.scale / Eye.tilt;
    Slab slab(Region r, double tall, Color color) {
      final rings = ringsOf(r, eye, size);
      return Slab(r.name, rings, path: pathOf(rings), height: tall, color: color);
    }

    final up = _ease(s, .6, 1.6, Curves.easeOutBack);
    paintSlabs(c, [for (final r in g.states) if (r != k) slab(r, 3, const Color(0xFFDDEBDD))]);
    paintSlabs(c, [
      for (final r in g.districts)
        () {
          final v = clamp01((m.districts[r.name] ?? 0) / best.paise);
          return slab(r, 4 + 58 * math.sqrt(v) * up, v > 0 ? Color.lerp(const Color(0xFFD3EBCB), heat(v), clamp01(up))! : const Color(0xFFD3EBCB));
        }(),
    ]);
    c.drawRect(Rect.fromLTWH(0, 0, width, h * .30), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h * .30), const [Color(0xE6EEFAFC), Color(0x00EEFAFC)]));
    _text(c, 'Hottest place', Offset(width / 2, h * .11), Type.body(18, color: Tint.inkSoft, weight: 700), opacity: _ease(s, .3, .4));
    _text(c, best.name, Offset(width / 2, h * .17), Type.display(42), scale: _pop(s, 2.4));
    _badge(c, money(best.paise), Offset(width / 2, h * .86), _pop(s, 2.8));
  }

  void _badge(Canvas c, String s, Offset at, double scale) {
    if (scale <= 0) return;
    final p = TextPainter(text: TextSpan(text: s, style: Type.display(32)), textDirection: TextDirection.ltr)..layout();
    c
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(scale);
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.width + 44, height: 58), const Radius.circular(29));
    c
      ..drawRRect(r.shift(const Offset(4, 8)), Paint()..color = const Color(0x33304050)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9))
      ..drawRRect(r, Paint()..color = Tint.paper);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    p.dispose();
  }

  void _moment(Canvas c, double h, double s, double all) {
    _sky(c, h, const Color(0xFFFFE6DF), const Color(0xFFFFBFAE));
    final t = m.biggest!, cat = l.category(t.categoryId), who = cat == null ? Critter.egg : Critter.of(cat);
    _text(c, 'Biggest bite', Offset(width / 2, h * .14), Type.display(44), scale: _pop(s, .2));
    final feet = Offset(width / 2, h * .66);
    _actor(c, who, s > .9 && s < 2.0 ? 'eat' : 'idle', s > .9 && s < 2.0 ? s - .9 : s, feet, 270);
    // The coins really fly into the mouth.
    final info = AtlasStore.instance.sprites[who.sprite]!, coin = AtlasStore.instance.sprites['coin']!.clips['loop']!;
    final mouth = Offset(feet.dx - 135 + info.mouth.dx * 270, feet.dy - 270 * info.ground + info.mouth.dy * 270);
    for (var i = 0; i < 6; i++) {
      final p = clamp01((s - .9 - i * .09) / .45);
      if (p <= 0 || p >= 1) continue;
      final from = Offset(-20, h * .46), at = Offset.lerp(from, mouth, p)! - Offset(0, math.sin(p * math.pi) * 90);
      final w = lerp(46, 22, p);
      c
        ..save()
        ..translate(at.dx - w / 2, at.dy - w / 2);
      paintFrame(c, Size.square(w), coin, (s * 20 + i * 3).floor() % coin.count, 1);
      c.restore();
    }
    _text(c, money(t.amountPaise), Offset(width / 2, h * .76), Type.display(52), scale: _pop(s, 1.6));
    final shop = l.merchantName(t);
    _text(c, [if (shop.isNotEmpty) shop, shortDate(t.day.date)].join(', '), Offset(width / 2, h * .84), Type.body(18, weight: 700), opacity: _ease(s, 2.0, .4));
  }

  void _ending(Canvas c, double h, double s, double all) {
    _sky(c, h, const Color(0xFFFFF6D8), const Color(0xFFFFDF94));
    _text(c, 'My month', Offset(width / 2, h * .165), Type.display(40), opacity: _ease(s, .1, .3));
    _text(c, '${shortDate(m.cycle.start.date)} – ${shortDate(m.cycle.end.date)}', Offset(width / 2, h * .215), Type.body(16, color: Tint.inkSoft, weight: 700), opacity: _ease(s, .2, .3));
    final lines = [
      ('Spent', money(m.total)),
      if (m.saved > 0) ('Saved', money(m.saved)),
      ('Hungriest', m.top.first.category.creatureName),
      if (m.hottest case final x?) ('Hottest place', x.name),
      if (m.nights > 0) ('Nights tucked in', '${m.nights}'),
    ];
    final top = h * .25;
    final card = RRect.fromRectAndRadius(Rect.fromLTWH(28, top, width - 56, lines.length * 42 + 22), const Radius.circular(28));
    final a = _ease(s, .3, .5);
    c
      ..save()
      ..translate(0, (1 - a) * 40);
    c
      ..drawRRect(card.shift(const Offset(5, 10)), Paint()..color = const Color(0x33805A20)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12))
      ..drawRRect(card, Paint()..color = Tint.paper);
    for (final (i, (name, value)) in lines.indexed) {
      final y = top + 32 + i * 42.0, o = _ease(s, .5 + i * .18, .3);
      _line(c, name, 48, y, Type.body(16, color: Tint.inkSoft, weight: 700), o, 130, right: false);
      _line(c, value, width - 48, y, Type.display(22), o, 140, right: true);
    }
    c.restore();
    _actor(c, Critter.income, 'happy', s, Offset(width / 2, h * .85), math.min(200, h * .26));
  }

  void _line(Canvas c, String s, double x, double y, TextStyle style, double opacity, double room, {required bool right}) {
    final p = TextPainter(text: TextSpan(text: s, style: style.copyWith(color: style.color!.withValues(alpha: opacity))), textDirection: TextDirection.ltr, maxLines: 1, ellipsis: '…')..layout(maxWidth: room);
    p.paint(c, Offset(right ? x - p.width : x, y - p.height / 2));
    p.dispose();
  }
}

class FilmPainter extends CustomPainter {
  FilmPainter(this.film, this.time, this.hidden) : super(repaint: Listenable.merge([time, AtlasStore.instance]));
  final Film film;
  final ValueNotifier<double> time;
  final bool hidden;

  @override
  void paint(Canvas canvas, Size size) => film.paint(canvas, size, time.value);

  @override
  bool shouldRepaint(FilmPainter old) => old.film != film || old.hidden != hidden;
}

/// A clapper board for the door to the movie.
class ReelIcon extends CustomPainter {
  const ReelIcon();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas
      ..translate(w * .10, h * .20)
      ..scale(.80);
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(0, h * .34, w, h * .66), Radius.circular(w * .10));
    canvas
      ..drawRRect(body.shift(const Offset(2, 4)), Paint()..color = const Color(0x33203040)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4))
      ..drawRRect(body, Paint()..shader = ui.Gradient.linear(Offset(0, h * .34), Offset(w, h), const [Color(0xFF4A5B72), Tint.ink]));
    void bar(double y, double angle) {
      canvas
        ..save()
        ..translate(0, y)
        ..rotate(angle);
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(0, -h * .17, w, h * .17), Radius.circular(w * .05));
      canvas
        ..clipRRect(r)
        ..drawRect(r.outerRect, Paint()..color = const Color(0xFFFFFFFF));
      for (var i = 0; i < 4; i++) {
        final x = w * (.02 + i * .27);
        canvas.drawPath(Path()..addPolygon([Offset(x + w * .06, -h * .17), Offset(x + w * .19, -h * .17), Offset(x + w * .13, 0), Offset(x, 0)], true), Paint()..color = Tint.laterite);
      }
      canvas.restore();
    }

    bar(h * .42, 0);
    bar(h * .26, -.20);
    canvas.drawPath(
      Path()
        ..moveTo(w * .41, h * .55)
        ..lineTo(w * .64, h * .70)
        ..lineTo(w * .41, h * .85)
        ..close(),
      Paint()..color = Tint.gold,
    );
  }

  @override
  bool shouldRepaint(ReelIcon old) => false;
}
