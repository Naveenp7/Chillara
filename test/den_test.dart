import 'dart:math' as math;

import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/demo.dart';
import 'package:chillara/core/money/money.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/core/treats.dart';
import 'package:chillara/engine/cycle.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/facts.dart';
import 'package:chillara/engine/geo.dart';
import 'package:chillara/engine/keepsakes.dart';
import 'package:chillara/engine/ledger.dart';
import 'package:chillara/engine/quiz.dart';
import 'package:chillara/features/den/creature_page.dart';
import 'package:chillara/features/den/quiz_page.dart';
import 'package:chillara/features/games/jar.dart';
import 'package:chillara/features/games/merge_page.dart';
import 'package:chillara/features/games/slash.dart';
import 'package:chillara/features/games/slash_page.dart';
import 'package:chillara/features/movie/movie_page.dart';
import 'package:drift/native.dart';
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart' show Size, Scrollable, Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

/// Works the answer out again from raw rows, sharing no code with the quiz.
Future<void> check(Store s, Question q, Day today) async {
  final rows = await s.db.select(s.db.transactions).get();
  final shops = {for (final m in await s.db.select(s.db.merchants).get()) m.id: m.name};
  final cats = {for (final c in await s.db.select(s.db.categories).get()) c.id: c.name};
  int dayOf(Tx t) => (t.occurredAt + t.tzOffset * 60000) ~/ 86400000;
  final live = [for (final t in rows) if (t.deletedAt == null && t.commitmentId == null && t.categoryId != Cat.savings && (t.type == 'expense' || t.type == 'refund')) t];
  List<Tx> last(int n, [int skip = 0]) => [for (final t in live) if (dayOf(t) < today - skip && dayOf(t) >= today - skip - n) t];
  int sum(Iterable<Tx> l) => l.fold(0, (a, t) => a + (t.type == 'refund' ? -t.amountPaise : t.amountPaise));
  final said = q.choices[q.answer].label, p = q.key.split(':');
  final month = last(30).where((t) => t.type == 'expense').toList();
  switch (p[0]) {
    case 'cost' || 'week':
      final list = last(p[0] == 'cost' ? 30 : 7);
      final a = int.parse(p[1]), b = int.parse(p[2]);
      final x = sum(list.where((t) => t.categoryId == a)), y = sum(list.where((t) => t.categoryId == b));
      expect(said, cats[x > y ? a : b]);
      expect(q.reveal, allOf(contains(Money.format(x)), contains(Money.format(y))));
    case 'visits':
      final a = int.parse(p[1]), b = int.parse(p[2]);
      int n(int m) => month.where((t) => t.merchantId == m).length;
      expect(said, shops[n(a) > n(b) ? a : b]);
    case 'count':
      expect(said, '${month.where((t) => t.merchantId == int.parse(p[1])).length}');
    case 'trend':
      expect(said, sum(last(7)) > sum(last(7, 7)) ? 'More' : 'Less');
    case 'weekday':
      final by = List.filled(7, 0);
      for (final t in last(28)) {
        by[(dayOf(t) + 3) % 7] += t.type == 'refund' ? -t.amountPaise : t.amountPaise;
      }
      expect(said, weekdays[by.indexOf(by.reduce(math.max))]);
    case 'free':
      expect(said, '${7 - last(7).map(dayOf).toSet().length}');
    case 'biggest':
      expect(said, cats[month.reduce((a, b) => b.amountPaise > a.amountPaise ? b : a).categoryId]);
    case 'noon':
      final early = month.where((t) => (t.occurredAt ~/ 60000 + t.tzOffset) % 1440 < 720).length;
      expect(said, early * 2 > month.length ? 'Before noon' : 'After noon');
    case 'price':
      final mine = month.where((t) => t.merchantId == int.parse(p[1])).reduce((a, b) => b.occurredAt > a.occurredAt ? b : a);
      expect(said, Money.format(mine.amountPaise));
      final paid = {for (final t in month) Money.format(t.amountPaise)};
      expect(q.choices.every((c) => paid.contains(c.label)), isTrue, reason: 'wrong answers are real amounts too');
    default:
      fail('no check for ${q.key}');
  }
}

