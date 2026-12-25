import 'dart:math' as math;

import '../core/db/db.dart';
import '../core/db/seed.dart';
import '../core/money/money.dart';
import 'day.dart';
import 'facts.dart';
import 'insights.dart';
import 'ledger.dart';

class Choice {
  const Choice(this.label, {this.category});
  final String label;

  /// Whose face to show, if any.
  final int? category;
}

class Question {
  const Question(this.key, this.text, this.choices, this.answer, this.reveal);

  /// Names the question itself, so it can rest for 14 days.
  final String key;
  final String text;
  final List<Choice> choices;
  final int answer;

  /// The true figures behind it.
  final String reveal;

  String get kind => key.split(':').first;
}

const quizRest = 14;

/// Up to three questions for [today], the same ones all day. Each has one
/// clear answer in the data; anything close or tied is not asked.
List<Question> quizFor(Ledger l, Day today) {
  final rested = {for (final q in l.quiz) if (q.day > today - quizRest && q.day != today) q.questionKey};
  final all = [for (final q in _all(l, today)) if (!rested.contains(q.key)) q]..shuffle(math.Random(today));
  final out = <Question>[], kinds = <String>{};
  for (final q in all) {
    if (out.length < 3 && kinds.add(q.kind)) out.add(q);
  }
  for (final q in all) {
    if (out.length < 3 && !out.contains(q)) out.add(q);
  }
  return out;
}

/// Today's questions not answered yet. Leaving halfway loses nothing.
List<Question> quizLeft(Ledger l, Day today) {
  final done = {for (final q in l.quiz) if (q.day == today) q.questionKey};
  return done.length >= 3 ? const [] : [for (final q in quizFor(l, today)) if (!done.contains(q.key)) q];
}

/// True when [a] is ahead of [b] by a margin nobody could argue about.
bool _clear(int a, int b, [double by = 1.25]) => a > 0 && a >= b * by;

