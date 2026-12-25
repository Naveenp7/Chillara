import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/entry_text.dart';
import 'package:chillara/engine/reminders.dart';
import 'package:chillara/engine/safe.dart';
import 'package:chillara/features/add/add_overlay.dart';
import 'package:chillara/features/add/confirm_sheet.dart';
import 'package:chillara/features/garage/garage_page.dart';
import 'package:chillara/features/outside/outside_page.dart';
import 'package:chillara/features/outside/publish.dart';
import 'package:chillara/features/settings/commitment_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  // Tuesday 1 December 2026, 10 am. Payday is the 5th.
  final now = DateTime(2026, 12, 1, 10), today = Day.of(2026, 12, 1);
  late Store s;

  setUp(() async {
    s = Store(AppDb(NativeDatabase.memory()), clock: () => now);
    await s.set('salaryPaise', 4500000);
    await s.set('payday', 5);
    await s.set('reminder', true);
    await s.set('reminderMinute', 21 * 60);
    await s.saveCommitment(CommitmentsCompanion.insert(kind: 'emi', name: 'Bike EMI', amountPaise: 385000, dueRule: 'monthly:5', startDay: today));
    for (var i = 0; i < 3; i++) {
      await s.add(const Draft(paise: 2000, categoryId: Cat.tea));
    }
  });
  tearDown(() => s.db.close());

  test('one message a day besides due dates, never in quiet hours', () async {
    final plan = planReminders(await s.read(), today, 600);
    final others = [for (final r in plan) if (r.channel != Channel.due) r.day];
    expect(others.toSet().length, others.length);
    expect(plan.every((r) => r.minute >= quietTo && r.minute < quietFrom), isTrue);
    expect([for (final r in plan) if (r.channel == Channel.due && r.day < today + 10) (r.day, r.title, r.text)], [(Day.of(2026, 12, 2), 'Bike EMI in 3 days', '₹3,850'), (Day.of(2026, 12, 4), 'Bike EMI tomorrow', '₹3,850')]);
    expect(plan.where((r) => r.day == Day.of(2026, 12, 5) && r.channel != Channel.due).single.channel, Channel.payday);
    expect(plan.where((r) => r.day == Day.of(2026, 12, 6)).single.channel, Channel.episode);
    // Goes quiet by itself.
    expect(plan.where((r) => r.channel == Channel.tuck).last.day, lessThan(today + patience));
  });

  test('done things are not reminded', () async {
    await s.tuckIn();
    final l = await s.read(), bike = l.commitments.single;
    await s.add(Draft(paise: 385000, categoryId: Cat.vehicle, commitmentId: bike.id));
    final plan = planReminders(await s.read(), today, 600);
    expect(plan.any((r) => r.day == today), isFalse);
    expect(plan.any((r) => r.channel == Channel.due && r.day < today + 10), isFalse);
  });

  test('switches and a late reminder time are respected', () async {
    await s.set('reminderMinute', 23 * 60);
    expect(planReminders(await s.read(), today, 600).firstWhere((r) => r.channel == Channel.tuck).minute, lessThan(quietFrom));
    for (final k in ['reminder', 'remindDue', 'remindPayday', 'remindEpisode']) {
      await s.set(k, false);
    }
    expect(planReminders(await s.read(), today, 600), isEmpty);
  });

  test('widgets know safe-to-spend for the next two weeks', () async {
    final l = await s.read(), days = comingDays(l, today);
    expect(days.length, 14);
    expect(days.first['today'], safeToSpend(l, today).today);
    expect(days[3]['today'], safeToSpend(l, today.plus(3)).today);
  });

  test('a pasted bank message gives one amount, not many', () {
    expect(bankAmount('Rs.180.50 debited from A/c XX1234 on 22-12-26 to raju@upi. Ref 636512345678. Bal INR 4,500'), 18050);
    expect(bankAmount('INR 1,24,500 credited'), 12450000);
    expect(bankAmount('OTP is 482913'), isNull);
  });

  group('opened from outside', () {
    Map<String, String>? wish;
    Future<void> open(WidgetTester t, Map<String, String> w) async {
      wish = w;
      await launch(t, before: fillDemo, native: (c) async {
        if (c.method != 'wish') return null;
        final out = wish;
        wish = null;
        return out;
      });
      await settle(t, 1200);
    }

    testWidgets('feed widget opens the pad for one creature', (t) async {
      final h = t.ensureSemantics();
      await open(t, {'go': 'add', 'cat': '${Cat.tea}'});
      expect(find.byType(AddOverlay), findsOneWidget);
      h.dispose();
    });
    testWidgets('garage', (t) async {
      await open(t, {'go': 'garage'});
      expect(find.byType(GaragePage), findsOneWidget);
      await settle(t, 2000);
    });
    testWidgets('bills', (t) async {
      await open(t, {'go': 'bills'});
      expect(find.byType(CommitmentsPage), findsOneWidget);
    });
    testWidgets('shared text', (t) async {
      await open(t, {'go': 'text', 'text': 'chaya 20, petrol 500'});
      expect(find.byType(ConfirmSheet), findsOneWidget);
    });
    testWidgets('nonsense does nothing', (t) async {
      await open(t, {'go': 'rm -rf', 'cat': 'x'});
      expect(find.bySemanticsLabel('Add expense'), findsOneWidget);
    });
  });

  for (final (size, text) in [(const Size(320, 568), 1.0), (const Size(360, 640), 1.6)]) {
    testWidgets('reminder settings, ${size.width.round()} wide, text x$text', (t) async {
      final store = await launch(t, size: size, text: text, before: fillDemo, native: (c) async => c.method == 'wish' ? null : null);
      final nav = t.state<NavigatorState>(find.byType(Navigator).first);
      nav.push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => const OutsidePage()));
      await settle(t, 600);
      await t.tap(find.text('EMIs & bills'));
      await settle(t, 400);
      expect((await t.runAsync(store.read))!.flag('remindDue', true), isFalse);
      await t.drag(find.byType(Scrollable).last, const Offset(0, -500));
      await settle(t, 200);
    });
  }
}
