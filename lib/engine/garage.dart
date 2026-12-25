import '../core/db/db.dart';
import '../core/db/seed.dart';
import 'cycle.dart';
import 'day.dart';
import 'emi.dart';
import 'ledger.dart';

class LoanView {
  LoanView({
    required this.commitment,
    required this.outstanding,
    required this.paidCount,
    required this.monthsLeft,
    required this.finalDay,
    required this.interestPaid,
    required this.interestToCome,
    required this.owned,
    required this.schedule,
    required this.nextDue,
  });

  final Commitment commitment;

  /// Null when only the EMI and end date are known.
  final int? outstanding;
  final int paidCount;
  final int monthsLeft;
  final Day? finalDay;
  final int? interestPaid;
  final int? interestToCome;

  /// Share of the thing that is mine, 0..1.
  final double owned;
  final List<Instalment>? schedule;
  final Day? nextDue;

  bool get hasSplit => outstanding != null;
}

/// Is the instalment of [d] paid? A monthly one belongs to its month, so
/// moving the due day later does not ask for the same month twice.
bool duePaid(Commitment c, Iterable<CommitmentPayment> payments, Day d) => payments.any((p) {
  if (p.extra || p.commitmentId != c.id) return false;
  final at = Day(p.dueDay);
  return at == d || (at.year == d.year && (at.month == d.month || c.dueRule.startsWith('yearly')));
});

/// Outstanding today: the last corrected balance minus principal paid since.
int? outstandingNow(Commitment c, List<CommitmentPayment> payments) {
  if (c.outstandingPaise == null || c.rateBp == null) return null;
  var left = c.outstandingPaise!;
  for (final p in payments) {
    if (p.commitmentId == c.id && p.dueDay > (c.outstandingDay ?? c.startDay)) left -= p.principalPaise ?? 0;
  }
  return left < 0 ? 0 : left;
}

/// Splits one EMI against the current balance.
({int principal, int interest})? splitEmi(Commitment c, List<CommitmentPayment> payments, int amount) {
  final left = outstandingNow(c, payments);
  if (left == null) return null;
  final interest = monthInterest(left, c.rateBp!);
  final i = interest > amount ? amount : interest;
  final p = amount - i;
  return p > left ? (principal: left, interest: amount - left) : (principal: p, interest: i);
}

LoanView loanView(Ledger l, Commitment c, Day today) {
  final mine = [for (final p in l.payments) if (p.commitmentId == c.id) p];
  final regular = mine.where((p) => !p.extra).toList();
  final paidDays = {for (final p in regular) p.dueDay};
  final horizon = Day(c.endDay ?? today.plus(366 * 40));
  final from = Day(c.outstandingDay != null && c.outstandingDay! + 1 > c.startDay ? c.outstandingDay! + 1 : c.startDay);
  Day? next;
  for (final d in dueDays(c.dueRule, from, horizon)) {
    if (!duePaid(c, regular, d)) {
      next = d;
      break;
    }
  }
  final left = outstandingNow(c, l.payments);
  if (left != null) {
    final s = next == null || left == 0
        ? <Instalment>[]
        : schedule(outstanding: left, rateBp: c.rateBp!, emi: c.amountPaise, firstDue: next, dueDom: int.tryParse(c.dueRule.split(':').last));
    final total = c.principalPaise ?? c.outstandingPaise!;
    return LoanView(
      commitment: c,
      outstanding: left,
      paidCount: regular.length,
      monthsLeft: s?.length ?? 0,
      finalDay: s == null || s.isEmpty ? null : s.last.due,
      interestPaid: mine.fold<int>(0, (a, p) => a + (p.interestPaise ?? 0)),
      interestToCome: s == null ? null : totalInterest(s),
      owned: total <= 0 ? 1 : ((total - left) / total).clamp(0.0, 1.0),
      schedule: s,
      nextDue: next,
    );
  }
  // Only EMI, months and end date are known: count months, never guess a split.
  final all = c.endDay == null ? <Day>[] : dueDays(c.dueRule, Day(c.startDay), Day(c.endDay!));
  final remaining = all.where((d) => !duePaid(c, regular, d) && (d >= today || paidDays.any((p) => p < d))).length;
  final done = all.length - remaining;
  return LoanView(
    commitment: c,
    outstanding: null,
    paidCount: regular.length,
    monthsLeft: remaining,
    finalDay: all.isEmpty ? null : all.last,
    interestPaid: null,
    interestToCome: null,
    owned: all.isEmpty ? 0 : done / all.length,
    schedule: null,
    nextDue: next,
  );
}

/// Months and interest saved by paying extra. Null if not computable.
({int months, int interest})? whatIf(LoanView v, {int extraNow = 0, int extraMonthly = 0}) {
  final c = v.commitment;
  if (v.outstanding == null || v.schedule == null || v.schedule!.isEmpty) return null;
  final s = schedule(
    outstanding: v.outstanding!,
    rateBp: c.rateBp!,
    emi: c.amountPaise,
    firstDue: v.nextDue!,
    extraNow: extraNow,
    extraMonthly: extraMonthly,
  );
  if (s == null) return null;
  return (months: v.schedule!.length - s.length, interest: totalInterest(v.schedule!) - totalInterest(s));
}

class VehicleCost {
  const VehicleCost(this.parts, this.months, this.km);

  /// EMI, Fuel, Service & more, Parking & tolls.
  final Map<String, int> parts;
  final int months;
  final int? km;

  int get total => parts.values.fold(0, (a, b) => a + b);
  int get perMonth => months == 0 ? 0 : total ~/ months;

  /// Paise per kilometre, only with odometer readings.
  int? get perKm => km == null || km! <= 0 ? null : total ~/ km!;
}

final _road = RegExp(r'park|toll|fastag', caseSensitive: false);
final _cover = RegExp(r'insur', caseSensitive: false);

VehicleCost vehicleCost(Ledger l, Commitment c, Day today) {
  final km = [for (final o in l.odometer) if (o.commitmentId == null || o.commitmentId == c.id) o]
    ..sort((a, b) => a.day.compareTo(b.day));
  // With two readings, cost and distance cover the same days.
  final ranged = km.length >= 2 && km.last.km > km.first.km;
  final from = ranged ? km.first.day : 0;
  final to = ranged ? km.last.day : today;
  final parts = {'EMI': 0, 'Fuel': 0, 'Service': 0, 'Insurance': 0, 'Parking & tolls': 0};
  var first = to;
  for (final t in l.between(from, to)) {
    if (t.effect == 0) continue;
    final text = '${l.merchantName(t)} ${t.note}';
    if (t.commitmentId != null && t.commitmentId != c.id) continue;
    l.shares(t).forEach((cat, v) {
      final key = t.commitmentId == c.id
          ? 'EMI'
          : cat == Cat.fuel
          ? 'Fuel'
          : (cat == Cat.vehicle || cat == Cat.travel) && _road.hasMatch(text)
          ? 'Parking & tolls'
          : cat == Cat.vehicle && _cover.hasMatch(text)
          ? 'Insurance'
          : cat == Cat.vehicle
          ? 'Service'
          : null;
      if (key == null) return;
      parts[key] = parts[key]! + v;
      if (t.day < first) first = t.day;
    });
  }
  final days = to - first + 1;
  return VehicleCost(parts, days <= 0 ? 0 : (days + 15) ~/ 30 == 0 ? 1 : (days + 15) ~/ 30, ranged ? km.last.km - km.first.km : null);
}
