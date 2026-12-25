import '../core/db/db.dart';
import '../core/db/seed.dart';
import '../core/money/money.dart';
import 'day.dart';
import 'facts.dart';
import 'geo.dart';
import 'insights.dart';
import 'ledger.dart';

/// One small dare for next week. Never required.
class Quest {
  const Quest(this.merchantId, this.shop, this.most);

  /// Null means "look at every day this week".
  final int? merchantId;
  final String shop;

  /// Visits allowed, one fewer than last week.
  final int most;

  String get text => merchantId == null ? 'Tuck everyone in on 5 nights' : '$shop: $most visits or fewer';
  String get code => merchantId == null ? 'tuck:5' : 'shop:$merchantId:$most';
}

class Episode {
  const Episode({required this.monday, required this.total, required this.normal, required this.hungriest, required this.biggest, required this.hottest, required this.pattern, required this.quest, required this.lastQuest});

  final Day monday;
  final int total;

  /// Median of earlier complete weeks; null when there are too few.
  final int? normal;
  final ({Category category, int paise})? hungriest;
  final Tx? biggest;
  final ({Place place, int paise, int visits})? hottest;
  final String? pattern;
  final Quest quest;

  /// Last week's dare and how it went. Null when none was taken.
  final ({String text, bool done})? lastQuest;
}

/// The newest week with a finished episode: this one from Sunday 6 pm.
Day episodeWeek(Day today, int minute) => today.weekday == 7 && minute >= 18 * 60 ? today.monday : today.monday.plus(-7);

bool questDone(Ledger l, String code, Day monday) {
  final p = code.split(':');
  if (p[0] == 'tuck') return [for (var i = 0; i < 7; i++) monday.plus(i)].where(l.reviews.contains).length >= int.parse(p[1]);
  final id = int.parse(p[1]);
  return l.between(monday, monday.plus(6)).where((t) => t.type == 'expense' && t.merchantId == id).length <= int.parse(p[2]);
}

Episode? episodeOf(Ledger l, Day monday) {
  final txs = l.between(monday, monday.plus(6)).where((t) => t.effect != 0).toList();
  if (txs.length < 3) return null;
  final everyday = [for (final t in txs) if (t.commitmentId == null && t.categoryId != Cat.savings) t];
  final top = [
    for (final e in l.byCategory(everyday).entries)
      if (l.category(e.key) case final c? when e.value > 0) (category: c, paise: e.value),
  ]..sort((a, b) => b.paise.compareTo(a.paise));
  final spent = [for (final t in everyday) if (t.type == 'expense') t]..sort((a, b) => b.amountPaise.compareTo(a.amountPaise));

  final m = mapTotals(l, txs);
  final places = m.places.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final notes = facts(l, monday.plus(6));

  // The dare: one visit fewer to the shop seen most, when that is often.
  final visits = <int, int>{};
  for (final t in spent) {
    if (t.merchantId != null) visits[t.merchantId!] = (visits[t.merchantId!] ?? 0) + 1;
  }
  final often = visits.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final quest = often.isNotEmpty && often.first.value >= 3 ? Quest(often.first.key, l.merchants[often.first.key]!.name, often.first.value - 1) : const Quest(null, '', 5);

  final old = l.settings['quest:$monday'];
  return Episode(
    monday: monday,
    total: l.spent(txs),
    normal: normalWeek(l, monday),
    hungriest: top.firstOrNull,
    biggest: spent.firstOrNull,
    hottest: places.isEmpty || places.first.value <= 0 ? null : (place: l.places[places.first.key]!, paise: places.first.value, visits: m.visits[places.first.key]!.length),
    pattern: notes.isEmpty ? null : notes[(monday ~/ 7) % notes.length],
    quest: quest,
    lastQuest: old == null ? null : (text: _questText(l, old), done: questDone(l, old, monday)),
  );
}

String _questText(Ledger l, String code) {
  final p = code.split(':');
  return p[0] == 'tuck' ? const Quest(null, '', 5).text : Quest(int.parse(p[1]), l.merchants[int.parse(p[1])]?.name ?? 'That shop', int.parse(p[2])).text;
}

/// "₹420 less than usual" in plain words.
String compared(Episode e) {
  final n = e.normal;
  if (n == null) return 'Your first weeks. No "usual" yet.';
  final d = e.total - n;
  if (d.abs() * 20 <= n) return 'Just like a normal week';
  return '${Money.format(d.abs())} ${d < 0 ? 'less' : 'more'} than a normal week';
}
