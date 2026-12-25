import 'day.dart';
import 'ledger.dart';

/// One day, small enough to stand on an island.
class DayFact {
  const DayFact(this.day, this.spent, this.count, this.eaters);

  final Day day;

  /// Spending less returns; may be below zero.
  final int spent;

  /// Every entry of the day, income too.
  final int count;

  /// Categories that ate, hungriest first.
  final List<int> eaters;

  bool get quiet => spent == 0 && eaters.isEmpty;
}

Map<int, DayFact> daysOf(Ledger l, int from, int to) {
  final spent = <int, int>{}, count = <int, int>{}, by = <int, Map<int, int>>{};
  for (final t in l.between(from, to)) {
    count[t.day] = (count[t.day] ?? 0) + 1;
    l.shares(t).forEach((cat, v) {
      spent[t.day] = (spent[t.day] ?? 0) + v;
      if (cat != null) (by[t.day] ??= {})[cat] = (by[t.day]![cat] ?? 0) + v;
    });
  }
  return {
    for (var d = from; d <= to; d++)
      d: DayFact(Day(d), spent[d] ?? 0, count[d] ?? 0, [
        for (final e in (by[d] ?? const <int, int>{}).entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value))) e.key,
      ]),
  };
}

({Day from, Day to}) weekOf(Day d) => (from: d.monday, to: d.monday.plus(6));

/// Calendar months here, because this is about days and not about salary.
({Day from, Day to}) monthOf(Day d) => (from: Day.of(d.year, d.month, 1), to: Day.of(d.year, d.month, Day.daysIn(d.year, d.month)));
