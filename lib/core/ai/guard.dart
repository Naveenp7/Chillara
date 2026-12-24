/// True for text that looks like a bank message, UPI ID, account or reference
/// number. Such text never leaves the phone.
bool looksPrivate(String s) =>
    RegExp(r'\S@\S|\d{6,}|[x*]{2,}\d{2,}|\ba/?c\b|\b(upi|utr|ref|txn|otp|ifsc|debited|credited|vpa)\b', caseSensitive: false).hasMatch(s.replaceAll(RegExp(r'(?<=\d)[ \-](?=\d)'), ''));

final _figure = RegExp(r'\d[\d,]*(?:\.\d+)?');

Set<String> _figures(String s) => {
  for (final m in _figure.allMatches(s)) m[0]!.replaceAll(',', '').replaceFirst(RegExp(r'\.0+$'), '').replaceFirst(RegExp(r'^0+(?=\d)'), ''),
};

// Numbers written as words could hide a wrong figure, so they are not accepted.
final _wordNumbers = RegExp(
  r'\b(two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|(thir|four|fif|six|seven|eigh|nine)teen|(twen|thir|for|fif|six|seven|eigh|nine)ty|hundreds?|thousands?|lakhs?|crores?|dozens?|half|halved|third|quarter|doubled?|tripled?|twice|thrice|percent)\b|%|\d\s?k\b',
  caseSensitive: false,
);
final _advice = RegExp(r'\b(invest\w*|stocks?|shares?|mutual|crypto\w*|bitcoin|loans?|insur\w*|gold bond)\b|https?:|www\.', caseSensitive: false);

/// A sentence is shown only if every number in it was supplied by the app.
bool honest(String line, String supplied, {int longest = 140}) {
  if (line.trim().isEmpty || line.length > longest || line.contains('\n')) return false;
  if (RegExp(r'[^\x00-\x7F]').allMatches(line).any((m) => RegExp(r'\p{Nd}|\p{No}|\p{Nl}', unicode: true).hasMatch(m[0]!))) return false;
  final low = supplied.toLowerCase();
  if (_wordNumbers.allMatches(line).any((m) => !low.contains(m[0]!.toLowerCase()))) return false;
  if (_advice.allMatches(line).any((m) => !low.contains(m[0]!.toLowerCase()))) return false;
  return _figures(supplied).containsAll(_figures(line));
}

/// "1,240.5" to paise, without ever using a double. Null when it is not money.
int? paiseOf(Object? v) {
  final m = RegExp(r'^(\d{1,7})(?:\.(\d{1,2}))?$').firstMatch('$v'.replaceAll(RegExp(r'[,₹\s]'), ''));
  if (m == null) return null;
  final p = int.parse(m[1]!) * 100 + int.parse((m[2] ?? '').padRight(2, '0'));
  return p > 0 ? p : null;
}
