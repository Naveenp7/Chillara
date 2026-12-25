import 'package:chillara/core/demo.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/money/money.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/buy.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/days.dart';
import 'package:chillara/engine/friends.dart';
import 'package:chillara/features/add/number_pad.dart';
import 'package:chillara/features/diary/diary_page.dart';
import 'package:chillara/features/time/time_layer.dart';
import 'package:chillara/features/timeline/edit.dart';
import 'package:chillara/features/world/focus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

/// Focus, price check, boats, diary and past days in the real app.
void main() {
  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await settle(t, 1200);
  }

  Finder pay(String shop) => find.textContaining(shop);

  testWidgets('holding a creature shows its real numbers, then feeds it', (t) async {
    final s = await launch(t, before: fillDemo);
    final l = (await t.runAsync(s.read))!;
    final food = l.byCategory(l.inCycle(l.cycle(s.today)))[Cat.food] ?? 0, c = l.category(Cat.food)!;
    await t.longPress(find.bySemanticsLabel(RegExp('^${c.creatureName},')));
    await settle(t, 1600);
    expect(find.byType(FocusLayer), findsOneWidget);
    expect(find.text(Money.format(food)), findsWidgets);
    await back(t);
    expect(find.byType(FocusLayer), findsNothing);
    await t.longPress(find.bySemanticsLabel(RegExp('^${c.creatureName},')));
    await settle(t, 1600);
    await t.ensureVisible(find.text('Feed'));
    await t.tap(find.text('Feed'));
    await settle(t, 900);
    expect(find.byType(NumberPad), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('a held creature that is moved is carried instead', (t) async {
    await launch(t, before: fillDemo);
    final g = await t.startGesture(t.getCenter(find.bySemanticsLabel(RegExp('^Biri,'))));
    await run(t, 700);
    await g.moveBy(const Offset(30, -60));
    await settle(t, 300);
    expect(find.byType(FocusLayer), findsNothing);
    await g.up();
    await settle(t, 800);
    expect(find.byType(FocusLayer), findsNothing);
  });

  testWidgets('the price check shows the engine figure and fills the pad', (t) async {
    final s = await launch(t, before: fillDemo);
    final b = buyCheck((await t.runAsync(s.read))!, s.today, 29900);
    await t.tap(find.bySemanticsLabel('Can I buy this?'));
    await settle(t, 900);
    for (final k in ['2', '9', '9']) {
      await t.tap(find.descendant(of: find.byType(NumberPad), matching: find.text(k)));
      await t.pump(const Duration(milliseconds: 30));
    }
    await settle(t, 900);
    final v = b.short > 0 ? b.short : (b.days == 0 ? b.freeAfter - b.freeAfter % 100 : b.after - b.after % 100);
    expect(find.textContaining(Money.format(v)), findsWidgets);
    await t.tap(find.text('I bought it'));
    await settle(t, 1200);
    expect(find.text('₹299'), findsOneWidget);
    expect(find.byType(NumberPad), findsOneWidget);
  });

  testWidgets('a boat is sent, comes home, and can be sent back', (t) async {
    final s = await launch(t, before: (s) async => s.add(const Draft(paise: 90000, categoryId: Cat.food, merchant: 'Grill Town')));
    Future<int> owed() async => boatsOf((await t.runAsync(s.read))!).fold<int>(0, (a, b) => a + b.left);
    await t.tap(find.bySemanticsLabel(RegExp('payments list')));
    await settle(t, 900);
    await t.tap(pay('Grill Town').last);
    await settle(t, 900);
    await t.scrollUntilVisible(find.text('Friends owe me'), 200, scrollable: find.descendant(of: find.byType(EditPage), matching: find.byType(Scrollable)).first);
    await settle(t);
    await t.tap(find.text('Friends owe me'));
    await settle(t, 900);
    Future<void> friend(String n) async {
      await t.enterText(find.byType(TextField).last, n);
      await settle(t);
      await t.ensureVisible(find.bySemanticsLabel('Add friend'));
      await t.tap(find.bySemanticsLabel('Add friend'));
      await settle(t);
    }

    await friend('Rahul');
    await friend('Anu');
    await t.ensureVisible(find.text('Send the boats'));
    await t.tap(find.text('Send the boats'));
    await settle(t, 900);
    expect(await owed(), 60000);
    await back(t);
    await back(t);
    await t.tap(find.bySemanticsLabel(RegExp("^Rahul's boat")));
    await settle(t, 1200);
    expect(find.text('₹600'), findsOneWidget);
    await t.tap(find.bySemanticsLabel(RegExp('^Rahul owes')));
    await settle(t, 900);
    await t.tap(find.text('All came back'));
    await settle(t, 3600);
    expect(await owed(), 30000);
    await t.tap(find.text('Undo'));
    await settle(t, 1600);
    expect(await owed(), 60000);
    expect(t.takeException(), isNull);
  });

  testWidgets('pinching goes to the week and the month, and home again', (t) async {
    final s = await launch(t, before: fillDemo);
    final l = (await t.runAsync(s.read))!, week = weekOf(s.today), month = monthOf(s.today);
    int sum(({Day from, Day to}) r) => l.spent(l.between(r.from, r.to));
    Future<void> pinch(double from, double to) async {
      const c = Offset(206, 480);
      final a = await t.startGesture(c + Offset(from, 0)), b = await t.startGesture(c - Offset(from, 0));
      for (var i = 1; i <= 10; i++) {
        final d = from + (to - from) * i / 10;
        await a.moveTo(c + Offset(d, 0));
        await b.moveTo(c - Offset(d, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await a.up();
      await b.up();
      await settle(t, 1600);
    }

    await pinch(150, 65);
    expect(find.byType(TimeLayer), findsOneWidget);
    expect(find.text(Money.format(sum(week))), findsWidgets);
    await pinch(150, 65);
    expect(find.text(Money.format(sum(month))), findsWidgets);
    await back(t);
    expect(find.byType(TimeLayer), findsNothing);
    expect(find.textContaining('Safe today').evaluate().length + find.text('Rest day').evaluate().length, 1);
    expect(t.takeException(), isNull);
  });

  testWidgets('an older day opens with exactly its own payments', (t) async {
    final s = await launch(t, before: fillDemo);
    final l = (await t.runAsync(s.read))!, week = weekOf(s.today.plus(-7));
    final d = [for (var d = week.from; d <= week.to; d = d.plus(1)) d].firstWhere((d) => l.between(d, d).isNotEmpty);
    final facts = daysOf(l, d, d)[d]!;
    await t.tap(find.bySemanticsLabel('Past days'));
    await settle(t, 1600);
    await t.tap(find.bySemanticsLabel('Earlier week'));
    await settle(t, 1600);
    final name = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d.weekday - 1];
    await t.tap(find.text('$name ${d.dayOfMonth}'));
    await settle(t, 1600);
    expect(find.text(Money.format(facts.spent)), findsWidgets);
    await back(t);
    expect(find.bySemanticsLabel('Earlier week'), findsOneWidget);
    await back(t);
    expect(find.byType(TimeLayer), findsNothing);
  });

  for (final (name, calm, text, size) in [
    ('without animations', true, 1.0, const Size(412, 915)),
    ('with large text on a small phone', false, 1.6, const Size(360, 640)),
  ]) {
    testWidgets('every new screen works $name', (t) async {
      await launch(t, before: fillDemo, calm: calm, text: text, size: size);
      await t.longPress(find.bySemanticsLabel(RegExp('^Biri,')));
      await settle(t, 1600);
      expect(find.byType(FocusLayer), findsOneWidget);
      await back(t);
      expect(find.byType(FocusLayer), findsNothing);
      for (final p in ['Can I buy this?', 'Past days']) {
        await t.tap(find.bySemanticsLabel(p));
        await settle(t, 1600);
        if (p == 'Past days') {
          await t.tap(find.text('Month'));
          await settle(t, 1600);
        }
        await back(t);
      }
      await t.tap(find.bySemanticsLabel(RegExp("'s boat")).first);
      await settle(t, 1600);
      await t.tap(find.bySemanticsLabel(RegExp(' owes ')).first);
      await settle(t, 1600);
      await t.tap(find.text('All came back'));
      await settle(t, 1600);
      await back(t);
      await settle(t, 6000); // the note at the bottom leaves
      await t.tap(find.bySemanticsLabel('Den'));
      await settle(t, 1600);
      await t.ensureVisible(find.bySemanticsLabel(RegExp('^Diary')));
      await t.tap(find.bySemanticsLabel(RegExp('^Diary')));
      await settle(t, 1600);
      expect(find.byType(DiaryPage), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Earlier week'));
      await settle(t, 1600);
      expect(t.takeException(), isNull);
    });
  }
}
