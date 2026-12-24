import '../core/db/db.dart';
import '../core/money/money.dart';
import 'day.dart';
import 'insights.dart';
import 'ledger.dart';

const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String hourName(int h) => '${h % 12 == 0 ? 12 : h % 12} ${h < 12 ? 'am' : 'pm'}';

/// Small true sentences from the last 90 days. Each is left out when the data
/// is too thin or there is a tie.
List<String> facts(Ledger l, Day today) {
  final txs = [for (final t in l.between(today - 89, today)) if (t.type == 'expense' && t.commitmentId == null) t];
  if (txs.length < 8) return const [];
  final out = <String>[];

  T? winner<T>(Map<T, int> m, {double by = 1.2}) {
    final e = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    if (e.isEmpty || e.first.value <= 0) return null;
    if (e.length > 1 && e.first.value < e[1].value * by) return null;
    return e.first.key;
  }

  final visits = <int, int>{}, spend = <int, int>{}, days = <int, int>{}, perDay = <int, int>{};
  for (final t in txs) {
    if (t.merchantId case final m?) {
      visits[m] = (visits[m] ?? 0) + 1;
      spend[m] = (spend[m] ?? 0) + t.amountPaise;
    }
    days[t.day.weekday] = (days[t.day.weekday] ?? 0) + t.amountPaise;
    perDay[t.day] = (perDay[t.day] ?? 0) + t.amountPaise;
  }
  if (winner(visits) case final m? when visits[m]! >= 4) out.add('${l.merchants[m]!.name} saw you ${visits[m]} times in 90 days.');
  if (winner(spend) case final m? when visits[m]! >= 2) out.add('${l.merchants[m]!.name} got the most: ${Money.format(spend[m]!)}.');
  if (winner(days) case final d?) out.add('${weekdays[d - 1]} is your biggest spending day.');
  if (days.length == 7) {
    final low = days.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    if (low[0].value * 1.2 < low[1].value) out.add('${weekdays[low[0].key - 1]} is your quietest day.');
  }
  final hours = byHour(l, txs);
  final h = winner({for (var i = 0; i < 24; i++) i: hours[i]});
  if (h != null) out.add('Most of your money moves around ${hourName(h)}.');
  final first = firstDay(l);
  if (first != null) {
    var free = 0, run = 0, best = 0;
    for (var d = first < today - 89 ? Day(today - 89) : first; d <= today - 1; d = d.plus(1)) {
      if (perDay.containsKey(d)) {
        run = 0;
      } else {
        free++;
        if (++run > best) best = run;
      }
    }
    if (free > 0) out.add(free == 1 ? 'You had one day without spending.' : 'You had $free days without spending.');
    if (best > 1) out.add('Your longest rest was $best days in a row.');
  }
  Tx? big;
  for (final t in txs) {
    if (big == null || t.amountPaise > big.amountPaise) big = t;
  }
  if (big != null && l.category(big.categoryId) != null) {
    out.add('Biggest single bite: ${Money.format(big.amountPaise)}, by ${l.category(big.categoryId)!.creatureName}.');
  }
  return out;
}
