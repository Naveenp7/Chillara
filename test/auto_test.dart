import 'package:chillara/core/capture.dart';
import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/cycle.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/garage.dart';
import 'package:chillara/engine/ledger.dart';
import 'package:chillara/engine/safe.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show AxisDirection, Scrollable, Size, TextField;
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

/// EMIs, bills and salary that the app adds on their day.
void main() {
  var clock = DateTime(2026, 12, 25, 10);
  late Store s;

  setUp(() async {
    clock = DateTime(2026, 12, 25, 10);
    s = Store(AppDb(NativeDatabase.memory()), clock: () => clock);
    await s.set('onboarded', true);
  });
  tearDown(() => s.db.close());

  Future<int> emi({String kind = 'emi', String name = 'Scooter', int paise = 859900, int dom = 5, int? months = 36, int? left}) {
    final days = dueDays('monthly:$dom', s.today, s.today.plus(31 * 40));
    return s.saveCommitment(CommitmentsCompanion.insert(
      kind: kind, name: name, amountPaise: paise, dueRule: 'monthly:$dom', startDay: s.today,
      endDay: Value(months == null ? null : days[months - 1]), categoryId: const Value(Cat.vehicle), model: const Value('scooter'),
      outstandingPaise: Value(left), principalPaise: Value(left), rateBp: Value(left == null ? null : 1200), outstandingDay: Value(left == null ? null : s.today - 1),
    ));
  }

  Captured sms(int paise, DateTime at, {bool out = true, String payee = '', String id = 'a', String? type}) =>
      Captured({'id': id, 'paise': paise, 'out': out, 'kind': out ? 'DEBIT' : 'CREDIT', 'payee': payee, 'ref': '', 'account': '', 'bank': '', 'at': at.millisecondsSinceEpoch, 'sms': true, 'online': false, 'type': type});

  List<Tx> paid(Ledger l) => [for (final t in l.txs) if (t.commitmentId != null) t];

  test('an EMI is spent on its day, 36 times and never again', () async {
    await emi();
    expect(await s.catchUp(), isEmpty, reason: 'the 5th has not come');
    // Two years with the app opened now and then, then daily around the end.
    for (var d = DateTime(2026, 12, 26, 8); d.isBefore(DateTime(2030, 6)); d = DateTime(d.year, d.month, d.day + (d.year < 2029 ? 9 : 1), 8)) {
      clock = d;
      await s.catchUp();
      await s.catchUp();
    }
    final l = await s.read(), all = paid(l);
    expect(all.length, 36);
    expect({for (final t in all) t.day.dayOfMonth}, {5});
    expect({for (final t in all) (t.day.year, t.day.month)}.length, 36, reason: 'one in each month');
    expect(all.last.day, Day.of(2027, 1, 5));
    expect(all.first.day, Day.of(2029, 12, 5));
    expect(l.spent(all), 36 * 859900);
    final v = loanView(l, l.commitments.single, s.today);
    expect((v.monthsLeft, v.owned), (0, 1.0));
    expect(dueItems(l, s.today, s.today.plus(60)), isEmpty);
  });

  test('on its day money moves from set aside to spent and safe today stays', () async {
    await s.setSalary(4500000);
    await emi();
    clock = DateTime(2027, 1, 4, 10);
    await s.catchUp();
    final before = safeToSpend(await s.read(), Day.of(2027, 1, 5));
    clock = DateTime(2027, 1, 5, 10);
    expect(await s.catchUp(), [(name: 'Scooter', paise: 859900)]);
    final after = safeToSpend(await s.read(), s.today);
    expect((before.commitmentsLeft, after.commitmentsLeft), (859900, 0));
    expect(after.spent - before.spent, 859900);
    expect(after.today, before.today);
  });

  test('a deleted one stays deleted', () async {
    await emi();
    clock = DateTime(2027, 1, 5, 10);
    await s.catchUp();
    await s.remove((await s.read()).txs.single.id);
    clock = DateTime(2027, 1, 6, 10);
    expect(await s.catchUp(), isEmpty);
    expect((await s.read()).txs, isEmpty);
  });

  group('counted once', () {
    test('the bank message comes later, with the lender under another name', () async {
      await emi();
      clock = DateTime(2027, 1, 5, 7);
      await s.catchUp();
      expect((await s.capture(sms(859900, DateTime(2027, 1, 7, 11), payee: 'BAJAJ FINANCE')))!.fresh, isFalse);
      final l = await s.read();
      expect(l.txs.length, 1);
      expect(l.payments.length, 1);
      // A second payment of the same size is a new one.
      expect((await s.capture(sms(859900, DateTime(2027, 1, 8, 11), payee: 'SOMEONE', id: 'b')))!.fresh, isTrue);
    });

    test('the bank message or my own entry came first', () async {
      await emi();
      clock = DateTime(2027, 1, 5, 12);
      await s.capture(sms(859900, DateTime(2027, 1, 5, 6), payee: 'ACH DEBIT'));
      expect((await s.read()).asking.length, 1);
      expect(await s.catchUp(), isEmpty);
      clock = DateTime(2027, 2, 3, 12);
      await s.add(const Draft(paise: 859900, categoryId: Cat.vehicle));
      clock = DateTime(2027, 2, 5, 12);
      expect(await s.catchUp(), isEmpty);
      final l = await s.read();
      expect(l.asking, isEmpty);
      expect((l.txs.length, paid(l).length, l.payments.length), (2, 2, 2));
    });

    test('a subscription needs the right name too', () async {
      await emi(kind: 'subscription', name: 'Netflix', paise: 19900, months: null);
      clock = DateTime(2027, 1, 5, 7);
      await s.catchUp();
      expect((await s.capture(sms(19900, DateTime(2027, 1, 5, 9), payee: 'City Bakery')))!.fresh, isTrue);
      expect((await s.capture(sms(19900, DateTime(2027, 1, 5, 9), payee: 'NETFLIX COM', id: 'b')))!.fresh, isFalse);
    });

    test('the due day is moved later in a month already paid', () async {
      final id = await emi();
      clock = DateTime(2027, 1, 5, 7);
      await s.catchUp();
      await s.saveCommitment(CommitmentsCompanion(id: Value(id), dueRule: const Value('monthly:20')));
      clock = DateTime(2027, 1, 21, 7);
      expect(await s.catchUp(), isEmpty);
      clock = DateTime(2027, 2, 21, 7);
      expect((await s.catchUp()).length, 1);
    });
  });

  test('a loan with a balance ends with what is left, then stops', () async {
    await emi(paise: 340000, months: null, left: 1000000);
    await s.catchUp();
    clock = DateTime(2027, 8, 1);
    await s.catchUp();
    final l = await s.read(), all = paid(l);
    expect(all.length, 4);
    expect(all.first.amountPaise, lessThan(340000));
    expect(outstandingNow(l.commitments.single, l.payments), 0);
    expect(l.spent(all), 1000000 + l.payments.fold(0, (a, p) => a + p.interestPaise!));
    expect(dueItems(l, s.today, s.today.plus(90)), isEmpty);
  });

  test('switched off it waits for me, and bills wait by default', () async {
    final a = await emi();
    await emi(kind: 'bill', name: 'KSEB', paise: 90000, months: null);
    await s.set('auto:$a', false);
    clock = DateTime(2027, 1, 9);
    expect(await s.catchUp(), isEmpty);
    expect(safeToSpend(await s.read(), s.today).commitmentsLeft, 949900);
    await s.set('auto:$a', true);
    expect((await s.catchUp()).single.name, 'Scooter');
  });

  group('salary', () {
    int income(Ledger l) => incomeIn(l, l.cycle(s.today));

    test('comes once a month and extra income is on top', () async {
      await s.setSalary(4500000);
      expect((await s.catchUp()).single, (name: 'Salary', paise: 4500000));
      await s.add(const Draft(paise: 2500000, type: 'income', merchant: 'Freelance'));
      expect(income(await s.read()), 7000000);
      expect(safeToSpend(await s.read(), s.today).available, 7000000);
      clock = DateTime(2027, 3, 2);
      expect((await s.catchUp()).length, 3, reason: 'January, February and March');
      expect(income(await s.read()), 4500000);
    });

    test('extra income before payday is not taken for the salary', () async {
      await s.set('payday', 7);
      await s.set('calendarMonths', true);
      await s.setSalary(4500000);
      await s.catchUp();
      clock = DateTime(2027, 1, 2, 9);
      await s.catchUp();
      await s.add(const Draft(paise: 3000000, type: 'income', merchant: 'Freelance'));
      expect(safeToSpend(await s.read(), s.today).available, 7500000);
      clock = DateTime(2027, 1, 7, 9);
      expect((await s.catchUp()).length, 1);
      expect(safeToSpend(await s.read(), s.today).available, 7500000);
    });

    test('the real credit gives the exact amount, before or after', () async {
      await s.setSalary(4500000);
      await s.catchUp();
      clock = DateTime(2027, 1, 1, 7);
      await s.catchUp();
      expect((await s.capture(sms(4621050, DateTime(2027, 1, 2, 11), out: false, payee: 'ACME LTD')))!.fresh, isFalse);
      expect(income(await s.read()), 4621050);
      clock = DateTime(2027, 2, 1, 12);
      await s.capture(sms(4400000, DateTime(2027, 2, 1, 8), out: false, payee: 'ACME LTD', id: 'b'));
      expect(await s.catchUp(), isEmpty);
      expect(income(await s.read()), 4400000);
      expect((await s.read()).asking, isEmpty);
    });

    test('one I wrote down already is enough', () async {
      await s.setSalary(4500000);
      await s.add(Draft(paise: 3000000, type: 'income', merchant: 'Office', at: DateTime(2026, 12, 3)));
      expect(await s.catchUp(), isEmpty);
    });

    test('a raise corrects this month and the next ones, not the past', () async {
      await s.setSalary(4500000);
      await s.catchUp();
      clock = DateTime(2027, 1, 1, 9);
      await s.catchUp();
      await s.setSalary(6000000);
      expect(income(await s.read()), 6000000);
      clock = DateTime(2027, 2, 1, 9);
      await s.catchUp();
      expect([for (final t in (await s.read()).txs) t.amountPaise], [6000000, 6000000, 4500000]);
    });

    test('switched off nothing is added', () async {
      await s.setSalary(4500000);
      await s.set('autoSalary', false);
      expect(await s.catchUp(), isEmpty);
      expect(safeToSpend(await s.read(), s.today).estimated, isTrue);
    });
  });

  for (final (size, text) in [(const Size(320, 568), 1.0), (const Size(360, 640), 1.6)]) {
    testWidgets('extra income and the switches, ${size.width.round()} x$text', (t) async {
      final store = await launch(t, size: size, text: text, before: (s) => s.setSalary(4500000));
      expect((await t.runAsync(store.read))!.txs.single.amountPaise, 4500000, reason: 'added when the app opened');
      await settle(t, 4000);
      await t.tap(find.bySemanticsLabel('Settings'));
      await settle(t);
      await t.tap(find.text('Income'));
      await settle(t, 800);
      await t.enterText(find.byType(TextField).first, '2500');
      await t.enterText(find.byType(TextField).last, 'Freelance');
      await t.ensureVisible(find.text('Add'));
      await settle(t);
      await t.tap(find.text('Add'));
      await settle(t, 800);
      final l = (await t.runAsync(store.read))!;
      expect(incomeIn(l, l.cycle(store.today)), 4750000);
      expect(find.text('+₹2,500'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.binding.handlePopRoute();
      await settle(t, 800);

      await t.tap(find.text('EMIs & bills'));
      await settle(t, 800);
      await t.tap(find.text('Add'));
      await settle(t, 800);
      Future<void> fill(String label, String value) async {
        final box = find.widgetWithText(TextField, label);
        await t.scrollUntilVisible(box, 60, scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last);
        await settle(t);
        await t.enterText(box, value);
      }

      await fill('Name', 'Scooter');
      await fill('EMI', '8599');
      await fill('Day of month', '${store.today.dayOfMonth}');
      await fill('Months left', '36');
      await t.tap(find.text('Save'));
      await settle(t, 800);
      var m = (await t.runAsync(store.read))!;
      expect(m.txs.where((x) => x.commitmentId != null).single.amountPaise, 859900, reason: 'due today, so spent today');
      final end = m.commitments.single.endDay;

      // Saving again on the due day must not shorten the loan.
      await t.tap(find.text('Scooter'));
      await settle(t, 800);
      await t.tap(find.text('Save'));
      await settle(t, 800);
      m = (await t.runAsync(store.read))!;
      expect(m.commitments.single.endDay, end);
      expect(m.txs.where((x) => x.commitmentId != null).length, 1);
      expect(loanView(m, m.commitments.single, store.today).monthsLeft, 35);
    });
  }

  test('nothing is added during onboarding or in demo data', () async {
    await emi();
    await s.setSalary(4500000);
    clock = DateTime(2027, 1, 6);
    await s.set('onboarded', null);
    expect(await s.catchUp(), isEmpty);
    await s.set('onboarded', true);
    await s.set('demoVersion', 3);
    expect(await s.catchUp(), isEmpty);
  });
}
