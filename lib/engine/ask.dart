import '../core/db/db.dart';
import '../core/money/money.dart';
import 'day.dart';
import 'entry_text.dart';
import 'insights.dart';
import 'ledger.dart';
import 'safe.dart';

/// What can be looked up. AI may choose one of these; only this file runs them.
enum Look { spent, count, biggest, average, topShop, topCreature, safe, bills, compare, income }

enum Span { today, yesterday, thisWeek, lastWeek, thisMonth, lastMonth, last90, all }

const spanWords = {
  Span.today: 'today',
  Span.yesterday: 'yesterday',
  Span.thisWeek: 'this week',
  Span.lastWeek: 'last week',
  Span.thisMonth: 'this month',
  Span.lastMonth: 'last month',
  Span.last90: 'in 90 days',
  Span.all: 'in all',
};

class Query {
  const Query(this.look, {this.span = Span.thisMonth, this.categoryId, this.merchantId});
  final Look look;
  final Span span;
  final int? categoryId;
  final int? merchantId;
}

/// A finished answer. Every figure in it was counted here.
class Answer {
  const Answer(this.big, this.text, {this.who});
  final String big;
  final String text;
  final Category? who;

  /// The only figures an AI sentence may use.
  String get figures => '$big $text';
}

/// "This month" is the salary cycle, the same as everywhere else.
({Day from, Day to}) rangeOf(Ledger l, Day today, Span s) {
  final c = l.cycle(today);
  switch (s) {
    case Span.today:
      return (from: today, to: today);
    case Span.yesterday:
      return (from: today.plus(-1), to: today.plus(-1));
    case Span.thisWeek:
      return (from: today.monday, to: today);
    case Span.lastWeek:
      return (from: today.monday.plus(-7), to: today.monday.plus(-1));
    case Span.thisMonth:
      return (from: c.start, to: today);
    case Span.lastMonth:
      final p = l.cycle(c.start.plus(-1));
      return (from: p.start, to: p.end);
    case Span.last90:
      return (from: today.plus(-89), to: today);
    case Span.all:
      return (from: l.txs.isEmpty ? today : l.txs.last.day, to: today);
  }
}

/// Finds a shop the question names. The longest name wins.
int? merchantIn(Ledger l, String text) {
  final t = ' ${_plain(text)} ';
  int? best;
  var length = 2;
  for (final m in l.merchants.values) {
    final n = _plain(m.name);
    if (n.length > length && t.contains(' $n ')) {
      best = m.id;
      length = n.length;
    }
  }
  return best;
}

