import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/engine/cycle.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/emi.dart';
import 'package:chillara/engine/garage.dart';
import 'package:chillara/engine/flow.dart';
import 'package:chillara/engine/insights.dart';
import 'package:chillara/engine/ledger.dart';
import 'package:chillara/engine/safe.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
const ist = 330;

Tx tx(Day d, int rupees, {String type = 'expense', int? cat = Cat.food, int hour = 12, int? commitment, int? merchant, String note = '', String status = 'done', int? deleted, int paise = 0}) {
  final at = (d * 1440 + hour * 60 - ist) * 60000;
  return Tx(id: ++_id, amountPaise: rupees * 100 + paise, direction: type == 'expense' ? 'out' : 'in', type: type, categoryId: type == 'income' ? null : cat,
      merchantId: merchant, occurredAt: at, tzOffset: ist, source: 'manual', commitmentId: commitment, note: note, status: status, createdAt: at, updatedAt: at, deletedAt: deleted);
}

Commitment emi({int id = 1, int rupees = 5000, String rule = 'monthly:5', Day? start, int? end, int? principal, int? rate, int? out, String model = 'scooter'}) => Commitment(
    id: id, kind: 'emi', name: 'Bike', amountPaise: rupees * 100, dueRule: rule, startDay: start ?? Day.of(2026, 1, 1), endDay: end, principalPaise: principal,
    rateBp: rate, outstandingPaise: out, model: model, active: true);