void main() {
  test('quiz answers match the database, for 40 days, and rest for 14', () async {
    var now = DateTime(2026, 12, 24, 20);
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => now);
    addTearDown(s.db.close);
    await fillDemo(s);
    final asked = <String, int>{}, kinds = <String>{};
    var total = 0;
    for (var i = 0; i < 40; i++) {
      now = DateTime(2026, 11, 15 + i, 20);
      final today = Day.from(now), l = await s.read();
      // The demo has later days as well; only the past counts here.
      final seen = Ledger(txs: [for (final t in l.txs) if (t.day <= today) t], categories: l.categories, merchants: [...l.merchants.values], quiz: l.quiz);
      final set = quizFor(seen, today);
      expect(set.map((q) => q.key), quizFor(seen, today).map((q) => q.key));
      for (final q in set) {
        total++;
        kinds.add(q.kind);
        expect(q.choices.map((c) => c.label).toSet().length, q.choices.length);
        expect(today - (asked[q.key] ?? -99), greaterThanOrEqualTo(quizRest), reason: q.key);
        asked[q.key] = today;
        await check(s, q, today);
        await s.answered(q.key, true);
      }
      expect(quizLeft(await s.read(), today).length, lessThanOrEqualTo(3 - set.length));
    }
    expect(total, greaterThan(60));
    expect(kinds, containsAll(['cost', 'visits', 'count', 'price', 'free']));
  });

  test('a new user gets no quiz, no memory and no movie', () async {
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 24, 20));
    addTearDown(s.db.close);
    await s.add(const Draft(paise: 1000, categoryId: Cat.tea, merchant: 'Raju'));
    final l = await s.read(), today = Day.of(2026, 12, 24);
    expect(quizFor(l, today), isEmpty);
    expect(memoryOf(l, today), isNull);
    expect(movieOf(l, l.cycle(today), null), isNull);
  });

  test('the movie tells what the database holds', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => DateTime(2026, 12, 24, 20));
    addTearDown(s.db.close);
    await fillDemo(s);
    final l = await s.read(), today = Day.of(2026, 12, 24);
    final c = previousCycle(l.cycle(today), l.payday), g = GeoMap.parse(await rootBundle.loadString('assets/geo/map.json'));
    final m = movieOf(l, c, g)!;
    expect((c.start, c.end), (Day.of(2026, 11, 1), Day.of(2026, 11, 30)));
    final every = [for (final t in await s.db.select(s.db.transactions).get()) if (t.deletedAt == null && t.type == 'expense' && c.holds(t.day)) t];
    final rows = [for (final t in every) if (t.categoryId != Cat.savings) t];
    int sum(Iterable<Tx> x) => x.fold(0, (a, t) => a + t.amountPaise);
    expect(m.total, sum(rows));
    expect(m.days.fold(0, (a, b) => a + b), m.total);
    expect(m.days.length, 30);
    expect(m.free, 30 - rows.map((t) => t.day).toSet().length);
    for (final t in m.top) {
      expect(t.paise, sum(rows.where((r) => r.categoryId == t.category.id)));
    }
    expect(m.biggest!.amountPaise, rows.where((t) => t.commitmentId == null).map((t) => t.amountPaise).reduce(math.max));
    expect(m.districts.values.fold(0, (a, b) => a + b), sum(rows.where((t) => t.placeId != null)));
    expect(m.saved, sum(every) - sum(rows));
    expect(m.saved, greaterThan(0));
    final memory = memoryOf(l, Day.of(2026, 12, 24));
    if (memory != null) expect(memory.tx.day.dayOfMonth, 24);
  });

  test('a game gives one present a week', () async {
    var now = DateTime(2026, 12, 23, 20);
    final s = Store(AppDb(NativeDatabase.memory()), clock: () => now);
    addTearDown(s.db.close);
    expect(await s.gameGift('merge'), Treat.pot);
    expect(await s.gameGift('merge'), isNull);
    expect(await s.gameGift('slash'), Treat.kite);
    now = DateTime(2026, 12, 28, 9);
    expect(await s.gameGift('merge'), Treat.hatStraw);
  });

  test('jar: two of a size become the next size, and it fills up in the end', () {
    final jar = Jar(random: math.Random(3));
    addTearDown(jar.dispose);
    var steps = 0;
    while (!jar.full && steps++ < 60 * 400) {
      if (jar.ready) jar.drop(((steps ~/ 30) % 5 - 2) * 1.3);
      jar.tick(1 / 60);
      for (final b in jar.balls) {
        expect(b.body.position.x.abs(), lessThan(Jar.width / 2), reason: 'inside the glass');
        expect(b.body.position.y, lessThan(Jar.height));
      }
    }
    expect(jar.full, isTrue);
    expect(jar.merges, greaterThan(5));
    expect(jar.biggest, greaterThan(1));
  });

  test('slash: 45 seconds, bills count, savings coins cost two', () {
    final g = Slash(700, random: math.Random(1));
    var bills = 0, coins = 0;
    while (!g.over) {
      g.tick(1 / 60);
      if (g.flyers.isEmpty) continue;
      final f = g.flyers.first, before = g.score;
      g.begin();
      final hit = g.swipe(f.at - const Offset(0, 5), f.at + const Offset(0, 5));
      bills += hit.bills;
      coins += hit.coins;
      if (hit.coins == 1 && hit.bills == 0) expect(g.score, math.max(0, before - 2));
      if (hit.bills == 1 && hit.coins == 0) expect(g.score, before + 1);
    }
    expect(g.time, closeTo(45, .1));
    expect((g.cut, g.touched), (bills, coins));
    expect(bills, greaterThan(20));
    expect(g.swipe(Offset.zero, const Offset(300, 600)), (bills: 0, coins: 0));
  });

  test('slash: thrown things turn back below the score', () {
    for (final step in [1 / 120, 1 / 60, 1 / 30]) {
      final g = Slash(800, random: math.Random(4));
      var top = 800.0, wide = 0.0;
      while (!g.over) {
        g.tick(step);
        for (final f in g.flyers) {
          top = math.min(top, f.at.dy);
          wide = math.max(wide, (f.at.dx - 180).abs());
        }
      }
      expect(top, inInclusiveRange(800 * .15, 800 * .30), reason: 'step $step');
      expect(wide, lessThan(150));
    }
  });

  for (final (size, text) in [(const Size(320, 568), 1.0), (const Size(360, 640), 1.6), (const Size(412, 915), 1.0)]) {
    group('${size.width.round()} wide, text x$text', () {
      Future<Store> den(WidgetTester t) async {
        final s = await launch(t, size: size, text: text, before: fillDemo);
        await t.tap(find.bySemanticsLabel('Den'));
        await settle(t, 900);
        return s;
      }

      testWidgets('den, creature and hat', (t) async {
        final h = t.ensureSemantics(), s = await den(t);
        await t.scrollUntilVisible(find.bySemanticsLabel(RegExp('^Biri, Food')), 120, scrollable: find.byType(Scrollable).last);
        await t.ensureVisible(find.bySemanticsLabel(RegExp('^Biri, Food')));
        await settle(t);
        await t.tap(find.bySemanticsLabel(RegExp('^Biri, Food')), warnIfMissed: false);
        await settle(t, 800);
        expect(find.byType(CreaturePage), findsOneWidget);
        final l = (await t.runAsync(s.read))!;
        await t.fling(find.byType(Turntable), const Offset(90, 0), 500);
        await settle(t, 1500);
        await t.ensureVisible(find.bySemanticsLabel('Straw hat'));
        await settle(t);
        await t.tap(find.bySemanticsLabel('Straw hat'));
        await settle(t);
        expect(hatOf((await t.runAsync(s.read))!, 'biri'), 'hat_straw');
        await t.scrollUntilVisible(find.text('Eaten in all'), 100, scrollable: find.byType(Scrollable).last);
        expect(find.text(Money.format(lifetime(l, Cat.food))), findsOneWidget);
        h.dispose();
      });

      testWidgets('quiz to the end', (t) async {
        final h = t.ensureSemantics(), s = await den(t);
        await t.tap(find.bySemanticsLabel(RegExp('^Quiz')));
        await settle(t, 800);
        expect(find.byType(QuizPage), findsOneWidget);
        for (var i = 0; i < 3; i++) {
          final l = (await t.runAsync(s.read))!;
          final q = quizLeft(l, s.today).first;
          final pick = find.text(q.choices[q.answer].label).last;
          await t.ensureVisible(pick);
          await settle(t);
          await t.tap(pick);
          await settle(t, 600);
          expect(find.text(q.reveal), findsOneWidget);
          await t.tap(find.byWidgetPredicate((w) => w is Text && (w.data == 'Next' || w.data == 'See score')));
          await settle(t);
        }
        expect(find.text('3 of 3'), findsOneWidget);
        expect((await t.runAsync(s.read))!.quiz.length, 3);
        h.dispose();
      });

      testWidgets('games open and play', (t) async {
        final h = t.ensureSemantics();
        await den(t);
        await t.tap(find.bySemanticsLabel(RegExp('^Merge')));
        await settle(t, 900);
        expect(find.byType(MergePage), findsOneWidget);
        await t.tapAt(Offset(size.width / 2, size.height * .6));
        await settle(t, 1200);
        await t.tap(find.bySemanticsLabel('Back'));
        await settle(t, 800);
        await t.tap(find.bySemanticsLabel(RegExp('^Bill Slash')));
        await settle(t, 800);
        await t.tap(find.text('Start'));
        await settle(t, 2400);
        await t.dragFrom(Offset(20, size.height * .5), Offset(size.width - 40, 0));
        await run(t, 200);
        expect(find.byType(SlashPage), findsOneWidget);
        final game = t.widget<GameWidget<SlashGame>>(find.byWidgetPredicate((w) => w is GameWidget<SlashGame>)).game!;
        expect(game.rules.height, closeTo(size.height * 360 / size.width, 1), reason: 'the field fills the screen');
        // Back only pauses while a round is on.
        await t.binding.handlePopRoute();
        await settle(t);
        final held = game.rules.time;
        await run(t, 300);
        expect(game.rules.time, held);
        await t.tap(find.text('Continue'));
        await run(t, 300);
        expect(game.rules.time, greaterThan(held));
        expect(find.byType(SlashPage), findsOneWidget);
        await t.tap(find.bySemanticsLabel('Back'));
        await settle(t, 800);
        h.dispose();
      });

      testWidgets('movie plays through', (t) async {
        final h = t.ensureSemantics();
        await launch(t, size: size, text: text, before: fillDemo);
        await t.tap(find.bySemanticsLabel('Flow'));
        await settle(t, 1200);
        await t.tap(find.bySemanticsLabel(RegExp('^Movie')));
        await settle(t, 800);
        expect(find.byType(MoviePage), findsOneWidget);
        for (var i = 0; i < 6; i++) {
          await t.tapAt(Offset(size.width * .8, size.height * .5));
          await run(t, 400);
        }
        await settle(t);
        expect(find.text('Video'), findsOneWidget);
        expect(find.text('Picture'), findsOneWidget);
        h.dispose();
      });
    });
  }
}
