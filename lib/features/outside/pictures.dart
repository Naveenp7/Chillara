import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../creatures/atlas.dart';
import '../../creatures/critter.dart';
import '../../engine/geo.dart';
import '../../engine/insights.dart';
import '../../engine/ledger.dart';
import '../../engine/day.dart';
import '../map/relief.dart';

/// Widgets cannot animate, so they show pictures painted here with the same
/// art as the app. Words are added by Android, so amounts can be hidden.
Future<Uint8List> _shoot(Size size, void Function(Canvas) paint) async {
  final rec = ui.PictureRecorder();
  paint(Canvas(rec));
  final picture = rec.endRecording();
  final image = await picture.toImage(size.width.round(), size.height.round());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return bytes!.buffer.asUint8List();
}

void _sprite(Canvas canvas, String sprite, String clip, int frame, Offset ground, double w, {double opacity = 1, Color? tint}) {
  final info = AtlasStore.instance.sprites[sprite], c = info?.clips[clip];
  final img = c == null ? null : AtlasStore.instance.image(c);
  if (img == null) return;
  final full = Size(w, w / info!.aspect), at = Offset(ground.dx - w / 2, ground.dy - full.height * info.ground);
  canvas.drawImageRect(
    img,
    c!.source(frame),
    Rect.fromLTWH(at.dx + c.rect.left * full.width, at.dy + c.rect.top * full.height, c.rect.width * full.width, c.rect.height * full.height),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, opacity)
      ..colorFilter = tint == null ? null : ColorFilter.mode(tint, BlendMode.modulate),
  );
}

/// This month's busiest Kerala district, seen from a little closer. Null when
/// nothing has a place yet.
Future<({String name, int paise, Uint8List png})?> mapPicture(Ledger l, GeoMap g, Day today) async {
  final c = l.cycle(today), m = mapTotals(l, l.between(c.start, today));
  final by = gather(l, m.places, (p) => g.at(p.lat, p.lng).$2?.name);
  final best = by.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
  if (best.isEmpty) return null;
  final top = best.first, spot = g.districts.firstWhere((d) => d.name == top.key);

  final eaters = <int?, int>{};
  for (final e in m.visits.entries) {
    final p = l.places[e.key]!;
    if (g.at(p.lat, p.lng).$2 == spot) l.byCategory(e.value).forEach((k, v) => eaters[k] = (eaters[k] ?? 0) + v);
  }
  final cat = eaters.isEmpty ? null : l.category((eaters.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key);
  final who = cat == null ? Critter.egg : Critter.of(cat);
  await AtlasStore.instance.warm(who.sprite, const ['idle', 'loop']);

  const size = Size(1040, 480);
  final k = g.kerala;
  final eye = Eye(0, 0, math.log(size.height * 1.5 / ((k.bottom - k.top) * Eye.tilt)));
  // The spot sits right of the middle; the words go on the left.
  eye
    ..x = spot.cx - size.width * .20 / eye.scale
    ..y = spot.cy - size.height * .10 / eye.scale / Eye.tilt;

  final png = await _shoot(size, (canvas) {
    canvas.drawRect(Offset.zero & size, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(size.width, size.height), const [Color(0xFFE6F7FB), Color(0xFF9FDBDD)]));
    Slab slab(Region r, double h, Color color) {
      final rings = ringsOf(r, eye, size);
      return Slab(r.name, rings, path: pathOf(rings), height: h, color: color);
    }

    paintSlabs(canvas, [for (final r in g.states) if (r != k) slab(r, 5, const Color(0xFFDDEBDD))]);
    paintSlabs(canvas, [
      for (final r in g.districts)
        slab(r, 9 + 74 * math.sqrt(clamp01((by[r.name] ?? 0) / top.value)), (by[r.name] ?? 0) > 0 ? heat(by[r.name]! / top.value) : const Color(0xFFD3EBCB)),
    ]);
    // A quiet corner for the words.
    canvas.drawRect(Offset.zero & size, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(size.width * .60, 0), const [Color(0xF2F2FBFC), Color(0xCCF2FBFC), Color(0x00F2FBFC)], const [0, .55, 1]));
    final at = eye.to(spot.cx, spot.cy, size) - const Offset(0, 80);
    canvas.drawOval(Rect.fromCenter(center: at, width: 84, height: 24), Paint()..color = who.color.withValues(alpha: .5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    final info = AtlasStore.instance.sprites[who.sprite];
    _sprite(canvas, who.sprite, info?.clips['idle'] == null ? 'loop' : 'idle', 0, at + const Offset(0, 6), 190, tint: who.tint);
  });
  return (name: top.key, paise: top.value, png: png);
}

/// The vehicle, painted as far as it is owned.
Future<Uint8List> garagePicture(String model, double owned) async {
  await AtlasStore.instance.warm(model, const ['loop']);
  const size = Size(560, 560);
  final f = clamp01(owned) * 10, k = f.floor();
  return _shoot(size, (canvas) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 560), const [Color(0xFFA9D2E3), Color(0xFFCBE4EC), Color(0xFFAFC2CE), Color(0xFFBFCFD8)], const [0, .60, .605, 1]))
      ..drawOval(Rect.fromCenter(center: const Offset(280, 372), width: 440, height: 70), Paint()..color = const Color(0x30203040)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    _sprite(canvas, model, 'loop', k, const Offset(280, 452), 470);
    if (k < 10 && f > k) _sprite(canvas, model, 'loop', k + 1, const Offset(280, 452), 470, opacity: f - k);
  });
}

/// Creature ids for the feed widget, four per hour.
List<List<int>> feedByHour(Ledger l, Day today) => [
  for (var h = 0; h < 24; h++) [for (final c in likely(l, today, h * 60 + 30).take(4)) c.id],
];
