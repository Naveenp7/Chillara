// Writes stills of the Monthly Movie from made-up data, to check them by eye.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/creatures/atlas.dart';
import 'package:chillara/engine/cycle.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/geo.dart';
import 'package:chillara/engine/keepsakes.dart';
import 'package:chillara/features/movie/film.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() => testWidgets('stills', (t) async {
  await t.runAsync(() async {
    for (final (family, file) in [('Baloo', 'BalooChettan2'), ('Manrope', 'Manrope')]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 24, 20));
    await fillDemo(s);
    final l = await s.read(), today = Day.of(2026, 12, 24);
    await AtlasStore.instance.init();
    final g = GeoMap.parse(await rootBundle.loadString('assets/geo/map.json'));
    final film = Film(movieOf(l, previousCycle(l.cycle(today), l.payday), g)!, l, g);
    await film.prepare();
    for (var i = 0; i < 18; i++) {
      final rec = ui.PictureRecorder();
      film.paint(Canvas(rec), const Size(270, 480), 1.2 + i * (28.7 / 17));
      final im = await rec.endRecording().toImage(270, 480);
      File('build/film/${'$i'.padLeft(2, '0')}.png').writeAsBytesSync((await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    }
    await s.db.close();
  });
});
