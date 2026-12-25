import '../core/db/db.dart';
import '../core/db/seed.dart';
import '../core/money/money.dart';
import 'day.dart';
import 'insights.dart';
import 'ledger.dart';

/// One line a creature wrote about one finished week.
class DiaryLine {
  const DiaryLine(this.category, this.text, {required this.fed});

  final Category category;
  final String text;

  /// False when it only rested.
  final bool fed;
}

const _names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _naps = ['A quiet week. I napped.', 'Nobody called. I watched the clouds.', 'I rested and listened to the rain.', 'No snacks. Many dreams.'];

/// The newest finished week, or null when there is none with any record.
Day? lastWeek(Ledger l, Day today) {
  final first = firstDay(l), monday = today.monday.plus(-7);
  return first == null || monday.plus(6) < first ? null : monday;
}

/// Mondays of every week that can be read, newest first.
List<Day> diaryWeeks(Ledger l, Day today) {
  final first = firstDay(l);
  return [
    if (first != null)
      for (var m = today.monday.plus(-7); m.plus(6) >= first; m = m.plus(-7)) m,
  ];
}

/// The whole page: those who ate first, then the resting ones.
List<DiaryLine> diaryPage(Ledger l, Day monday) {
  final lines = [for (final c in l.categories) if (c.adopted) diaryLine(l, c, monday)];
  return [...lines.where((x) => x.fed), ...lines.where((x) => !x.fed)];
}

/// Written by rules from real payments. The same week always reads the same.
DiaryLine diaryLine(Ledger l, Category c, Day monday) {
  int own(Tx t) => l.shares(t)[c.id] ?? 0;
  List<Tx> week(Day m) => [for (final t in l.between(m, m.plus(6))) if (t.type == 'expense' && own(t) > 0) t];
  final list = week(monday), n = list.length;
  final turn = monday ~/ 7 + c.id;
  if (n == 0) return DiaryLine(c, c.id == Cat.savings ? 'I kept the pot safe.' : _naps[turn % _naps.length], fed: false);
  final total = list.fold(0, (s, t) => s + own(t));
  String day(Tx t) => _names[t.day.weekday - 1];
  if (c.id == Cat.savings) return DiaryLine(c, '${Money.format(total)} tucked away safely.', fed: true);

  final found = <String>[];
  final first = firstDay(l)!;
  final shops = <int, int>{};
  for (final t in list) {
    if (t.merchantId case final m?) shops[m] = (shops[m] ?? 0) + 1;
  }
  // Somewhere new, once there is a past to compare with.
  if (first < monday) {
    for (final m in shops.keys) {
      if (!l.txs.any((t) => t.merchantId == m && t.day < monday)) {
        found.add('I tried ${l.merchants[m]!.name} for the first time.');
        break;
      }
    }
  }
  final top = list.reduce((a, b) => own(b) > own(a) ? b : a);
  if (n >= 3 && own(top) * 100 >= total * 55) found.add('${day(top)} was a feast. ${Money.format(own(top))} in one go.');
  if (n >= 3 && list.every((t) => own(t) == own(top))) found.add('${Money.format(own(top))} every time. I like routine.');
  if (shops.isNotEmpty) {
    final best = shops.entries.reduce((a, b) => b.value > a.value ? b : a);
    if (best.value >= 3) found.add('${l.merchants[best.key]!.name}, ${best.value} times. They know me now.');
  }
  if (n >= 3) {
    bool most(bool Function(Tx) f) => list.where(f).length * 2 > n;
    if (most((t) => t.minute >= 21 * 60 || t.minute < 4 * 60)) {
      found.add('$n visits, mostly after 9 at night.');
    } else if (most((t) => t.minute >= 17 * 60)) {
      found.add('$n visits, mostly after 5 pm.');
    } else if (most((t) => t.minute >= 4 * 60 && t.minute < 11 * 60)) {
      found.add('$n visits, mostly before 11 am.');
    }
  }
  if (n >= 2 && list.every((t) => t.day.weekday >= 6)) found.add('Only the weekend for me. $n visits.');
  final before = week(monday.plus(-7)).fold(0, (s, t) => s + own(t));
  if (before > 0 && total < before) found.add('A light week. ${Money.format(before - total)} less than before.');
  if (before > 0 && total > before) found.add('A hungry week. ${Money.format(total - before)} more than before.');
  if (found.isEmpty) found.add(n == 1 ? 'One visit, on ${day(top)}. ${Money.format(total)}.' : '$n visits. ${Money.format(total)} in all.');
  return DiaryLine(c, found[turn % found.length], fed: true);
}