String _plain(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

int? categoryIn(Ledger l, String text) {
  final t = ' ${_plain(text)} ';
  for (final c in l.categories) {
    if (t.contains(' ${_plain(c.name)} ') || t.contains(' ${_plain(c.creatureName)} ')) return c.id;
  }
  final id = categoryFromWords(text);
  return l.category(id) == null ? null : id;
}

/// The offline reader of questions. Null when it is not about these numbers.
Query? readQuestion(Ledger l, String question) {
  final q = ' ${_plain(question)} ';
  bool has(String words) => RegExp(' ($words) ').hasMatch(q);
  final span = has('today|innu')
      ? Span.today
      : has('yesterday|innale')
      ? Span.yesterday
      : has('last week')
      ? Span.lastWeek
      : has('week|this week')
      ? Span.thisWeek
      : has('last month|previous month')
      ? Span.lastMonth
      : has('ever|total|all time|in all|so far')
      ? Span.all
      : has('90 days|3 months|three months|lately')
      ? Span.last90
      : Span.thisMonth;
  final shop = merchantIn(l, question);
  // A shop called "Thaal Meals" is a shop, not all food.
  final cat = shop == null ? categoryIn(l, question) : null;
  Query of(Look k) => Query(k, span: span, categoryId: cat, merchantId: shop);

  if (has('safe|can i spend|left|remaining|balance|baki')) return Query(Look.safe, span: span);
  if (has('next|due|upcoming') || (cat == null && has('bills?|emis?'))) return Query(Look.bills, span: span);
  if (has('compare|more than|less than|versus|vs|than usual|normal')) return of(Look.compare);
  if (has('salary|income|earned|received')) return Query(Look.income, span: span);
  if (has('how many|how often|times|visits?')) return of(Look.count);
  if (has('biggest|largest|highest|costliest')) return of(Look.biggest);
  if (has('average|per day|a day|daily')) return of(Look.average);
  if (has('which shop|which place|top shop|where')) return Query(Look.topShop, span: span, categoryId: cat);
  if (has('who ate|hungriest|which creature|what on|most')) return Query(Look.topCreature, span: span);
  if (cat != null || shop != null || has('spend|spent|spending|how much|ethra|cost')) return of(Look.spent);
  return null;
}

Answer answer(Ledger l, Day today, Query q) {
  final r = rangeOf(l, today, q.span), when = spanWords[q.span]!;
  final cat = l.category(q.categoryId), shop = l.merchants[q.merchantId];
  final about = shop?.name ?? cat?.name;

  Iterable<Tx> within(int from, int to) => l.between(from, to).where((t) => t.effect != 0 && (shop == null || t.merchantId == shop.id) && (cat == null || l.shares(t).containsKey(cat.id)));
  int sum(Iterable<Tx> txs) => cat == null ? l.spent(txs) : txs.fold(0, (s, t) => s + (l.shares(t)[cat.id] ?? 0));

  final txs = within(r.from, r.to).toList();
  final bought = [for (final t in txs) if (t.effect > 0) t];
  final total = sum(txs);
  String cap(String s) => s[0].toUpperCase() + s.substring(1);

  switch (q.look) {
    case Look.spent:
      return Answer(Money.format(total), '${about ?? 'Spent'}, $when', who: cat);
    case Look.count:
      return Answer('${bought.length}', '${bought.length == 1 ? 'payment' : 'payments'}${about == null ? '' : ', $about'}, $when', who: cat);
    case Look.average:
      final days = r.to - r.from + 1;
      return Answer(Money.format(total ~/ days ~/ 100 * 100), 'About this much a day${about == null ? '' : ', $about'}, $when', who: cat);
    case Look.biggest:
      if (bought.isEmpty) return Answer(Money.format(0), 'Nothing, $when', who: cat);
      int own(Tx t) => cat == null ? t.amountPaise : l.shares(t)[cat.id]!;
      final t = bought.reduce((a, b) => own(b) > own(a) ? b : a);
      final name = l.merchantName(t);
      return Answer(Money.format(own(t)), 'Biggest $when${name.isEmpty ? '' : ', $name'}', who: l.category(t.categoryId));
    case Look.topShop:
      final by = <int, int>{};
      for (final t in txs) {
        if (t.merchantId case final m?) by[m] = (by[m] ?? 0) + (cat == null ? t.effect * t.amountPaise : l.shares(t)[cat.id]!);
      }
      final e = by.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
      if (e.isEmpty) return Answer('–', 'No shop names, $when', who: cat);
      return Answer(l.merchants[e.first.key]!.name, '${Money.format(e.first.value)}, $when', who: cat);
    case Look.topCreature:
      final e = [
        for (final e in l.byCategory(txs).entries)
          if (l.category(e.key) case final c? when e.value > 0) (c, e.value),
      ]..sort((a, b) => b.$2.compareTo(a.$2));
      if (e.isEmpty) return Answer(Money.format(0), 'Nothing, $when');
      return Answer(e.first.$1.name, '${e.first.$1.creatureName} ate ${Money.format(e.first.$2)}, $when', who: e.first.$1);
    case Look.safe:
      final s = safeToSpend(l, today);
      if (!s.known) return const Answer('–', 'Set your salary first');
      return Answer(Money.format(s.safe), '${s.estimated ? 'Estimated. ' : ''}Safe today. ${Money.format(s.spendable)} for ${s.daysLeft} ${s.daysLeft == 1 ? 'day' : 'days'}');
    case Look.bills:
      final due = [for (final d in dueItems(l, today, today.plus(31))) if (!d.paid) d];
      if (due.isEmpty) return const Answer('None', 'Nothing due in a month');
      final d = due.first, n = d.day - today;
      return Answer(Money.format(d.commitment.amountPaise), '${d.commitment.name}, ${n == 0 ? 'today' : n == 1 ? 'tomorrow' : 'in $n days'}');
    case Look.compare:
      if (about == null && (q.span == Span.thisWeek || q.span == Span.lastWeek)) {
        final n = normalWeek(l, r.from);
        if (n == null) return Answer(Money.format(total), '${cap(when)}. No usual week yet');
        return Answer(Money.format(total), '${cap(when)}. ${_against(total, n)} a normal week');
      }
      // The same number of days, one step back.
      final days = r.to - r.from + 1;
      final back = switch (q.span) {
        Span.thisMonth => l.cycle(l.cycle(today).start.plus(-1)).start,
        Span.thisWeek => r.from.plus(-7),
        _ => r.from.plus(-days),
      };
      final before = sum(within(back, back.plus(days - 1)));
      return Answer(Money.format(total), '${about == null ? '' : '$about, '}$when. ${_against(total, before)} the same days before', who: cat);
    case Look.income:
      final v = l.between(r.from, r.to).where((t) => t.type == 'income' && t.status == 'done').fold(0, (s, t) => s + t.amountPaise);
      return Answer(Money.format(v), 'Came in, $when');
  }
}

String _against(int a, int b) => a == b ? 'Same as' : '${Money.format((a - b).abs())} ${a > b ? 'more' : 'less'} than';
