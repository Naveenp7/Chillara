import '../core/db/db.dart';
import '../core/db/seed.dart';
import 'cycle.dart';
import 'day.dart';
import 'garage.dart';
import 'ledger.dart';

class DueItem {
  const DueItem(this.commitment, this.day, this.paid);

  final Commitment commitment;
  final Day day;
  final bool paid;
}

/// Every due date of every active commitment inside a range.
List<DueItem> dueItems(Ledger l, int from, int to) {
  final out = <DueItem>[];
  for (final c in l.commitments) {
    if (!c.active) continue;
    final a = c.startDay > from ? c.startDay : from;
    final b = c.endDay != null && c.endDay! < to ? c.endDay! : to;
    if (a > b) continue;
    for (final d in dueDays(c.dueRule, Day(a), Day(b))) {
      final paid = duePaid(c, l.payments, d);
      // Nothing more is due on a loan that is fully paid back.
      if (paid || outstandingNow(c, l.payments) != 0) out.add(DueItem(c, d, paid));
    }
  }
  return out..sort((a, b) => a.day.compareTo(b.day));
}

class SafeToSpend {
  const SafeToSpend({
    required this.cycle,
    required this.available,
    required this.commitmentsLeft,
    required this.savingsLeft,
    required this.spent,
    required this.everydayToday,
    required this.daysLeft,
    required this.today,
    required this.estimated,
    required this.known,
  });

  final Cycle cycle;
  final int available;
  final int commitmentsLeft;
  final int savingsLeft;
  final int spent;
  final int everydayToday;
  final int daysLeft;

  /// Exact result; may be negative.
  final int today;
  final bool estimated;

  /// False until there is any salary or income to plan with.
  final bool known;

  int get spendable => available - commitmentsLeft - savingsLeft - spent;
  int get safe => today < 0 ? 0 : today;
  int get shortfall => today < 0 ? -today : 0;
  bool get restDay => known && today <= 0;

  /// Money still in the backwater, 0..1.
  double get level => available <= 0 ? 0 : ((available - spent) / available).clamp(0.0, 1.0);
}

enum Weather { sunny, cloudy, rain, rainbow }

/// Sunny on plan, cloudy when tight, soft rain when over, rainbow on payday.
Weather weatherOf(Ledger l, SafeToSpend s, Day today) {
  final paid = l.txs.any((t) => t.type == 'income' && t.status == 'done' && t.day == today && l.salaryPaise > 0 && t.amountPaise * 2 >= l.salaryPaise);
  if (paid) return Weather.rainbow;
  if (!s.known) return Weather.sunny;
  if (s.today < 0) return Weather.rain;
  // An even day would be everything spendable divided by the whole cycle.
  final pace = (s.spendable + s.spent) ~/ s.cycle.length;
  return s.today * 2 < pace ? Weather.cloudy : Weather.sunny;
}

int incomeIn(Ledger l, Cycle c) =>
    l.inCycle(c).where((t) => t.type == 'income' && t.status == 'done').fold(0, (s, t) => s + t.amountPaise);

/// The day salary comes, also when the plan runs from the 1st.
String salaryRule(Ledger l) => 'monthly:${l.intSetting('payday', 1)}';

/// Close enough to be this month's salary, with a little overtime or a cut.
bool likeSalary(int paise, int salary) => salary > 0 && (paise - salary).abs() * 5 <= salary;

/// Has this cycle's salary arrived? When the app adds it by itself the day
/// decides, so extra income is never taken for the salary.
bool salaryIn(Ledger l, Cycle cycle, int expected, int income) {
  final looked = int.tryParse(l.settings['autoSalaryDay'] ?? '');
  // Small credits do not count as "salary has arrived".
  if (looked == null || !l.flag('autoSalary', true)) return income * 2 >= expected;
  final days = dueDays(salaryRule(l), cycle.start, cycle.end);
  return (days.isNotEmpty && looked >= days.first) || l.inCycle(cycle).any((t) => t.type == 'income' && t.status == 'done' && likeSalary(t.amountPaise, expected));
}

SafeToSpend safeToSpend(Ledger l, Day today) {
  final cycle = l.cycle(today);
  final row = l.cycleRows[cycle.start];
  final expected = row?.expectedIncomePaise ?? l.salaryPaise;
  final income = incomeIn(l, cycle);
  final arrived = expected == 0 || salaryIn(l, cycle, expected, income);
  final available = income + (arrived ? 0 : expected) + (row?.carryOverPaise ?? 0);

  final due = dueItems(l, cycle.start, cycle.end).where((d) => !d.paid);
  final commitmentsLeft = due.fold(0, (s, d) => s + d.commitment.amountPaise);

  var spent = 0, saved = 0, everydayToday = 0;
  for (final t in l.inCycle(cycle)) {
    if (t.day > today) continue;
    l.shares(t).forEach((cat, v) {
      spent += v;
      if (cat == Cat.savings) {
        saved += v;
      } else if (t.day == today && t.commitmentId == null) {
        everydayToday += v;
      }
    });
  }
  // Money already moved to savings is in `spent`; only reserve the rest.
  final target = row?.savingsPaise ?? l.intSetting('savingsPaise', 0);
  final savingsLeft = target > saved ? target - saved : 0;
  final days = cycle.daysLeft(today);
  final spendable = available - commitmentsLeft - savingsLeft - spent;
  return SafeToSpend(
    cycle: cycle,
    available: available,
    commitmentsLeft: commitmentsLeft,
    savingsLeft: savingsLeft,
    spent: spent,
    everydayToday: everydayToday,
    daysLeft: days,
    // floor, so the promise is never a paisa too high
    today: days == 0 ? 0 : _floorDiv(spendable + everydayToday, days) - everydayToday,
    estimated: !arrived,
    known: available > 0,
  );
}

int _floorDiv(int a, int b) => (a - (a % b)) ~/ b;