void main() {
  group('day', () {
    test('round trip, weekday, monday', () {
      expect(Day.of(1970, 1, 1), 0);
      expect(Day.of(2026, 12, 24).weekday, DateTime(2026, 12, 24).weekday);
      expect(Day.of(2026, 12, 24).monday.date, DateTime.utc(2026, 12, 21));
    });
    test('late evening in India belongs to that day', () {
      final t = tx(Day.of(2026, 3, 9), 10, hour: 23);
      expect(t.day, Day.of(2026, 3, 9));
      expect(t.minute, 23 * 60);
      final early = tx(Day.of(2026, 3, 9), 10, hour: 0);
      expect(early.day, Day.of(2026, 3, 9));
    });
  });

  group('cycle', () {
    test('payday 31 clamps to short months', () {
      expect(cycleOf(Day.of(2026, 2, 27), 31), Cycle(Day.of(2026, 1, 31), Day.of(2026, 2, 27)));
      expect(cycleOf(Day.of(2026, 2, 28), 31), Cycle(Day.of(2026, 2, 28), Day.of(2026, 3, 30)));
      expect(cycleOf(Day.of(2026, 4, 30), 31), Cycle(Day.of(2026, 4, 30), Day.of(2026, 5, 30)));
    });
    test('leap year February', () {
      expect(cycleOf(Day.of(2028, 2, 29), 31), Cycle(Day.of(2028, 2, 29), Day.of(2028, 3, 30)));
      expect(cycleOf(Day.of(2028, 2, 28), 30), Cycle(Day.of(2028, 1, 30), Day.of(2028, 2, 28)));
    });
    test('cycles tile the calendar with no gap or overlap', () {
      for (final payday in [1, 5, 28, 29, 30, 31]) {
        var c = cycleOf(Day.of(2027, 1, 15), payday);
        for (var i = 0; i < 30; i++) {
          final n = nextCycle(c, payday);
          expect(n.start, c.end + 1, reason: 'payday $payday');
          expect(previousCycle(n, payday), c);
          for (var d = c.start; d <= c.end; d = d.plus(1)) {
            expect(cycleOf(d, payday), c);
          }
          c = n;
        }
      }
    });
    test('due days', () {
      expect(dueDays('monthly:31', Day.of(2026, 1, 1), Day.of(2026, 3, 31)), [Day.of(2026, 1, 31), Day.of(2026, 2, 28), Day.of(2026, 3, 31)]);
      expect(dueDays('yearly:2-29', Day.of(2027, 1, 1), Day.of(2028, 12, 31)), [Day.of(2027, 2, 28), Day.of(2028, 2, 29)]);
    });
  });

  group('safe to spend', () {
    final s = {'payday': '1', 'salaryPaise': '3000000'};
    test('worked example', () {
      // April 2026, 30 days. 30,000 in, 5,000 EMI due, 3,000 savings, 2,000 spent before today.
      final l = Ledger(
        settings: {...s, 'savingsPaise': '300000'},
        commitments: [emi(rule: 'monthly:25')],
        txs: [tx(Day.of(2026, 4, 1), 30000, type: 'income'), tx(Day.of(2026, 4, 5), 2000), tx(Day.of(2026, 4, 11), 100)],
      );
      final r = safeToSpend(l, Day.of(2026, 4, 11));
      // (30000-5000-3000-2100 + 100) / 20 days = 1000, minus 100 already spent today
      expect(r.spendable, 1990000);
      expect(r.daysLeft, 20);
      expect(r.safe, 90000);
      expect(r.estimated, false);
    });
    test('a paid EMI moves from left to spent and changes nothing else', () {
      final d = Day.of(2026, 4, 25);
      final base = [tx(Day.of(2026, 4, 1), 30000, type: 'income')];
      final before = safeToSpend(Ledger(settings: s, commitments: [emi(rule: 'monthly:25')], txs: base), d);
      final pay = tx(d, 5000, cat: Cat.vehicle, commitment: 1);
      final after = safeToSpend(
        Ledger(settings: s, commitments: [emi(rule: 'monthly:25')], txs: [...base, pay], payments: [CommitmentPayment(id: 1, commitmentId: 1, transactionId: pay.id, amountPaise: 500000, dueDay: d, extra: false)]),
        d,
      );
      expect(after.commitmentsLeft, 0);
      expect(after.safe, before.safe);
    });
    test('late salary uses the expected amount and says so', () {
      final l = Ledger(settings: s, txs: [tx(Day.of(2026, 4, 2), 50, type: 'income')]);
      final r = safeToSpend(l, Day.of(2026, 4, 3));
      expect(r.estimated, true);
      expect(r.available, 3005000);
    });
    test('two salaries in one cycle both count', () {
      final l = Ledger(settings: s, txs: [tx(Day.of(2026, 4, 1), 30000, type: 'income'), tx(Day.of(2026, 4, 30), 30000, type: 'income')]);
      expect(safeToSpend(l, Day.of(2026, 4, 30)).available, 6000000);
    });
    test('below zero shows zero with the shortfall kept', () {
      final l = Ledger(settings: s, txs: [tx(Day.of(2026, 4, 1), 30000, type: 'income'), tx(Day.of(2026, 4, 29), 31000)]);
      final r = safeToSpend(l, Day.of(2026, 4, 30));
      expect(r.safe, 0);
      expect(r.shortfall, 100000);
      expect(r.restDay, true);
    });
    test('money moved to savings is not reserved twice', () {
      final l0 = Ledger(settings: {...s, 'savingsPaise': '500000'}, txs: [tx(Day.of(2026, 4, 1), 30000, type: 'income')]);
      final l1 = Ledger(settings: {...s, 'savingsPaise': '500000'}, txs: [tx(Day.of(2026, 4, 1), 30000, type: 'income'), tx(Day.of(2026, 4, 2), 2000, cat: Cat.savings)]);
      expect(safeToSpend(l1, Day.of(2026, 4, 2)).safe, safeToSpend(l0, Day.of(2026, 4, 2)).safe);
    });
    test('refunds, transfers and deleted rows', () {
      final d = Day.of(2026, 4, 2);
      final l = Ledger(settings: s, txs: [tx(d, 500), tx(d, 200, type: 'refund'), tx(d, 900, type: 'transfer'), tx(d, 700, deleted: 1)]);
      expect(l.spent(l.txs), 30000);
      expect(l.byCategory(l.txs), {Cat.food: 30000});
    });
  });

  test('splits always add up to the transaction', () {
    final t = tx(Day.of(2026, 4, 2), 100);
    final l = Ledger(txs: [t], splits: [SplitItem(id: 1, transactionId: t.id, categoryId: Cat.tea, amountPaise: 3333), SplitItem(id: 2, transactionId: t.id, categoryId: Cat.fuel, amountPaise: 3333)]);
    expect(l.shares(t), {Cat.tea: 3333, Cat.fuel: 3333, Cat.food: 3334});
  });

  group('EMI', () {
    test('hand-checked schedule: 10,000 at 12% with EMI 3,400', () {
      // Month 1: interest 100.00, principal 3300.00, left 6700.00
      // Month 2: interest  67.00, principal 3333.00, left 3367.00
      // Month 3: interest  33.67, principal 3367.00: the last instalment
      //          is 3400.67, taking the 0.67 remainder with it.
      final s = schedule(outstanding: 1000000, rateBp: 1200, emi: 340000, firstDue: Day.of(2026, 1, 31))!;
      expect([for (final i in s) i.interest], [10000, 6700, 3367]);
      expect([for (final i in s) i.principal], [330000, 333300, 336700]);
      expect(s.last.amount, 340067);
      expect(s.last.left, 0);
      expect([for (final i in s) i.due.dayOfMonth], [31, 28, 31]);
    });
    test('principal parts always add up to the loan', () {
      for (final rate in [0, 899, 975, 1450, 2400]) {
        final e = suggestEmi(8500000, rate, 36);
        final s = schedule(outstanding: 8500000, rateBp: rate, emi: e, firstDue: Day.of(2026, 1, 5))!;
        expect(s.fold(0, (a, i) => a + i.principal), 8500000);
        expect(s.every((i) => i.amount == i.principal + i.interest), true);
        expect(s.length, 36, reason: 'rate $rate');
      }
    });
    test('an EMI below the interest never ends', () {
      expect(schedule(outstanding: 1000000, rateBp: 1200, emi: 10000, firstDue: Day.of(2026, 1, 1)), null);
    });
    test('extra payment saves months and interest', () {
      final c = emi(rupees: 3000, principal: 8500000, rate: 1000, out: 8500000);
      final v = loanView(Ledger(commitments: [c]), c, Day.of(2026, 1, 2));
      final w = whatIf(v, extraNow: 1000000)!;
      expect(w.months, greaterThan(0));
      expect(w.interest, greaterThan(0));
      expect(whatIf(v)!, (months: 0, interest: 0));
    });
    test('payments reduce the balance; a correction resets it', () {
      final c = emi(rupees: 3400, principal: 1000000, rate: 1200, out: 1000000);
      final s1 = splitEmi(c, [], 340000)!;
      expect(s1, (principal: 330000, interest: 10000));
      final p = CommitmentPayment(id: 1, commitmentId: 1, amountPaise: 340000, principalPaise: 330000, interestPaise: 10000, dueDay: Day.of(2026, 1, 5), extra: false);
      final v = loanView(Ledger(commitments: [c], payments: [p]), c, Day.of(2026, 1, 6));
      expect(v.outstanding, 670000);
      expect(v.owned, closeTo(.33, .001));
      expect(v.nextDue, Day.of(2026, 2, 5));
    });
    test('loan with only EMI and end date hides the split', () {
      final c = emi(end: Day.of(2026, 12, 31));
      final v = loanView(Ledger(commitments: [c]), c, Day.of(2026, 7, 1));
      expect(v.hasSplit, false);
      expect(v.interestPaid, null);
      expect(v.monthsLeft, 6);
      expect(v.owned, .5);
    });
  });

  group('insights', () {
    final today = Day.of(2026, 6, 10); // Wednesday
    test('no normal week before 3 complete weeks', () {
      Ledger weeks(int n) => Ledger(txs: [for (var i = 1; i <= n; i++) tx(today.monday.plus(-7 * i), 100 * i)]);
      expect(normalWeek(weeks(2), today), null);
      expect(normalWeek(weeks(3), today), 20000);
      expect(normalWeek(weeks(12), today), 45000);
    });
    test('unusual needs 8 earlier payments and a real jump', () {
      List<Tx> base(int n) => [for (var i = 0; i < n; i++) tx(today.plus(-20 + i), 100 + (i % 3) * 10)];
      final big = tx(today, 400), mild = tx(today, 125);
      expect(isUnusual(Ledger(txs: [...base(7), big]), big), false);
      expect(isUnusual(Ledger(txs: [...base(8), big]), big), true);
      expect(isUnusual(Ledger(txs: [...base(8), mild]), mild), false);
    });
    test('mood thresholds', () {
      expect(moodOf(49, 100), Mood.playful);
      expect(moodOf(50, 100), Mood.happy);
      expect(moodOf(85, 100), Mood.full);
      expect(moodOf(100, 100), Mood.full);
      expect(moodOf(101, 100), Mood.sleepy);
    });
    test('river adds up to income to the paisa', () {
      final c = cycleOf(today, 1);
      for (final income in [30000, 1000]) {
        final l = Ledger(txs: [
          tx(Day.of(2026, 6, 1), income, type: 'income', paise: 37), tx(today, 1234, paise: 56), tx(today, 5000, commitment: 1), tx(today, 700, cat: Cat.savings),
          tx(today, 99, cat: null, status: 'ask'), tx(today, 34, type: 'refund', paise: 1),
        ], settings: {'payday': '1'});
        final r = salaryRiver(l, c);
        // Every split, all the way down, adds up to the stream above it.
        void check(Stream s) {
          if (s.kids.isNotEmpty) expect(s.kids.fold(0, (a, k) => a + k.paise), s.paise, reason: s.label);
          if (s.parts.isNotEmpty) expect(s.parts.fold(0, (a, p) => a + p.$2), s.paise, reason: s.label);
          s.kids.forEach(check);
        }

        expect(r.source.paise, r.income + r.untracked);
        check(r.source);
        expect(r.untracked > 0, income == 1000);
      }
    });
    test('likely puts the usual thing for this hour first', () {
      final cats = [for (final (i, n) in [(Cat.food, 'Food'), (Cat.tea, 'Tea'), (Cat.fuel, 'Fuel')]) Category(id: i, name: n, creatureId: '', creatureName: '', planPaise: 0, colour: 0, sort: i, adopted: true, custom: false)];
      final l = Ledger(categories: cats, txs: [for (var i = 1; i < 10; i++) ...[tx(today.plus(-i), 20, cat: Cat.tea, hour: 16), tx(today.plus(-i), 150, cat: Cat.food, hour: 13)]]);
      expect(likely(l, today, 16 * 60).first.id, Cat.tea);
      expect(likely(l, today, 13 * 60).first.id, Cat.food);
    });
    test('personality needs data and follows it', () {
      expect(personality(Ledger(txs: [tx(today, 1, hour: 22)]), Cat.food), null);
      expect(personality(Ledger(txs: [for (var i = 0; i < 8; i++) tx(today.plus(-i), 100, hour: 22)]), Cat.food), 'Night owl');
    });
    test('vehicle cost per km covers the same days', () {
      final c = emi();
      final l = Ledger(commitments: [c], txs: [tx(today.plus(-40), 999, cat: Cat.fuel), tx(today.plus(-20), 500, cat: Cat.fuel), tx(today.plus(-5), 5000, cat: Cat.vehicle, commitment: 1), tx(today.plus(-4), 100, cat: Cat.vehicle, note: 'Parking')],
          odometer: [OdometerData(id: 1, day: today.plus(-30), km: 1000), OdometerData(id: 2, day: today, km: 1560)]);
      final v = vehicleCost(l, c, today);
      expect(v.parts, {'EMI': 500000, 'Fuel': 50000, 'Service': 0, 'Insurance': 0, 'Parking & tolls': 10000});
      expect(v.perKm, 1000);
    });
  });
}
