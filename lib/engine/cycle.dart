import 'day.dart';

/// One salary cycle, both ends included.
class Cycle {
  const Cycle(this.start, this.end);

  final Day start;
  final Day end;

  int get length => end - start + 1;
  bool holds(int day) => day >= start && day <= end;

  /// Days left counting [today].
  int daysLeft(Day today) => today > end ? 0 : (today < start ? length : end - today + 1);

  @override
  bool operator ==(Object other) => other is Cycle && other.start == start && other.end == end;
  @override
  int get hashCode => Object.hash(start, end);
  @override
  String toString() => '${start.date}..${end.date}';
}

/// From payday to the day before the next one. Payday 31 falls on the last
/// day of shorter months. Payday 1 is the same as calendar months.
Cycle cycleOf(Day day, int payday) {
  final d = day.date;
  var start = Day.monthDay(d.year, d.month, payday);
  if (start > day) start = Day.monthDay(d.year, d.month - 1, payday);
  final s = start.date;
  final next = Day.monthDay(s.year, s.month + 1, payday);
  return Cycle(start, next.plus(-1));
}

Cycle previousCycle(Cycle c, int payday) => cycleOf(c.start.plus(-1), payday);
Cycle nextCycle(Cycle c, int payday) => cycleOf(c.end.plus(1), payday);

/// Due days of a rule inside [from]..[to].
List<Day> dueDays(String rule, Day from, Day to) {
  final out = <Day>[];
  final parts = rule.split(':');
  switch (parts[0]) {
    case 'monthly':
      final dom = int.parse(parts[1]);
      var y = from.year, m = from.month;
      while (true) {
        final d = Day.monthDay(y, m, dom);
        if (d > to) break;
        if (d >= from) out.add(d);
        if (++m > 12) {
          m = 1;
          y++;
        }
      }
    case 'yearly':
      final md = parts[1].split('-').map(int.parse).toList();
      for (var y = from.year; y <= to.year; y++) {
        final d = Day.monthDay(y, md[0], md[1]);
        if (d >= from && d <= to) out.add(d);
      }
  }
  return out;
}
