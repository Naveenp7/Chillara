import 'dart:io';

import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/seasons.dart';
import 'package:chillara/features/settings/festivals_page.dart';
import 'package:flutter/material.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  final s = Seasons.parse(File('assets/festivals.json').readAsStringSync());
  Festival of(String id) => s.festivals.firstWhere((f) => f.id == id);

  test('festivals show on their days only', () {
    expect(s.festival(Day.of(2027, 4, 15))?.id, 'vishu');
    expect(s.festival(Day.of(2027, 4, 14)), isNull);
    expect(s.festival(Day.of(2027, 9, 12))?.id, 'onam');
    expect(s.festival(Day.of(2027, 9, 3))?.id, 'onam', reason: 'flower carpets start ten days early');
    expect(s.festival(Day.of(2027, 9, 14)), isNull);
    expect(s.festival(Day.of(2026, 12, 25))?.id, 'christmas');
    expect(s.festival(Day.of(2031, 12, 20))?.id, 'christmas');
    expect(s.monsoon(Day.of(2027, 7, 1)), isTrue);
    expect(s.monsoon(Day.of(2027, 10, 1)), isFalse);
  });

  test('a moving date is never guessed, and mine always wins', () {
    expect(of('eid_fitr').on(2027), isNull);
    expect(of('vishu').on(2028), isNull);
    for (var d = Day.of(2028, 1, 1); d < Day.of(2028, 12, 1); d = d.plus(1)) {
      expect(s.festival(d), isNull);
    }
    final own = {'festival:eid_fitr:2027': '03-10', 'festival:vishu:2027': '04-14'};
    expect(s.festival(Day.of(2027, 3, 11), own)?.id, 'eid_fitr');
    expect(s.festival(Day.of(2027, 4, 14), own)?.id, 'vishu');
    expect(s.festival(Day.of(2027, 4, 15), own), isNull);
    expect(of('vishu').on(2027, {'festival:vishu:2027': 'junk'}), isNull);
  });

  test('settings offer the next date', () {
    expect(s.next(of('vishu'), Day.of(2026, 12, 25)), (2027, Day.of(2027, 4, 15)));
    expect(s.next(of('vishu'), Day.of(2027, 5, 1)), (2028, null));
    expect(s.next(of('christmas'), Day.of(2026, 12, 26)), (2027, Day.of(2027, 12, 25)));
    expect(s.next(of('eid_fitr'), Day.of(2027, 1, 1)), (2027, null));
  });

  test('a leap day birthday is kept every year', () {
    expect(isBirthday('02-29', Day.of(2028, 2, 29)), isTrue);
    expect(isBirthday('02-29', Day.of(2027, 2, 28)), isTrue);
    expect(isBirthday('02-29', Day.of(2028, 2, 28)), isFalse);
    expect(isBirthday(null, Day.of(2028, 2, 28)), isFalse);
  });

  for (final (size, text) in [(const Size(320, 568), 1.0), (const Size(360, 640), 1.6)]) {
    testWidgets('set an Eid date and a birthday, ${size.width.round()} x$text', (t) async {
      final store = await launch(t, size: size, text: text);
      await t.tap(find.bySemanticsLabel('Settings'));
      await settle(t);
      await t.scrollUntilVisible(find.text('Festivals'), 120);
      await t.ensureVisible(find.text('Festivals'));
      await settle(t);
      await t.tap(find.text('Festivals'));
      await settle(t, 800);
      expect(find.byType(FestivalsPage), findsOneWidget);
      await t.tap(find.text('Eid al-Fitr'));
      await settle(t);
      await t.tap(find.text('10').first);
      await t.tap(find.text('OK'));
      await settle(t);
      final l = (await t.runAsync(store.read))!;
      expect(l.settings.entries.where((e) => e.key.startsWith('festival:eid_fitr')).single.value, '01-10');
    });
  }
}
