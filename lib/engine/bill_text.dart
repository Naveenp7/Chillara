import 'day.dart';

class Bill {
  const Bill({this.paise, this.shop = '', this.day, this.categoryId, this.sure = false});
  final int? paise;
  final String shop;
  final Day? day;
  final int? categoryId;

  /// False asks for a second look at the amount.
  final bool sure;
}

final _money = RegExp(r'(?<![\d.,])(\d{1,3}(?:,\d{2,3})+|\d{1,7})(\.\d{2})?(?![\d,]|\.\d)');

/// Every amount printed on the bill, in paise.
Set<int> amountsIn(String text) => {for (final m in _money.allMatches(text)) _paise(m)};

int _paise(RegExpMatch m) => int.parse(m[1]!.replaceAll(',', '')) * 100 + (m[2] == null ? 0 : int.parse(m[2]!.substring(1)));

final _final = RegExp(r'grand\s*total|net\s*(amount|amt|payable|total)|amount\s*(payable|due|paid)|total\s*(amount|payable|due)|bill\s*(amount|total)|to\s*pay', caseSensitive: false);
final _total = RegExp(r'\btotal\b', caseSensitive: false);
final _notTotal = RegExp(r'sub\s*-?\s*total|total\s*(qty|items?|quantity|savings?|discount|tax|gst)|discount|saved|change|cash|tender', caseSensitive: false);
final _date = RegExp(r'\b(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})\b');
const _months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
final _named = RegExp(r'\b(\d{1,2})[\s\-]*(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[\s\-,]*(\d{2,4})\b', caseSensitive: false);

/// Puts words that sit on the same printed row back together, left to right.
List<String> rowsOf(List<({double left, double top, double bottom, String text})> lines) {
  final rows = <List<({double left, double top, double bottom, String text})>>[];
  for (final x in [...lines]..sort((a, b) => (a.top + a.bottom).compareTo(b.top + b.bottom))) {
    final mid = (x.top + x.bottom) / 2, last = rows.lastOrNull?.last;
    last != null && mid > last.top && mid < last.bottom ? rows.last.add(x) : rows.add([x]);
  }
  return [for (final r in rows) (r..sort((a, b) => a.left.compareTo(b.left))).map((x) => x.text).join('  ')];
}

/// Reads the total, date and shop from recognised lines, on the phone.
Bill readBill(List<String> lines, Day today) {
  int? pick(RegExp key) {
    for (var i = lines.length - 1; i >= 0; i--) {
      if (!key.hasMatch(lines[i]) || _notTotal.hasMatch(lines[i])) continue;
      // The figure is on the same line or, in two-column bills, on the next.
      for (final s in [lines[i].substring(key.firstMatch(lines[i])!.end), if (i + 1 < lines.length) lines[i + 1]]) {
        final m = _money.allMatches(s).toList();
        if (m.isNotEmpty && _paise(m.last) > 0) return _paise(m.last);
      }
    }
    return null;
  }

  final clear = pick(_final) ?? pick(_total);
  // Otherwise the largest figure with paise, which still needs a look.
  int? largest;
  for (final s in lines) {
    if (_notTotal.hasMatch(s)) continue;
    for (final m in _money.allMatches(s)) {
      if (m[2] != null && _paise(m) > (largest ?? 0)) largest = _paise(m);
    }
  }
  return Bill(
    paise: clear ?? largest,
    sure: clear != null && (largest == null || clear >= largest),
    day: billDay(lines.join('\n'), today),
    shop: _shop(lines),
  );
}

Day? billDay(String text, Day today) {
  Day? make(int d, int m, int y) {
    if (y < 100) y += 2000;
    if (m < 1 || m > 12 || d < 1 || d > DateTime(y, m + 1, 0).day) return null;
    final day = Day.of(y, m, d);
    // A bill is from the past year. Anything else was misread.
    return day > today || day < today - 366 ? null : day;
  }

  for (final m in _date.allMatches(text)) {
    if (make(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)) case final d?) return d;
  }
  for (final m in _named.allMatches(text)) {
    if (make(int.parse(m[1]!), _months.indexOf(m[2]!.toLowerCase()) + 1, int.parse(m[3]!)) case final d?) return d;
  }
  return null;
}

/// The name is nearly always the first line made mostly of letters.
String _shop(List<String> lines) {
  for (final s in lines.take(5)) {
    final t = s.trim(), letters = RegExp('[A-Za-z]').allMatches(t).length;
    if (letters < 4 || letters * 10 < t.replaceAll(' ', '').length * 7) continue;
    if (RegExp(r'invoice|receipt|\bbill\b|\btax\b|\bgst|welcome|\bcopy\b|order|phone|\bdate\b', caseSensitive: false).hasMatch(t)) continue;
    return t.length > 40 ? t.substring(0, 40).trim() : t;
  }
  return '';
}
