import 'dart:io';

import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/geo.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  final g = GeoMap.parse(File('assets/geo/map.json').readAsStringSync());

  test('real towns land in the right state and district', () {
    for (final (name, lat, lng, state, district) in const [
      ('Kakkanad', 10.0159, 76.3419, 'Kerala', 'Ernakulam'), ('Fort Kochi beach', 9.9667, 76.2399, 'Kerala', 'Ernakulam'), ('Munnar', 10.0889, 77.0595, 'Kerala', 'Idukki'),
      ('Kozhikode beach', 11.2627, 75.7672, 'Kerala', 'Kozhikode'), ('Alappuzha', 9.4981, 76.3388, 'Kerala', 'Alappuzha'), ('Kovalam', 8.3988, 76.9782, 'Kerala', 'Thiruvananthapuram'),
      ('Kasaragod', 12.4996, 74.9869, 'Kerala', 'Kasaragod'), ('Kalpetta', 11.6103, 76.0828, 'Kerala', 'Wayanad'), ('Palakkad', 10.7867, 76.6548, 'Kerala', 'Palakkad'),
      ('Bengaluru', 12.9716, 77.5946, 'Karnataka', null), ('Chennai', 13.0827, 80.2707, 'Tamil Nadu', null), ('Mumbai', 19.0760, 72.8777, 'Maharashtra', null),
      ('Leh', 34.1526, 77.5771, 'Ladakh', null), ('Delhi', 28.6139, 77.2090, 'Delhi', null), ('Coimbatore', 11.0168, 76.9558, 'Tamil Nadu', null),
    ]) {
      final (s, d) = g.at(lat, lng);
      expect((s?.name, d?.name), (state, district), reason: name);
    }
    expect(g.at(25.2, 55.27).$1, isNull, reason: 'Dubai is not on this map');
  });

  test('map plus off-map equals the timeline, for every filter and day', () async {
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 24, 20));
    addTearDown(s.db.close);
    await fillDemo(s);
    await s.add(const Draft(paise: 5000, type: 'refund', categoryId: Cat.food, merchant: 'Paragon'));
    final l = await s.read();
    for (var d = 0; d < 40; d += 3) {
      final txs = l.between(s.today - d, s.today).toList();
      expect(mapTotals(l, txs).total, l.spent(txs));
      final by = l.byCategory(txs);
      for (final c in l.categories) {
        expect(mapTotals(l, txs, category: c.id).total, by[c.id] ?? 0);
      }
      final m = mapTotals(l, txs);
      // Every pinned rupee is in a state, and Kerala equals its districts.
      final states = gather(l, m.places, (p) => g.at(p.lat, p.lng).$1?.name), districts = gather(l, m.places, (p) => g.at(p.lat, p.lng).$2?.name);
      expect(states.values.fold(0, (a, b) => a + b), m.placed);
      expect(states['Kerala'] ?? 0, districts.values.fold(0, (a, b) => a + b));
      expect(gather(l, m.places, hexOf).values.fold(0, (a, b) => a + b), m.placed);
    }
    final m = mapTotals(l, l.txs);
    expect(m.road, greaterThan(0));
    expect(m.cloud, greaterThan(0));
    expect(m.roadTxs.every((t) => t.commitmentId != null), isTrue);
  });

  test('a district is remembered only roughly and never becomes a hotspot', () async {
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 24, 20));
    addTearDown(s.db.close);
    final w = g.districts.firstWhere((d) => d.name == 'Wayanad');
    final id = await s.add(const Draft(paise: 9000, categoryId: Cat.food, merchant: 'Hill shop'));
    expect(mapTotals(await s.read(), (await s.read()).txs).lost, 9000);
    await s.setPlace(id!, await s.roughPlace(w.name, w.cx, w.cy));
    expect(await s.roughPlace(w.name, w.cx, w.cy), 1);
    final l = await s.read(), p = l.places.values.single;
    expect(g.at(p.lat, p.lng).$2!.name, 'Wayanad');
    expect(hexOf(p), isNull);
    expect(stamps(l, g).single.name, 'Wayanad');
    // The shop is online after all: it moves to Cloud City.
    await s.setOnline(l.txs.single.merchantId!, true);
    expect(mapTotals(await s.read(), (await s.read()).txs).cloud, 9000);
  });

  for (final (size, text) in [(const Size(412, 915), 1.0), (const Size(320, 568), 1.0), (const Size(360, 640), 1.6)]) {
    testWidgets('the map opens, zooms, filters and plays, ${size.width.round()} wide, text x$text', (t) async {
      final h = t.ensureSemantics();
      await launch(t, size: size, text: text, before: fillDemo);
      await t.tap(find.bySemanticsLabel('Map'));
      for (var i = 0; i < 6; i++) {
        await settle(t, 400);
      }
      expect(find.bySemanticsLabel(RegExp('^Cloud City, ')), findsOneWidget);
      await t.tap(find.bySemanticsLabel('India'));
      await settle(t, 900);
      await t.tap(find.bySemanticsLabel('Near me'));
      await settle(t, 900);
      await t.tap(find.bySemanticsLabel('Play'));
      await run(t, 1500);
      await t.tap(find.bySemanticsLabel('Pause'));
      await t.tap(find.bySemanticsLabel('Only Food'));
      await settle(t, 300);
      expect(find.bySemanticsLabel('Show everyone again'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Kerala'));
      await settle(t, 900);
      await t.tap(find.bySemanticsLabel(RegExp('^No place yet, ')), warnIfMissed: false);
      await settle(t, 500);
      h.dispose();
    });
  }
}
