import '../core/db/db.dart';
import '../core/db/seed.dart';
import 'cycle.dart';
import 'day.dart';
import 'entry_text.dart';
import 'ledger.dart';
import 'safe.dart';

int median(List<int> v) {
  if (v.isEmpty) return 0;
  final s = [...v]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m] : (s[m - 1] + s[m]) ~/ 2;
}

int quantile(List<int> v, int percent) {
  final s = [...v]..sort();
  return s[((s.length - 1) * percent / 100).round()];
}

/// First day with any record, or null.
Day? firstDay(Ledger l) => l.txs.isEmpty ? null : l.txs.last.day;

/// Totals of complete weeks (Monday to Sunday) before [today]'s week, newest first.
List<int> completeWeeks(Ledger l, Day today, {int max = 8}) {
  final first = firstDay(l);
  if (first == null) return const [];
  final out = <int>[];
  var monday = today.monday.plus(-7);
  while (out.length < max && monday >= first) {
    out.add(l.spent(l.between(monday, monday + 6)));
    monday = monday.plus(-7);
  }
  return out;
}

/// Median of up to 8 complete weeks; null before 3 exist.
int? normalWeek(Ledger l, Day today) {
  final w = completeWeeks(l, today);
  return w.length < 3 ? null : median(w);
}

/// Well above the usual range of its category: at least 8 earlier payments
/// and more than 3 median absolute deviations over the median.
bool isUnusual(Ledger l, Tx t) {
  if (t.type != 'expense' || t.categoryId == null) return false;
  final earlier = [
    for (final o in l.txs)
      if (o.id != t.id && o.type == 'expense' && o.categoryId == t.categoryId && o.occurredAt < t.occurredAt)
        o.amountPaise,
  ];
  if (earlier.length < 8) return false;
  final m = median(earlier);
  final mad = median([for (final e in earlier) (e - m).abs()]);
  // Identical payments have no spread; use a tenth of the median instead.
  final spread = mad == 0 ? m ~/ 10 : mad;
  return t.amountPaise > m + 3 * spread;
}

/// Likely spending for the whole cycle, as a range. Null before 3 weeks exist.
({int low, int high})? forecast(Ledger l, Day today) {
  final weeks = [
    for (final w in _everydayWeeks(l, today)) w,
  ];
  if (weeks.length < 3) return null;
  final s = safeToSpend(l, today);
  final left = s.daysLeft - 1;
  final base = s.spent + s.commitmentsLeft;
  return (low: base + quantile(weeks, 25) * left ~/ 7, high: base + quantile(weeks, 75) * left ~/ 7);
}

List<int> _everydayWeeks(Ledger l, Day today) {
  final n = completeWeeks(l, today).length;
  return [
    for (var i = 1; i <= n; i++)
      l.spent(l.between(today.monday - 7 * i, today.monday - 7 * i + 6).where((t) => t.commitmentId == null)),
  ];
}

// ------------------------------------------------------------------ moods

enum Mood { playful, happy, full, sleepy }

/// Spending of a category in a cycle.
int spentOn(Ledger l, int category, Cycle c) => l.byCategory(l.inCycle(c))[category] ?? 0;

Mood moodOf(int spent, int plan) {
  if (plan <= 0) return Mood.happy;
  if (spent > plan) return Mood.sleepy;
  if (spent * 100 >= plan * 85) return Mood.full;
  if (spent * 2 >= plan) return Mood.happy;
  return Mood.playful;
}

// ----------------------------------------------------------------- growth

enum Growth { baby, grown, legendary }

const grownAt = 60, legendaryAt = 400;

int xpOf(Ledger l, int category) =>
    l.xp.fold(0, (s, x) => x.categoryId == category || x.categoryId == null ? s + x.points : s);

Growth stageOf(int xp) => xp >= legendaryAt ? Growth.legendary : (xp >= grownAt ? Growth.grown : Growth.baby);

/// How far to the next stage, 0..1.
double stageProgress(int xp) => switch (stageOf(xp)) {
  Growth.baby => xp / grownAt,
  Growth.grown => (xp - grownAt) / (legendaryAt - grownAt),
  Growth.legendary => 1,
};

// ------------------------------------------------------------ personality

/// A nickname earned by a real pattern, or null while there is too little data.
String? personality(Ledger l, int category) {
  final list = [for (final t in l.txs) if (t.type == 'expense' && t.categoryId == category) t];
  if (list.length < 6) return null;
  final n = list.length;
  bool most(bool Function(Tx) f, [int pct = 50]) => list.where(f).length * 100 > n * pct;
  if (most((t) => t.minute >= 21 * 60 || t.minute < 4 * 60)) return 'Night owl';
  if (most((t) => t.minute >= 4 * 60 && t.minute < 10 * 60)) return 'Early bird';
  if (most((t) => t.day.weekday >= 6)) return 'Weekend star';
  final places = <int, int>{};
  for (final t in list) {
    if (t.merchantId != null) places[t.merchantId!] = (places[t.merchantId!] ?? 0) + 1;
  }
  if (places.values.any((v) => v * 10 > n * 6)) return 'Loyal friend';
  if (places.length * 10 > n * 8) return 'Explorer';
  final amounts = [for (final t in list) t.amountPaise];
  final m = median(amounts);
  final mad = median([for (final a in amounts) (a - m).abs()]);
  if (mad * 10 <= m) return 'Clockwork';
  if (m <= 5000) return 'Little nibbler';
  return 'Free spirit';
}

