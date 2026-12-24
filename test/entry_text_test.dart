import 'package:chillara/core/db/seed.dart';
import 'package:chillara/engine/entry_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<(int, int?)> read(String s) => [for (final e in parseEntries(s)) (e.paise, e.categoryId)];

  test('words before or after the amount', () {
    expect(read('chaya 20, petrol 500'), [(2000, Cat.tea), (50000, Cat.fuel)]);
    expect(read('20 for chaya and 500 petrol'), [(2000, Cat.tea), (50000, Cat.fuel)]);
    expect(read('Rs. 1,25,000 car insurance'), [(12500000, Cat.vehicle)]);
    expect(read('₹45.5 bus'), [(4550, Cat.travel)]);
    expect(read('biriyani 2 hundred'), [(20000, Cat.food)]);
    expect(read('groceries 1.5k'), [(150000, Cat.groceries)]);
  });

  test('unknown things have no category, never a guess', () => expect(read('zzz 30'), [(3000, null)]));

  test('income is noticed', () => expect(parseEntries('salary received 45000').single.income, true));

  test('nothing to find', () {
    for (final s in ['', 'chaya', '0', 'hello there']) {
      expect(parseEntries(s), isEmpty, reason: s);
    }
  });

  test('part of a word is not a match', () => expect(categoryFromWords('steam festival'), null));
}
