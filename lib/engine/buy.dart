import '../core/db/db.dart';
import 'day.dart';
import 'insights.dart';
import 'ledger.dart';
import 'safe.dart';

/// What one purchase today would do to the days until payday.
class BuyCheck {
  const BuyCheck({required this.price, required this.now, required this.days, this.goal, this.goalSaved = 0, this.savingDays});

  final int price;
  final SafeToSpend now;

  /// Whole days after today until the next payday.
  final int days;

  final Goal? goal;
  final int goalSaved;

  /// How many days of planned saving the price equals. Null without a plan.
  final int? savingDays;

  int get freeBefore => now.spendable;
  int get freeAfter => now.spendable - price;

  /// Beyond what is free before payday.
  int get short => freeAfter < 0 ? -freeAfter : 0;

  int _each(int free) => days == 0 || free <= 0 ? 0 : free ~/ days;

  /// Safe for each day from tomorrow, if nothing else is spent today.
  int get before => _each(freeBefore);
  int get after => _each(freeAfter);
}

BuyCheck buyCheck(Ledger l, Day today, int price) {
  final s = safeToSpend(l, today);
  final goal = l.goals.where((g) => !g.done).firstOrNull;
  final perCycle = l.cycleRows[s.cycle.start]?.savingsPaise ?? l.intSetting('savingsPaise', 0);
  return BuyCheck(
    price: price,
    now: s,
    days: s.daysLeft - 1,
    goal: goal,
    goalSaved: goal == null ? 0 : savedFor(l, goal),
    // Rounded up: a part of a day is still a day of waiting.
    savingDays: perCycle <= 0 ? null : (price * s.cycle.length + perCycle - 1) ~/ perCycle,
  );
}
