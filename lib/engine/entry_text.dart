import '../core/db/seed.dart';

/// Local rules for "chaya 20, petrol 500" in English and everyday Kerala words.
class TextEntry {
  const TextEntry(this.paise, this.words, this.categoryId, {this.income = false});

  final int paise;

  /// What was said besides the amount.
  final String words;
  final int? categoryId;
  final bool income;
}

/// Shared with the Kotlin side for its first guess at a new shop.
const categoryWords = <int, String>{
  Cat.fuel: 'petrol|diesel|fuel|pump|petrole|cng|ev charging',
  Cat.food: 'biriyani|biryani|food|lunch|dinner|breakfast|meals|oonu|restaurant|hotel|porotta|parotta|dosa|appam|puttu|mandi|shawarma|pizza|burger|swiggy|zomato',
  Cat.tea: 'chaya|chai|tea|coffee|kaapi|kappi|snack|snacks|vada|pazhampori|bakery|juice|lime',
  Cat.groceries: 'grocery|groceries|vegetable|vegetables|pachakkari|milk|paal|fish|meen|rice|ari|supermarket|provision|chicken|egg|eggs',
  Cat.vehicle: 'emi|service|workshop|insurance|tyre|puncture',
  Cat.travel: 'auto|bus|train|metro|taxi|uber|ola|flight|parking|toll|ticket|yathra',
  Cat.shopping: 'shopping|dress|shirt|shoes|chappal|amazon|flipkart|myntra',
  Cat.bills: 'recharge|current|electricity|kseb|water bill|bill|wifi|internet|gas|rent',
  Cat.subscriptions: 'netflix|spotify|prime|hotstar|subscription|youtube',
  Cat.health: 'medicine|medicines|marunnu|doctor|hospital|clinic|pharmacy|gym',
  Cat.fun: 'movie|cinema|film|game|games|party|concert',
  Cat.family: 'amma|achan|gift|donation|family|home|temple|church|mosque',
  Cat.savings: 'savings|save|sip|deposit',
};

const _numbers = <String, int>{
  'pathu': 10, 'irupathu': 20, 'muppathu': 30, 'nalpathu': 40, 'ambathu': 50, 'nooru': 100, 'irunooru': 200, 'munnooru': 300, 'anjooru': 500, 'aayiram': 1000,
  'ten': 10, 'twenty': 20, 'thirty': 30, 'forty': 40, 'fifty': 50, 'sixty': 60, 'seventy': 70, 'eighty': 80, 'ninety': 90, 'hundred': 100, 'thousand': 1000,
};

final _income = RegExp(r'\b(salary|income|received|credited|got)\b', caseSensitive: false);
final _amount = RegExp(r'(?:₹|rs\.?|inr)?\s*(\d[\d,]*(?:\.\d{1,2})?)\s*(k\b)?', caseSensitive: false);
final _noise = RegExp(r'₹|\b(rs|inr|rupees?|rupa|roopa|for|on|at|to|and|in|paid|spent|a|the)\b\.?', caseSensitive: false);

/// Finds the category whose words appear in [text]; the longest match wins.
int? categoryFromWords(String text) {
  final t = ' ${text.toLowerCase()} ';
  int? best;
  var length = 0;
  categoryWords.forEach((cat, list) {
    for (final w in list.split('|')) {
      if (w.length > length && RegExp('[^a-z]${RegExp.escape(w)}[^a-z]').hasMatch(t)) {
        best = cat;
        length = w.length;
      }
    }
  });
  return best;
}

/// The first amount with a currency sign in a pasted bank message.
int? bankAmount(String text) {
  final m = RegExp(r'(?:₹|\brs\.?|\binr)\s*(\d[\d,]*)(?:\.(\d{1,2}))?', caseSensitive: false).firstMatch(text);
  final whole = m?[1]!.replaceAll(',', '');
  if (whole == null || whole.length > 7) return null;
  final p = int.parse(whole) * 100 + int.parse((m![2] ?? '').padRight(2, '0'));
  return p > 0 ? p : null;
}

List<TextEntry> parseEntries(String input) {
  var text = input.replaceAll(RegExp(r'(?<=\d),(?=\d{2,3}\b)'), '');
  _numbers.forEach((w, n) {
    text = text.replaceAll(RegExp('\\b$w\\b', caseSensitive: false), '$n');
  });
  // "2 hundred" and "3 thousand".
  text = text.replaceAllMapped(RegExp(r'\b(\d{1,2}) (100|1000)\b'), (m) => '${int.parse(m[1]!) * int.parse(m[2]!)}');
  // Each part between commas stands alone; one without an amount joins the next.
  final parts = <String>[];
  var open = '';
  for (final p in text.split(RegExp(r'[,;\n]+'))) {
    open = open.isEmpty ? p : '$open $p';
    if (_amount.hasMatch(p)) {
      parts.add(open);
      open = '';
    }
  }
  if (open.isNotEmpty && parts.isNotEmpty) parts.last = '${parts.last} $open';
  return [for (final p in parts) ..._part(p)];
}

List<TextEntry> _part(String text) {
  final found = _amount.allMatches(text).toList();
  final out = <TextEntry>[];
  // Words come before their amount ("tea 20") or after it ("20 for tea").
  final before = found.isNotEmpty && _strip(text.substring(0, found.first.start)).isNotEmpty;
  for (var i = 0; i < found.length; i++) {
    final m = found[i];
    final words = _strip(before ? text.substring(i == 0 ? 0 : found[i - 1].end, m.start) : text.substring(m.end, i + 1 < found.length ? found[i + 1].start : text.length));
    final parts = m[1]!.replaceAll(',', '').split('.');
    if (parts[0].length > 8) continue;
    var paise = int.parse(parts[0]) * 100 + (parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0);
    if (m[2] != null) paise *= 1000;
    if (paise <= 0) continue;
    out.add(TextEntry(paise, words, categoryFromWords(words), income: _income.hasMatch(words)));
  }
  return out;
}

String _strip(String s) => s.replaceAll(_noise, ' ').replaceAll(RegExp(r'[,.;:\-–&\n]+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
