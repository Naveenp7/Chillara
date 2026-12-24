import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/emi.dart';
import 'package:chillara/engine/facts.dart';
import 'package:chillara/core/treats.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/db/db.dart';
import 'package:chillara/engine/day.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  for (final (size, text) in [(const Size(412, 915), 1.0), (const Size(320, 568), 1.0), (const Size(360, 640), 1.6)]) {
    testWidgets('meeting Chillu, ${size.width.round()} wide, text x$text', (t) async {
      final h = t.ensureSemantics();
      final store = await launch(t, size: size, text: text, before: (s) => s.set('onboarded', null));
      Future<void> next(String label) async {
        await t.tap(find.text(label));
        await settle(t, 480);
      }

      await run(t, 1000);
      await next("That's me");
      expect(find.text('Any name will do'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'Naveen');
      await next("That's me");
      expect(find.text('Your salary?'), findsOneWidget);
      // Type instead of turning the dial.
      await t.tap(find.bySemanticsLabel(RegExp('Type it instead')));
      await run(t, 500);
      await t.enterText(find.byType(TextField), '45000');
      await t.tap(find.text('Done'));
      await run(t, 500);
      expect(find.text('₹45,000'), findsOneWidget);
      await next('Next');
      expect(find.text('When is payday?'), findsOneWidget);
      await next('Next');
      for (final c in ['Fuel', 'Food', 'Savings']) {
        await t.ensureVisible(find.text(c));
        await t.tap(find.text(c), warnIfMissed: false);
        await run(t, 60);
      }
      await next('Adopt');
      await t.tap(find.text('Two-wheeler'));
      await settle(t);
      for (final (f, v) in [('EMI', '3850'), ('Months left', '20'), ('Interest, if you know', '9.75')]) {
        await t.ensureVisible(find.widgetWithText(TextField, f));
        await t.enterText(find.widgetWithText(TextField, f), v);
      }
      await next('Next');
      expect(find.text('Which is more you?'), findsOneWidget);
      await t.tap(find.text('Leave me be'));
      await next('Next');
      await next('Later');
      expect(find.text('UPI can feed them'), findsOneWidget);
      await next('Later');
      await next('Later');
      await next('Set');
      expect(find.text('Tap the egg'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Hatch the egg'));
      await run(t, 1700);
      expect(find.text('Hello, Naveen!'), findsOneWidget);
      await next('Enter my World');
      await settle(t, 600);
      expect(find.text('Safe today'), findsOneWidget);

      final l = await t.runAsync(store.read);
      expect(l!.salaryPaise, 4500000);
      expect([for (final c in l.categories) if (c.adopted) c.id], [Cat.fuel, Cat.food, Cat.savings]);
      expect(l.commitments.single.rateBp, 975);
      expect(l.flag('reminder', true), isFalse);
      h.dispose();
    });
  }

  test('balance from EMI, rate and months clears in exactly that many months', () {
    final owed = balanceFrom(385000, 975, 20);
    expect(schedule(outstanding: owed, rateBp: 975, emi: 385000, firstDue: Day.of(2027, 1, 5))!.length, 20);
    expect(balanceFrom(1000, 0, 12), 12000);
  });

  test('facts come from the data and eggs run out politely', () async {
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 24, 20));
    addTearDown(s.db.close);
    expect(facts(await s.read(), s.today), isEmpty);
    await fillDemo(s);
    expect(facts(await s.read(), s.today).length, greaterThan(3));
    final fresh = Store(AppDb(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 24, 20));
    addTearDown(fresh.db.close);
    for (final t in Treat.values) {
      expect(await fresh.giveTreat('egg'), t);
    }
    expect(await fresh.giveTreat('egg'), isNull);
  });
}