Iterable<Question> _all(Ledger l, Day today) sync* {
  final r = math.Random(today * 31);
  List<Tx> window(int from, int to) => [
    for (final t in l.between(today - from, today - to))
      if (t.commitmentId == null && t.effect != 0 && t.categoryId != Cat.savings) t,
  ];
  // Today is still being written, so every window ends yesterday.
  final month = window(30, 1), week = window(7, 1), before = window(14, 8);
  final bites = [for (final t in month) if (t.type == 'expense') t];
  if (bites.length < 6) return;
  final first = firstDay(l)!;
  Question ask(String key, String text, List<Choice> c, Choice right, String reveal) {
    c.shuffle(r);
    return Question(key, text, c, c.indexOf(right), reveal);
  }

  List<(Category, int)> eaters(List<Tx> list) => [
    for (final e in l.byCategory(list).entries)
      if (l.category(e.key) case final c? when e.value > 0) (c, e.value),
  ]..sort((a, b) => b.$2.compareTo(a.$2));

  // Who ate more, over a month and over a week.
  for (final (id, list, words) in [('cost', month, 'in 30 days'), ('week', week, 'in 7 days')]) {
    final e = eaters(list).take(6).toList();
    for (var i = 0; i < e.length; i++) {
      for (var j = i + 1; j < e.length; j++) {
        final (a, x) = e[i];
        final (b, y) = e[j];
        if (!_clear(x, y)) continue;
        final right = Choice(a.name, category: a.id);
        final low = math.min(a.id, b.id), high = math.max(a.id, b.id);
        yield ask('$id:$low:$high', 'Who ate more $words?', [right, Choice(b.name, category: b.id)], right, '${a.name} ${Money.format(x)}, ${b.name} ${Money.format(y)}');
      }
    }
  }

  // Shops seen most.
  final visits = <int, int>{};
  for (final t in bites) {
    if (t.merchantId case final m?) visits[m] = (visits[m] ?? 0) + 1;
  }
  String shop(int id) => l.merchants[id]?.name ?? '';
  final shops = [for (final e in visits.entries) if (shop(e.key).isNotEmpty) e]..sort((a, b) => b.value.compareTo(a.value));
  String times(int n) => n == 1 ? 'once' : '$n times';
  for (var i = 0; i < math.min(4, shops.length); i++) {
    for (var j = i + 1; j < math.min(6, shops.length); j++) {
      final a = shops[i], b = shops[j];
      if (a.value < 3 || a.value - b.value < 2) continue;
      final right = Choice(shop(a.key));
      yield ask('visits:${math.min(a.key, b.key)}:${math.max(a.key, b.key)}', 'Where did you pay more often in 30 days?', [right, Choice(shop(b.key))], right, '${shop(a.key)} ${times(a.value)}, ${shop(b.key)} ${times(b.value)}');
    }
  }
  for (final e in shops.take(5)) {
    final n = e.value;
    if (n < 3) break;
    final right = Choice('$n');
    yield ask('count:${e.key}', 'Payments to ${shop(e.key)} in 30 days?', [right, Choice('${n - 2}'), Choice('${n + 3}')], right, '${shop(e.key)}: ${times(n)}');
  }

  // This week against the one before.
  if (first <= today - 14) {
    final now = l.spent(week), then = l.spent(before);
    if (now > 0 && then > 0 && (_clear(now, then, 1.15) || _clear(then, now, 1.15))) {
      final right = Choice(now > then ? 'More' : 'Less');
      yield ask('trend', 'Last 7 days: more or less than the 7 before?', [right, Choice(now > then ? 'Less' : 'More')], right, '${Money.format(now)} after ${Money.format(then)}');
    }
  }

  // The day of the week.
  if (first <= today - 28) {
    final days = List.filled(8, 0);
    for (final t in window(28, 1)) {
      days[t.day.weekday] += t.effect * t.amountPaise;
    }
    final order = [1, 2, 3, 4, 5, 6, 7]..sort((a, b) => days[b].compareTo(days[a]));
    if (_clear(days[order[0]], days[order[1]], 1.2)) {
      final right = Choice(weekdays[order[0] - 1]);
      final rest = order.sublist(1)..shuffle(r);
      yield ask('weekday', 'Your biggest spending day in 4 weeks?', [right, for (final d in rest.take(2)) Choice(weekdays[d - 1])], right, '${weekdays[order[0] - 1]}s took ${Money.format(days[order[0]])}');
    }
    final quiet = [for (var i = 1; i <= 7; i++) today.plus(-i)].where((d) => !week.any((t) => t.day == d)).length;
    final right = Choice('$quiet');
    yield ask('free', 'Days without spending in the last 7?', [right, Choice('${quiet + 1}'), Choice(quiet >= 2 ? '${quiet - 2}' : '${quiet + 3}')], right, quiet == 1 ? 'One quiet day' : '$quiet quiet days');
  }

  // The biggest single bite.
  final big = [...bites]..sort((a, b) => b.amountPaise.compareTo(a.amountPaise));
  final whose = l.category(big.first.categoryId);
  if (whose != null && l.splitsOf(big.first.id).isEmpty) {
    final others = {for (final t in big) if (t.categoryId != whose.id && l.category(t.categoryId) != null) t.categoryId!}.take(2).toList();
    final next = big.where((t) => t.categoryId != whose.id).firstOrNull;
    if (others.length == 2 && next != null && _clear(big.first.amountPaise, next.amountPaise, 1.1)) {
      final right = Choice(whose.name, category: whose.id);
      yield ask('biggest', 'Who took the biggest single bite in 30 days?', [right, for (final o in others) Choice(l.category(o)!.name, category: o)], right, '${Money.format(big.first.amountPaise)}${l.merchantName(big.first).isEmpty ? '' : ' at ${l.merchantName(big.first)}'}');
    }
  }

  // Before or after noon.
  final early = bites.where((t) => t.minute < 720).length, late = bites.length - early;
  if (_clear(early, late, 1.3) || _clear(late, early, 1.3)) {
    final right = Choice(early > late ? 'Before noon' : 'After noon');
    yield ask('noon', 'When do you pay more often?', [right, Choice(early > late ? 'After noon' : 'Before noon')], right, '$early before noon, $late after');
  }

  // The last price. Wrong answers are amounts paid elsewhere, not made up.
  final amounts = {for (final t in bites) t.amountPaise};
  for (final e in shops.take(6)) {
    final last = bites.firstWhere((t) => t.merchantId == e.key);
    final near = [for (final a in amounts) if ((a - last.amountPaise).abs() * 5 > last.amountPaise) a]
      ..sort((a, b) => (a - last.amountPaise).abs().compareTo((b - last.amountPaise).abs()));
    if (near.length < 2) continue;
    final right = Choice(Money.format(last.amountPaise));
    yield ask('price:${e.key}', 'Your last payment to ${shop(e.key)}?', [right, for (final a in near.take(2)) Choice(Money.format(a))], right, '${Money.format(last.amountPaise)}, ${weekdays[last.day.weekday - 1]}');
  }
}
