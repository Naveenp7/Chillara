import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:chillara/core/ai/gemini.dart';
import 'package:chillara/core/ai/guard.dart';
import 'package:chillara/core/ai/jobs.dart';
import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/money/money.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/ask.dart';
import 'package:chillara/engine/bill_text.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/insights.dart';
import 'package:chillara/engine/ledger.dart';
import 'package:chillara/engine/safe.dart';
import 'package:chillara/features/ai/ask_page.dart';
import 'package:chillara/features/ai/key_page.dart';
import 'package:chillara/features/ai/speak_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';

import 'app.dart';

const secret = 'made-up-key-for-tests-only';

Response reply(Object json, {String finish = 'STOP'}) => Response.bytes(
  utf8.encode(jsonEncode({
    'candidates': [
      {
        'finishReason': finish,
        'content': {
          'parts': [
            {'text': json is String ? json : jsonEncode(json)},
          ],
        },
      },
    ],
  })),
  200,
);

void main() {
  final now = DateTime(2026, 12, 24, 20), today = Day.of(2026, 12, 24);
  late Ledger demo;

  setUpAll(() async {
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => now);
    await fillDemo(s);
    demo = await s.read();
    await s.db.close();
  });

  Jobs jobs(FutureOr<Response> Function(Request) f, {Duration patience = const Duration(seconds: 15)}) => Jobs(Gemini(secret, client: MockClient((r) async => f(r)), patience: patience));
  Matcher trouble(Trouble w) => throwsA(isA<AiTrouble>().having((e) => e.why, 'why', w));

  group('client', () {
    test('sends the key only in its header', () async {
      late Request seen;
      await jobs((r) {
        seen = r;
        return reply({'ok': true});
      }).test();
      expect(seen.headers['x-goog-api-key'], secret);
      expect(seen.url.toString(), 'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent');
      expect(seen.body, isNot(contains(secret)));
    });

    test('malformed replies are tried once more, then given up', () async {
      for (final bad in [
        () => Response('not json', 200),
        () => Response('{}', 200),
        () => Response('{"promptFeedback":{"blockReason":"SAFETY"}}', 200),
        () => reply('{"line": '),
        () => reply({'line': 5}),
        () => reply({'line': 'cut'}, finish: 'MAX_TOKENS'),
        () => Response('oops', 500),
      ]) {
        var n = 0;
        await expectLater(
          jobs((_) {
            n++;
            return bad();
          }).phrase('?', const Answer('₹20', 'Tea, today')),
          trouble(Trouble.reply),
        );
        expect(n, 2);
      }
    });

    test('slow, offline, over quota and a wrong key each have a clear reason', () async {
      var n = 0;
      await expectLater(
        jobs((_) {
          n++;
          return Completer<Response>().future;
        }, patience: const Duration(milliseconds: 20)).route(demo, 'x'),
        trouble(Trouble.slow),
      );
      expect(n, 2);
      await expectLater(jobs((_) => throw const SocketException('x')).route(demo, 'x'), trouble(Trouble.offline));
      n = 0;
      await expectLater(
        jobs((_) {
          n++;
          return Response('', 429);
        }).route(demo, 'x'),
        trouble(Trouble.quota),
      );
      expect(n, 1);
      await expectLater(jobs((_) => Response('{"error":{"details":[{"reason":"API_KEY_INVALID"}]}}', 400)).test(), trouble(Trouble.key));
    });
  });

  group('guards', () {
    test('a line may only use supplied numbers', () {
      const given = '₹1,240.50 Tea & snacks, this week. 3 times';
      for (final ok in ['Tea took ₹1,240.50, eda!', 'All 3 were worth it.', 'Chaya time again!', '1240.50 for tea']) {
        expect(honest(ok, given), isTrue, reason: ok);
      }
      for (final bad in ['Tea took ₹1,241.', '₹1,240 on tea', 'About ₹12,40.5 0 or 7', 'Twenty teas!', 'Up 10%', 'Double last week', 'Tea took ₹१२', 'Try 4 next time', 'Invest it instead', 'See www.x.in', '', 'a\nb', 'x' * 200]) {
        expect(honest(bad, given), isFalse, reason: bad);
      }
    });

    test('bank messages, IDs and long numbers stay on the phone', () {
      for (final s in ['Rs 20 debited from A/c XX1234', 'raju@okaxis', 'UPI Ref 636512345678', '9876543210', '98765 43210', '4111 1111 1111 1111']) {
        expect(looksPrivate(s), isTrue, reason: s);
      }
      for (final s in ['chaya 20, petrol 500', 'How much on tea this week?', 'Sree Krishna Bakery', 'Biggest in 90 days?']) {
        expect(looksPrivate(s), isFalse, reason: s);
      }
    });

    test('money never passes through a double', () {
      expect(paiseOf('1,240.5'), 124050);
      expect(paiseOf('₹ 20'), 2000);
      for (final bad in ['', '0', '-5', '1e5', '12.345', 'twenty', null, '99999999']) {
        expect(paiseOf(bad), isNull, reason: '$bad');
      }
    });
  });

  group('entries', () {
    Map<String, Object> pay(String rupees, String category, {int ago = 0, bool income = false}) => {'rupees': rupees, 'category': category, 'shop': '', 'note': 'x', 'days_ago': ago, 'income': income};
    const tea = 'Tea & snacks';

    test('typed words become drafts', () async {
      final r = await jobs((_) => reply({'heard': 'chaya 20 petrol 500', 'payments': [pay('20', tea), pay('500', 'unknown', ago: 1)]})).entries(demo, now, text: 'kattan 20, pinne 500');
      expect([for (final d in r.found) d.paise], [2000, 50000]);
      expect(r.found[0].categoryId, Cat.tea);
      expect(r.found[1].categoryId, isNull);
      expect(r.found[1].at, DateTime(2026, 12, 23, 20));
    });

    test('an amount that was never typed is refused', () async {
      await expectLater(jobs((_) => reply({'heard': '', 'payments': [pay('200', tea)]})).entries(demo, now, text: 'kattan 20'), trouble(Trouble.reply));
      await expectLater(jobs((_) => reply({'heard': '', 'payments': [pay('abc', tea)]})).entries(demo, now, audio: Uint8List(4)), trouble(Trouble.reply));
      await expectLater(jobs((_) => reply({'heard': '', 'payments': [pay('20', tea, ago: -3)]})).entries(demo, now, audio: Uint8List(4)), trouble(Trouble.reply));
    });
  });

  group('bills', () {
    // Made-up bills.
    test('totals, dates and names', () {
      final b = readBill(['TAX INVOICE', 'SREE LAKSHMI STORES', 'GSTIN 32ABCDE1234F1Z5', 'Date: 22/12/2026 18:40', 'Rice 5kg  310.00', 'Coconut oil  245.50', 'Sub Total  555.50', 'Total Qty  2', 'CGST  13.89', 'Grand Total  Rs. 583.00', 'Cash  600.00', 'Change  17.00'], today);
      expect((b.paise, b.shop, b.day, b.sure), (58300, 'SREE LAKSHMI STORES', Day.of(2026, 12, 22), true));
      final c = readBill(['Kaapi Corner', '2 Coffee  60.00', '1 Vada  12.00', '21 Dec 2026'], today);
      expect((c.paise, c.sure, c.day), (6000, false, Day.of(2026, 12, 21)));
      expect(readBill(['hello'], today).paise, isNull);
      expect(readBill(['Net Amount', '1,24,500.00'], today).paise, 12450000);
      expect(billDay('31/02/2026 and 5/1/2031', today), isNull);
    });

    test('columns are joined by row', () {
      expect(rowsOf([(left: 200, top: 12, bottom: 30, text: '583.00'), (left: 0, top: 40, bottom: 60, text: 'Thanks'), (left: 0, top: 10, bottom: 30, text: 'Total')]), ['Total  583.00', 'Thanks']);
    });

    test('AI is only trusted when the phone read the same total', () async {
      Future<Bill> read(Set<int> printed) => jobs((_) => reply({'total_rupees': '583.00', 'shop': 'Sree\nLakshmi', 'date': '2026-12-22', 'category': 'unknown', 'confidence': 'high'})).bill(demo, today, Uint8List(4), printed);
      expect((await read({58300})).sure, isTrue);
      final b = await read({600});
      expect((b.sure, b.shop, b.day), (false, 'Sree Lakshmi', Day.of(2026, 12, 22)));
    });
  });

  group('ask', () {
    Query q(String s) => readQuestion(demo, s)!;

    test('questions are understood offline', () {
      expect((q('How much did I spend on tea this week?').look, q('How much on tea this week?').span, q('tea this week').categoryId), (Look.spent, Span.thisWeek, Cat.tea));
      expect(q('Safe today?').look, Look.safe);
      expect(q('Next bill?').look, Look.bills);
      expect((q('Biggest last month?').look, q('Biggest last month?').span), (Look.biggest, Span.lastMonth));
      expect(q('Which shop most?').look, Look.topShop);
      expect(q('Hungriest last month?').look, Look.topCreature);
      final shop = demo.merchants.values.firstWhere((m) => m.name == 'Raju Tea Stall');
      expect((q('how many times at raju tea stall').look, q('how many times at raju tea stall').merchantId), (Look.count, shop.id));
      expect(readQuestion(demo, 'Will it rain?'), isNull);
    });

    test('answers match the database', () {
      final m = today.monday, week = demo.between(m, today).toList();
      expect(answer(demo, today, q('tea this week')).big, Money.format(demo.byCategory(week)[Cat.tea] ?? 0));
      expect(answer(demo, today, q('spent this week')).big, Money.format(demo.spent(week)));
      expect(answer(demo, today, q('safe today')).big, Money.format(safeToSpend(demo, today).safe));
      expect(answer(demo, today, q('biggest this week')).big, Money.format(week.where((t) => t.type == 'expense').map((t) => t.amountPaise).reduce((a, b) => a > b ? a : b)));
      for (final look in Look.values) {
        for (final span in Span.values) {
          answer(demo, today, Query(look, span: span));
          answer(demo, today, Query(look, span: span, categoryId: Cat.food));
          answer(Ledger(categories: demo.categories), today, Query(look, span: span));
        }
      }
    });

    test('AI may only choose a look-up, and an unknown shop is not "everything"', () async {
      Map<String, Object> pick(String look, {String shop = ''}) => {'look': look, 'span': 'lastWeek', 'category': 'any', 'shop': shop};
      final r = await jobs((_) => reply(pick('count', shop: 'Raju Tea Stall'))).route(demo, 'x');
      expect((r!.look, r.span, demo.merchants[r.merchantId]!.name), (Look.count, Span.lastWeek, 'Raju Tea Stall'));
      expect(await jobs((_) => reply(pick('none'))).route(demo, 'x'), isNull);
      await expectLater(jobs((_) => reply(pick('deleteAll'))).route(demo, 'x'), trouble(Trouble.reply));
      await expectLater(jobs((_) => reply(pick('spent', shop: 'Nowhere'))).route(demo, 'x'), trouble(Trouble.reply));
    });

    test('episode lines with stray numbers are dropped, the rest stay', () async {
      expect(await jobs((_) => reply({'lines': ['Nice week!', 'You saved 900!']})).lines(['a: ₹20', 'b: ₹30']), ['Nice week!', null]);
      await expectLater(jobs((_) => reply({'lines': ['one']})).lines(['a', 'b']), trouble(Trouble.reply));
    });
  });

  test('a guessed shop comes first but is still only offered', () {
    final m = demo.merchants.values.firstWhere((m) => m.defaultCategoryId != null);
    final l = Ledger(categories: demo.categories, merchants: [Merchant(id: 900, name: 'Zyx', aliases: m.aliases, isOnline: false, confirmations: 0, placeConfirmations: 0)], settings: const {'guess:900': '${Cat.health}'});
    expect(likely(l, today, 600, merchantId: 900).first.id, Cat.health);
    expect(l.merchants[900]!.defaultCategoryId, isNull);
  });

  for (final (size, text) in [(const Size(412, 915), 1.0), (const Size(320, 568), 1.0), (const Size(360, 640), 1.6)]) {
    testWidgets('ask, speak and key screens, ${size.width.round()} wide, text x$text', (t) async {
      final h = t.ensureSemantics();
      final asked = <String>[];
      final store = await launch(t, size: size, text: text, before: fillDemo, key: secret, native: (c) async => null, http: MockClient((r) async {
        asked.add(r.body);
        expect(r.body, isNot(contains('XX')));
        return r.body.contains('ping') ? reply({'ok': true}) : reply({'line': 'That will be ₹99,999, eda!'});
      }));
      await t.tap(find.bySemanticsLabel('Ask Chillu'));
      await settle(t, 600);
      await t.enterText(find.descendant(of: find.byType(AskPage), matching: find.byType(EditableText)), 'How much on tea this month?');
      await t.tap(find.bySemanticsLabel('Ask'));
      await settle(t, 900);
      final l = (await t.runAsync(store.read))!, d = store.today;
      expect(find.text(answer(l, d, readQuestion(l, 'tea this month')!).big), findsOneWidget);
      // The wrong number was refused twice and never shown.
      expect(asked.length, 2);
      expect(find.textContaining('99,999'), findsNothing);
      await t.binding.handlePopRoute();
      await settle(t, 500);

      await t.tap(find.bySemanticsLabel('Add expense'));
      await settle(t, 700);
      await t.tap(find.bySemanticsLabel('Speak'));
      await settle(t, 900);
      final field = find.descendant(of: find.byType(SpeakSheet), matching: find.byType(EditableText));
      await t.enterText(field, 'chaya 20, petrol 500');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await settle(t, 900);
      expect(find.text('₹500'), findsWidgets);
      final before = l.txs.length;
      await t.ensureVisible(find.text('Add 2'));
      await t.tap(find.text('Add 2'));
      await settle(t, 900);
      expect((await t.runAsync(store.read))!.txs.length, before + 2);
      await t.pump(const Duration(seconds: 8));
      await settle(t, 600);

      await t.tap(find.bySemanticsLabel('Settings'));
      await settle(t, 600);
      await t.scrollUntilVisible(find.text('Gemini AI'), 200, scrollable: find.byType(Scrollable).last);
      await t.ensureVisible(find.text('Gemini AI'));
      await t.pump();
      await t.tap(find.text('Gemini AI'));
      await settle(t, 600);
      await t.tap(find.descendant(of: find.byType(KeyPage), matching: find.text('Test')));
      await settle(t, 600);
      expect(find.textContaining('Works'), findsOneWidget);
      h.dispose();
    });
  }
}

