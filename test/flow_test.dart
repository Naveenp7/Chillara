import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/episode.dart';
import 'package:chillara/engine/flow.dart';
import 'package:chillara/engine/garage.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  final now = DateTime(2026, 12, 24, 20);
  Future<Store> demo() async {
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => now);
    addTearDown(s.db.close);
    await fillDemo(s);
    return s;
  }

  test('the river adds up in every demo month, all the way down', () async {
    final s = await demo();
    final l = await s.read();
    void check(Stream x) {
      if (x.kids.isNotEmpty) expect(x.kids.fold(0, (a, k) => a + k.paise), x.paise, reason: x.label);
      if (x.parts.isNotEmpty) expect(x.parts.fold(0, (a, p) => a + p.$2), x.paise, reason: x.label);
      x.kids.forEach(check);
    }

    for (final d in [0, 31, 62]) {
      final r = salaryRiver(l, l.cycle(s.today.plus(-d)));
      expect(r.source.paise, r.income + r.untracked);
      check(r.source);
    }
  });

  test('episode numbers come straight from the week', () async {
    final s = await demo();
    // Thursday: last week's episode. Sunday at 6 pm: this week's.
    expect(episodeWeek(s.today, 20 * 60), s.today.monday.plus(-7));
    expect(episodeWeek(Day.of(2026, 12, 27), 17 * 60), Day.of(2026, 12, 14));
    expect(episodeWeek(Day.of(2026, 12, 27), 18 * 60), Day.of(2026, 12, 21));
    final l = await s.read(), m = s.today.monday.plus(-7), e = episodeOf(l, m)!;
    expect(e.total, l.spent(l.between(m, m.plus(6))));
    expect(e.biggest!.amountPaise, l.between(m, m.plus(6)).where((t) => t.type == 'expense' && t.commitmentId == null).map((t) => t.amountPaise).reduce((a, b) => a > b ? a : b));
    expect(e.lastQuest, isNull);
    await s.set('quest:$m', 'shop:${e.quest.merchantId ?? 1}:0');
    expect(episodeOf(await s.read(), m)!.lastQuest, isNotNull);
    expect(episodeOf(await s.read(), m.plus(-7 * 40)), isNull);
  });

  test('odometer only counts up, and gives a cost per km', () async {
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => now);
    addTearDown(s.db.close);
    final bike = await s.saveCommitment(CommitmentsCompanion.insert(kind: 'emi', name: 'Bike', amountPaise: 300000, dueRule: 'monthly:5', startDay: s.today));
    await s.db.into(s.db.odometer).insert(OdometerCompanion.insert(commitmentId: Value(bike), day: s.today.plus(-10), km: 1000));
    await s.add(const Draft(paise: 50000, categoryId: Cat.fuel, merchant: 'Pump'));
    expect(await s.addOdometer(bike, 900), isFalse);
    expect(await s.addOdometer(bike, 1200), isTrue);
    expect(await s.addOdometer(bike, 1250), isTrue);
    final l = await s.read();
    expect(l.odometer.length, 2);
    expect(vehicleCost(l, l.commitments.single, s.today).perKm, 50000 ~/ 250);
  });

  for (final (size, text) in [(const Size(412, 915), 1.0), (const Size(320, 568), 1.0), (const Size(360, 640), 1.6)]) {
    testWidgets('flow, garage, patterns and episode, ${size.width.round()} wide, text x$text', (t) async {
      final h = t.ensureSemantics();
      await launch(t, size: size, text: text, before: fillDemo);
      await t.tap(find.bySemanticsLabel('Flow'));
      for (var i = 0; i < 5; i++) {
        await settle(t, 400);
      }
      await t.tap(find.bySemanticsLabel(RegExp('^Spending, ')));
      await settle(t, 1000);
      await t.tap(find.bySemanticsLabel(RegExp('^Food, ')));
      await settle(t, 1000);
      // The phone's own Back goes up one stream and stays in Flow.
      await t.binding.handlePopRoute();
      await settle(t, 1000);
      expect(find.bySemanticsLabel(RegExp('^Food, ')), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Back up the river'));
      await settle(t, 1000);

      Future<void> scrollAll() async {
        for (var i = 0; i < 8; i++) {
          await t.drag(find.byType(Scrollable).last, const Offset(0, -300), warnIfMissed: false);
          await settle(t, 100);
        }
      }

      await t.tap(find.bySemanticsLabel('Garage'));
      await settle(t, 2400);
      expect(find.textContaining('% yours'), findsOneWidget);
      await scrollAll();
      await t.binding.handlePopRoute();
      await settle(t, 500);
      await t.tap(find.bySemanticsLabel('Patterns'));
      await settle(t, 1500);
      await scrollAll();
      await t.binding.handlePopRoute();
      await settle(t, 500);
      await t.tap(find.bySemanticsLabel('Episode, new'));
      await settle(t, 800);
      for (var i = 0; i < 5; i++) {
        await t.tapAt(Offset(size.width * .7, size.height * .5));
        await settle(t, 700);
      }
      expect(find.text('A small dare'), findsOneWidget);
      h.dispose();
    });
  }
}
