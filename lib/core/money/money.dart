/// Money is always integer paise.
abstract final class Money {
  /// 1234567.50 rupees -> ₹12,34,567.50. Whole rupees drop the decimals.
  static String format(int paise) {
    final abs = paise.abs();
    final rest = abs % 100;
    final tail = rest == 0 ? '' : '.${rest.toString().padLeft(2, '0')}';
    return '${paise < 0 ? '-' : ''}₹${group((abs ~/ 100).toString())}$tail';
  }

  /// Indian grouping: last three digits, then pairs.
  static String group(String digits) {
    if (digits.length <= 3) return digits;
    final out = StringBuffer();
    final head = digits.substring(0, digits.length - 3);
    for (var i = 0; i < head.length; i++) {
      if (i > 0 && (head.length - i).isEven) out.write(',');
      out.write(head[i]);
    }
    return '$out,${digits.substring(digits.length - 3)}';
  }
}

/// What has been typed on the number pad so far.
class AmountEntry {
  const AmountEntry([this.raw = '']);

  factory AmountEntry.of(int paise) => paise <= 0
      ? const AmountEntry()
      : AmountEntry(paise % 100 == 0 ? '${paise ~/ 100}' : '${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}');

  final String raw;

  static const maxRupeeDigits = 7;

  AmountEntry press(String key) {
    if (key == '<') {
      return raw.isEmpty ? this : AmountEntry(raw.substring(0, raw.length - 1));
    }
    final dot = raw.indexOf('.');
    if (key == '.') {
      if (dot >= 0) return this;
      return AmountEntry(raw.isEmpty ? '0.' : '$raw.');
    }
    if (dot >= 0) {
      return raw.length - dot > 2 ? this : AmountEntry('$raw$key');
    }
    if (raw == '0') return AmountEntry(key);
    return raw.length >= maxRupeeDigits ? this : AmountEntry('$raw$key');
  }

  int get paise {
    if (raw.isEmpty) return 0;
    final parts = raw.split('.');
    final p = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
    return int.parse(parts[0]) * 100 + int.parse(p);
  }

  String get shown {
    if (raw.isEmpty) return '₹0';
    final parts = raw.split('.');
    final tail = parts.length > 1 ? '.${parts[1]}' : '';
    return '₹${Money.group(parts[0])}$tail';
  }

  /// Coins in the pile. Grows with the amount but always stays throwable.
  int get coins {
    if (paise == 0) return 0;
    final bits = (paise ~/ 100).bitLength;
    return (1 + bits * 2 ~/ 3).clamp(1, 9);
  }
}
