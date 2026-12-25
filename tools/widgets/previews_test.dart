// Paints the map and garage pictures from made-up data, for the widget picker.
// Run: flutter test tools/widgets/previews_test.dart && python tools/widgets/make_widgets.py
import 'dart:io';

import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/creatures/atlas.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/geo.dart';
import 'package:chillara/features/outside/pictures.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() => testWidgets('paint', (t) async {
  await t.runAsync(() async {
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 24, 20));
    await fillDemo(s);
    final l = await s.read();
    await AtlasStore.instance.init();
    final g = GeoMap.parse(await rootBundle.loadString('assets/geo/map.json'));
    final m = (await mapPicture(l, g, Day.of(2026, 12, 24)))!;
    Directory('build/widgets').createSync(recursive: true);
    File('build/widgets/map.png').writeAsBytesSync(m.png);
    File('build/widgets/garage.png').writeAsBytesSync(await garagePicture('scooter', .39));
    await s.db.close();
  });
});
