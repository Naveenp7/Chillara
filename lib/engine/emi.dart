import 'day.dart';

class Instalment {
  const Instalment(this.due, this.amount, this.principal, this.interest, this.left);

  final Day due;
  final int amount;
  final int principal;
  final int interest;

  /// Outstanding after this payment.
  final int left;
}

/// Interest for one month on a reducing balance, rounded to the paisa.
/// [rateBp] is hundredths of a percent per year.
int monthInterest(int outstanding, int rateBp) => (outstanding * rateBp + 60000) ~/ 120000;

/// The remaining schedule. Returns null if the EMI never clears the loan.
/// [extraNow] is paid straight into principal before the next instalment.
List<Instalment>? schedule({
  required int outstanding,
  required int rateBp,
  required int emi,
  required Day firstDue,
  int? dueDom,
  int extraNow = 0,
  int extraMonthly = 0,
}) {
  final out = <Instalment>[];
  var left = outstanding - extraNow;
  final dom = dueDom ?? firstDue.dayOfMonth;
  var i = 0;
  while (left > 0) {
    final interest = monthInterest(left, rateBp);
    final pay = emi + extraMonthly;
    if (pay <= interest || i >= 600) return null;
    // The last instalment is what is still owed, including a rounding
    // remainder of up to 1% rather than one more month for a few paise.
    final amount = left + interest <= pay + pay ~/ 100 ? left + interest : pay;
    final principal = amount - interest;
    left -= principal;
    out.add(Instalment(Day.monthDay(firstDue.year, firstDue.month + i, dom), amount, principal, interest, left));
    i++;
  }
  return out;
}

int totalInterest(List<Instalment> s) => s.fold(0, (a, i) => a + i.interest);

/// The fixed EMI for a loan, rounded up to a whole rupee the way lenders do.
/// Used only as a suggestion while filling the form.
int suggestEmi(int principal, int rateBp, int months) {
  if (months <= 0) return principal;
  if (rateBp == 0) return _ceilRupee((principal + months - 1) ~/ months);
  var lo = 0, hi = principal + monthInterest(principal, rateBp) + 100;
  while (lo < hi) {
    final mid = (lo + hi) ~/ 2;
    var left = principal;
    for (var i = 0; i < months && left > 0; i++) {
      left -= mid - monthInterest(left, rateBp);
      if (left > principal * 2) break;
    }
    left <= 0 ? hi = mid : lo = mid + 1;
  }
  return _ceilRupee(lo);
}

int _ceilRupee(int p) => (p + 99) ~/ 100 * 100;

/// What is still owed when only the EMI, rate and months left are known.
/// An estimate until it is corrected from the lender's statement.
int balanceFrom(int emi, int rateBp, int months) {
  var left = 0;
  for (var i = 0; i < months; i++) {
    left = (left + emi) * 120000 ~/ (120000 + rateBp);
  }
  return left;
}
