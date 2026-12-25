import '../core/db/db.dart';
import '../core/db/seed.dart';
import 'cycle.dart';
import 'day.dart';
import 'geo.dart';
import 'insights.dart';
import 'ledger.dart';

/// Nights tucked in. A missed day only pauses it.
int streak(Ledger l) => l.reviews.length;

/// Something from this very date, once there are two months to look back on.
({String when, Tx tx})? memoryOf(Ledger l, Day today) {
  final first = firstDay(l);
  if (first == null || first > today - 60) return null;
  for (final (months, words) in const [(12, 'A year ago today'), (6, 'Six months ago today'), (3, 'Three months ago today'), (2, 'Two months ago today'), (1, 'A month ago today')]) {
    final d = Day.monthDay(today.year, today.month - months, today.dayOfMonth);
    if (d.dayOfMonth != today.dayOfMonth) continue;
    Tx? best;
    for (final t in l.between(d, d)) {
      if (t.type != 'expense' || t.commitmentId != null || l.merchantName(t).isEmpty) continue;
      if (best == null || t.amountPaise > best.amountPaise) best = t;
    }
    if (best != null) return (when: words, tx: best);
  }
  return null;
}

/// Districts and other states where something was paid, first visit first.
List<({String name, Day day})> stampsOf(Ledger l, GeoMap g) {
  final out = <String, Day>{};
  for (final t in l.txs.reversed) {
    final p = l.places[t.placeId];
    if (p == null || t.type != 'expense') continue;
    final (state, district) = g.at(p.lat, p.lng);
    if ((district ?? state)?.name case final n?) out.putIfAbsent(n, () => t.day);
  }
  return [for (final e in out.entries) (name: e.key, day: e.value)];
}

/// Everything ever eaten by one creature, refunds taken off.
int lifetime(Ledger l, int category) => l.byCategory(l.txs)[category] ?? 0;

/// What the Monthly Movie tells, for one finished cycle.
class Movie {
  const Movie({required this.cycle, required this.total, required this.top, required this.days, required this.free, required this.biggest, required this.districts, required this.income, required this.saved, required this.nights});

  final Cycle cycle;
  final int total;
  final List<({Category category, int paise})> top;

  /// Spending on each day of the cycle.
  final List<int> days;
  final int free;
  final Tx? biggest;

  /// Spending per Kerala district.
  final Map<String, int> districts;
  final int income;
  final int saved;

  /// Nights tucked in.
  final int nights;

  ({String name, int paise})? get hottest {
    ({String name, int paise})? best;
    districts.forEach((k, v) => v > (best?.paise ?? 0) ? best = (name: k, paise: v) : null);
    return best;
  }
}

Movie? movieOf(Ledger l, Cycle c, GeoMap? g) {
  // Money put aside was not spent, so it gets its own line.
  final all = l.inCycle(c).toList(), txs = [for (final t in all) if (t.effect != 0 && t.categoryId != Cat.savings) t];
  if (txs.length < 5) return null;
  final by = l.byCategory(txs);
  final top = [
    for (final e in by.entries)
      if (l.category(e.key) case final k? when e.value > 0) (category: k, paise: e.value),
  ]..sort((a, b) => b.paise.compareTo(a.paise));
  if (top.isEmpty) return null;
  final days = List.filled(c.length, 0);
  for (final t in txs) {
    days[t.day - c.start] += t.effect * t.amountPaise;
  }
  Tx? biggest;
  for (final t in txs) {
    if (t.type == 'expense' && t.commitmentId == null && t.amountPaise > (biggest?.amountPaise ?? 0)) biggest = t;
  }
  final m = mapTotals(l, txs);
  return Movie(
    cycle: c,
    total: l.spent(txs),
    top: top.take(3).toList(),
    days: days,
    free: [for (var d = c.start; d <= c.end; d = d.plus(1)) d].where((d) => !txs.any((t) => t.day == d)).length,
    biggest: biggest,
    districts: g == null ? const {} : gather(l, m.places, (p) => g.at(p.lat, p.lng).$2?.name),
    income: all.fold(0, (s, t) => t.type == 'income' ? s + t.amountPaise : s),
    saved: l.byCategory(all)[Cat.savings] ?? 0,
    nights: l.reviews.where(c.holds).length,
  );
}
