import 'package:chillara/core/backup.dart';
import 'package:chillara/core/capture.dart';
import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/buy.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/days.dart';
import 'package:chillara/engine/diary.dart';
import 'package:chillara/engine/friends.dart';
import 'package:chillara/engine/insights.dart';
import 'package:chillara/engine/safe.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Store s;
  var clock = DateTime(2026, 6, 10, 18, 30);
  setUp(() {
    clock = DateTime(2026, 6, 10, 18, 30);
    s = Store(AppDb(NativeDatabase.memory()), clock: () => clock);
  });
  tearDown(() => s.db.close());

  group('friends', () {
    late int dinner;
    setUp(() async {
      dinner = (await s.add(const Draft(paise: 90000, categoryId: Cat.food, merchant: 'Grill Town')))!;
      await s.lend(dinner, {'Rahul': 30000, 'Anu': 30000});
    });

    test('shares never exceed the bill and odd paise stay with me', () async {
      expect(() => s.lend(dinner, {'Rahul': 90001}), throwsArgumentError);
      expect(() => s.lend(dinner, {'': 100}), throwsArgumentError);
      expect(equalShare(10000, 2), 3333);
      expect(equalShare(10000, 0), 0);
    });

    test('money back lowers spending and is not income', () async {
      var l = await s.read();
      final rahul = boatsOf(l).firstWhere((b) => b.friend == 'Rahul');
      final id = await s.repay('Rahul', rahul.ids, 10000);
      l = await s.read();
      expect(l.spent(l.txs), 80000);
      expect(l.byCategory(l.txs), {Cat.food: 80000});
      expect(incomeIn(l, l.cycle(s.today)), 0);
      expect(boatsOf(l).firstWhere((b) => b.friend == 'Rahul').left, 20000);
      await s.repay('Rahul', rahul.ids, 20000);
      expect(boatsOf(await s.read()).map((b) => b.friend), ['Anu']);
      // Deleting an entry brings that part back; restoring settles it again.
      await s.remove(id);
      expect(boatsOf(await s.read()).firstWhere((b) => b.friend == 'Rahul').left, 10000);
      await s.restore(id);
      expect(boatsOf(await s.read()), hasLength(1));
      await s.edit(id, const TransactionsCompanion(amountPaise: Value(4000)));
      expect(boatsOf(await s.read()).firstWhere((b) => b.friend == 'Rahul').left, 6000);
      expect(() => s.repay('Rahul', rahul.ids, 6001), throwsArgumentError);
    });

    test('one payment for two bills gives each creature its share', () async {
      clock = clock.add(const Duration(hours: 1));
      final cab = (await s.add(const Draft(paise: 20000, categoryId: Cat.travel)))!;
      await s.lend(cab, {'rahul': 10000});
      var l = await s.read();
      final b = boatsOf(l).firstWhere((b) => b.friend == 'Rahul');
      expect((b.left, b.shares.length), (40000, 2), reason: 'same friend, any spelling of capitals');
      final id = await s.repay('Rahul', b.ids, 40000);
      l = await s.read();
      expect(l.byCategory(l.txs), {Cat.food: 60000, Cat.travel: 10000});
      await s.unpay(id, wasHere: false);
      l = await s.read();
      expect(l.spent(l.txs), 110000);
      expect(boatsOf(l).firstWhere((b) => b.friend == 'Rahul').left, 40000);
    });

    test('a captured credit is suggested, linked and can be taken back', () async {
      clock = clock.add(const Duration(days: 1));
      await s.capture(credit(1, clock, 'ANIL K'));
      var l = await s.read();
      final b = boatsOf(l).firstWhere((b) => b.friend == 'Anu'), t = arrivedFor(l, b, s.today)!;
      await s.repay('Anu', b.ids, 30000, txId: t.id);
      l = await s.read();
      expect(l.txs, hasLength(2), reason: 'no second entry');
      expect(l.spent(l.txs), 60000);
      expect(arrivedFor(l, boatsOf(l).single, s.today), isNull, reason: 'one credit settles one friend');
      await s.unpay(t.id, wasHere: true);
      l = await s.read();
      expect((l.spent(l.txs), boatsOf(l).length), (90000, 2));
      expect(l.txs.firstWhere((x) => x.id == t.id).type, 'income');
    });

    test('marked by hand first, then the bank message: counted once', () async {
      await s.repay('Anu', boatsOf(await s.read()).firstWhere((b) => b.friend == 'Anu').ids, 30000);
      await s.capture(credit(2, clock.add(const Duration(minutes: 2)), 'ANJALI M'));
      final l = await s.read();
      expect(l.txs, hasLength(2));
      expect(l.spent(l.txs), 60000);
    });

    test('deleting or undoing the bill takes the boats away', () async {
      await s.remove(dinner);
      expect(boatsOf(await s.read()), isEmpty);
      await s.restore(dinner);
      expect(boatsOf(await s.read()), hasLength(2));
      final anu = boatsOf(await s.read()).firstWhere((b) => b.friend == 'Anu').ids;
      await s.letGo(anu);
      expect(boatsOf(await s.read()), hasLength(1));
      expect((await s.read()).let((l) => l.spent(l.txs)), 90000);
      await s.letGo(anu, back: true);
      expect(boatsOf(await s.read()), hasLength(2));
      await s.undo(dinner);
      expect((await s.read()).debts, isEmpty);
    });

    test('friends travel in the backup', () async {
      final file = await makeBackup(s.db, 'secret1');
      final other = AppDb(NativeDatabase.memory());
      addTearDown(other.close);
      await restoreBackup(other, file, 'secret1');
      expect(boatsOf(await Store(other, clock: () => clock).read()), hasLength(2));
    });
  });

  test('data from the first version is kept when the tables are added', () async {
    final raw = NativeDatabase.memory(setup: (db) {
      // The first version: everything except the two new tables.
      db.execute('CREATE TABLE settings (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)');
      db.execute("INSERT INTO settings VALUES ('name', 'Naveen')");
      db.execute('PRAGMA user_version = 1');
    });
    final db = AppDb(raw);
    addTearDown(db.close);
    expect(await Store(db).get('name'), 'Naveen');
    expect(await db.select(db.debts).get(), isEmpty);
    expect(await db.select(db.debtPayments).get(), isEmpty);
  });

  test('the buy check shows exactly what tomorrow will say', () async {
    await s.set('salaryPaise', 4500000);
    await s.set('savingsPaise', 500000);
    await s.add(const Draft(paise: 12345, categoryId: Cat.food));
    final b = buyCheck(await s.read(), s.today, 299900);
    Future<int> tomorrow() async => safeToSpend(await s.read(), s.today.plus(1)).today;
    expect(b.before, await tomorrow());
    await s.add(const Draft(paise: 299900, categoryId: Cat.shopping));
    expect(b.after, await tomorrow());
    expect(b.short, 0);
    expect(b.savingDays, 18, reason: '2,999 of 5,000 in 30 days is 17.99 days');
    final big = buyCheck(await s.read(), s.today, 9000000);
    expect(big.short, 9000000 - big.freeBefore);
    expect(big.after, 0);
  });

  test('the last day of a cycle has no days to share', () async {
    clock = DateTime(2026, 6, 30, 12);
    await s.set('salaryPaise', 100000);
    final b = buyCheck(await s.read(), s.today, 4000);
    expect((b.days, b.after, b.freeAfter), (0, 0, 96000));
  });

  test('islands add up to the timeline', () async {
    clock = DateTime(2026, 6, 10, 23, 59);
    await fillDemo(s);
    final l = await s.read(), m = monthOf(Day.of(2026, 5, 15));
    final days = daysOf(l, m.from, m.to);
    expect(days, hasLength(31));
    expect(days.values.fold(0, (a, d) => a + d.spent), l.spent(l.between(m.from, m.to)));
    expect(weekOf(Day.of(2026, 6, 10)), (from: Day.of(2026, 6, 8), to: Day.of(2026, 6, 14)));
  });

  test('the diary writes only what happened', () async {
    Future<void> tea(int day, int hour, int paise, [String shop = 'Raju Tea Stall']) =>
        s.add(Draft(paise: paise, categoryId: Cat.tea, merchant: shop, at: DateTime(2026, 6, day, hour)));
    // Week of 1 June: four visits, all evening, all the same amount.
    for (final d in [1, 2, 3, 4]) {
      await tea(d, 18, 1500);
    }
    final l = await s.read(), c = l.category(Cat.tea)!, monday = Day.of(2026, 6, 1);
    final line = diaryLine(l, c, monday);
    expect(line.fed, true);
    expect(['₹15 every time. I like routine.', 'Raju Tea Stall, 4 times. They know me now.', '4 visits, mostly after 5 pm.'], contains(line.text));
    expect(diaryLine(l, c, monday).text, line.text, reason: 'the same week reads the same');
    expect(diaryLine(l, l.category(Cat.food)!, monday).fed, false);
    expect(lastWeek(l, s.today), monday);
    expect(diaryWeeks(l, s.today), [monday]);
    expect(lastWeek(l, Day.of(2026, 6, 3)), isNull, reason: 'the week is not over');
  });

  test('every figure in every diary line of the demo is real', () async {
    await fillDemo(s);
    final l = await s.read();
    var lines = 0;
    for (final m in diaryWeeks(l, s.today)) {
      for (final x in diaryPage(l, m)) {
        lines++;
        expect(x.text.length, lessThan(75), reason: x.text);
        if (x.fed) continue;
        expect(l.between(m, m.plus(6)).any((t) => t.type == 'expense' && (l.shares(t)[x.category.id] ?? 0) > 0), false);
      }
    }
    expect(lines, greaterThan(100));
    expect(firstDay(l), isNotNull);
  });
}

Captured credit(int n, DateTime at, String who) => Captured({
  'id': 'c$n', 'paise': 30000, 'out': false, 'kind': 'PAYMENT', 'payee': who, 'ref': '77$n', 'account': '', 'bank': 'SBI',
  'at': at.millisecondsSinceEpoch, 'sms': true, 'online': false,
});

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