({Merchant merchant, int visits})? favouriteMerchant(Ledger l, int category) {
  final count = <int, int>{};
  for (final t in l.txs) {
    if (t.type == 'expense' && t.categoryId == category && t.merchantId != null) {
      count[t.merchantId!] = (count[t.merchantId!] ?? 0) + 1;
    }
  }
  if (count.isEmpty) return null;
  final best = count.entries.reduce((a, b) => b.value > a.value ? b : a);
  final m = l.merchants[best.key];
  return m == null ? null : (merchant: m, visits: best.value);
}

// ------------------------------------------------------------------ guess

/// Categories for the add sheet, most likely first: this merchant, this hour,
/// this weekday, recent habits, then the default order.
List<Category> likely(Ledger l, Day today, int minute, {int? merchantId}) {
  final score = <int, double>{for (final c in l.categories) if (c.adopted) c.id: -c.sort / 1000};
  final merchant = l.merchants[merchantId];
  if (merchant?.defaultCategoryId case final id?) {
    score[id] = (score[id] ?? 0) + 1000;
  } else if (categoryFromWords(merchant?.name ?? '') case final id? when score.containsKey(id)) {
    score[id] = score[id]! + 500;
  }
  for (final t in l.txs) {
    final age = today - t.day;
    if (age > 60) break;
    if (t.type != 'expense' || t.commitmentId != null || t.categoryId == null || !score.containsKey(t.categoryId)) continue;
    final gap = (t.minute - minute).abs();
    final near = gap < 720 ? gap : 1440 - gap;
    var w = 30 / (30 + age);
    if (near <= 90) w *= 3;
    if (t.day.weekday == today.weekday) w *= 1.4;
    score[t.categoryId!] = score[t.categoryId!]! + w;
  }
  final out = [for (final c in l.categories) if (score.containsKey(c.id)) c];
  return out..sort((a, b) => score[b.id]!.compareTo(score[a.id]!));
}

// ------------------------------------------------------------------ river

class Brook {
  const Brook(this.label, this.paise, this.colour, {this.categoryId, this.kind = ''});

  final String label;
  final int paise;
  final int colour;
  final int? categoryId;
  final String kind;
}

class River {
  const River(this.income, this.untracked, this.streams, this.spending);

  final int income;

  /// Spending with no known income behind it. Shown, never hidden.
  final int untracked;

  /// Commitments, spending, savings, left. Always sums to income + untracked.
  final List<Brook> streams;

  /// Spending broken into categories.
  final List<Brook> spending;
}

River riverOf(Ledger l, Cycle c) {
  final row = l.cycleRows[c.start];
  final income = incomeIn(l, c) + (row?.carryOverPaise ?? 0);
  var commitments = 0, savings = 0;
  final per = <int?, int>{};
  for (final t in l.inCycle(c)) {
    if (t.commitmentId != null && t.effect != 0) {
      commitments += t.effect * t.amountPaise;
      continue;
    }
    l.shares(t).forEach((k, v) => k == Cat.savings ? savings += v : per[k] = (per[k] ?? 0) + v);
  }
  final spending = per.values.fold(0, (a, b) => a + b);
  final left = income - commitments - savings - spending;
  final cats = [
    for (final e in per.entries)
      if (e.value != 0)
        Brook(l.category(e.key)?.name ?? 'Mystery', e.value, l.category(e.key)?.colour ?? 0xFFB9A7E6, categoryId: e.key, kind: 'category'),
  ]..sort((a, b) => b.paise.compareTo(a.paise));
  return River(income, left < 0 ? -left : 0, [
    Brook('Commitments', commitments, 0xFF2F6BE0, kind: 'commitments'),
    Brook('Spending', spending, 0xFFFF8B22, kind: 'spending'),
    Brook('Savings', savings, 0xFFE0A21A, kind: 'savings'),
    Brook('Left', left < 0 ? 0 : left, 0xFF14A8A0, kind: 'left'),
  ], cats);
}

// ----------------------------------------------------------------- charts

/// Spending per hour of day.
List<int> byHour(Ledger l, Iterable<Tx> txs) {
  final out = List.filled(24, 0);
  for (final t in txs) {
    if (t.effect > 0) out[t.minute ~/ 60] += t.amountPaise;
  }
  return out;
}

Map<int, int> byDay(Ledger l, int from, int to) {
  final out = <int, int>{for (var d = from; d <= to; d++) d: 0};
  for (final t in l.between(from, to)) {
    out[t.day] = out[t.day]! + t.effect * t.amountPaise;
  }
  return out;
}

/// Money put into savings since a goal was made.
int savedFor(Ledger l, Goal g) {
  var sum = 0;
  for (final t in l.txs) {
    if (t.day >= g.createdDay) sum += l.shares(t)[Cat.savings] ?? 0;
  }
  return sum;
}
