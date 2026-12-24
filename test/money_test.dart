import 'package:chillara/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

AmountEntry type(String keys) => keys.split('').fold(const AmountEntry(), (a, k) => a.press(k));

void main() {
  test('Indian grouping', () {
    expect(Money.format(0), '₹0');
    expect(Money.format(99900), '₹999');
    expect(Money.format(100000), '₹1,000');
    expect(Money.format(1234500), '₹12,345');
    expect(Money.format(10000000), '₹1,00,000');
    expect(Money.format(123456750), '₹12,34,567.50');
    expect(Money.format(12345678900), '₹12,34,56,789');
    expect(Money.format(5), '₹0.05');
    expect(Money.format(-18000), '-₹180');
  });

  test('typing becomes exact paise', () {
    expect(type('180').paise, 18000);
    expect(type('.5').paise, 50);
    expect(type('0.05').paise, 5);
    expect(type('19.99').paise, 1999);
    expect(type('8.').paise, 800);
    expect(type('').paise, 0);
    expect(type('007').paise, 700);
  });

  test('typing limits', () {
    expect(type('1.2.3').raw, '1.23');
    expect(type('1.239').raw, '1.23');
    expect(type('123456789').paise, 123456700);
    expect(type('12<<<<').paise, 0);
    expect(type('100000').shown, '₹1,00,000');
    expect(type('12.').shown, '₹12.');
  });

  test('pile grows with the amount and stays throwable', () {
    expect(type('0').coins, 0);
    expect(type('.5').coins, 1);
    var last = 0;
    for (final a in ['1', '10', '50', '100', '500', '2000', '9999999']) {
      final n = type(a).coins;
      expect(n, inInclusiveRange(last == 0 ? 1 : last, 9));
      last = n;
    }
    expect(last, 9);
  });
}
