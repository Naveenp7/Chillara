import 'package:drift/drift.dart' show Value, BooleanExpressionOperators, ComparableExpr;

import '../engine/facts.dart';
import '../engine/ledger.dart';
import '../engine/day.dart';
import 'db/db.dart';
import 'store.dart';

/// Decorations that can be found. Cosmetic only, in a fixed order, never bought.
enum Treat {
  pot('Flower pot'), kite('Kite'), hatStraw('Straw hat', hat: true), lantern('Lantern'), football('Football'), boat('Little vallam'),
  hatParty('Party hat', hat: true), pinwheel('Pinwheel'), mushroom('Mushrooms'), hatBeanie('Beanie', hat: true), umbrella('Beach umbrella'),
  bench('Bench'), hatBow('Bow', hat: true), hatCrown('Crown', hat: true);

  const Treat(this.label, {this.hat = false});
  final String label;
  final bool hat;

  /// Sprite and database name.
  String get sprite => hat ? 'hat_${name.substring(3).toLowerCase()}' : name;

  static Treat? of(String sprite) => values.where((t) => t.sprite == sprite).firstOrNull;
}

/// What was inside: a decoration or a true little fact.
typedef Surprise = ({Treat? treat, String? fact});

/// Hat worn by a creature: 'hat:' and the sprite, in the settings.
String? hatOf(Ledger l, String sprite) => switch (l.settings['hat:$sprite']) { null || '' => null, final h => h };

extension Treats on Store {
  /// The next decoration not owned yet, given for [source]. Null when all are found.
  Future<Treat?> giveTreat(String source) => db.transaction(() async {
    final own = {for (final r in await db.select(db.rewards).get()) r.item};
    final next = Treat.values.where((t) => !own.contains(t.sprite)).firstOrNull;
    if (next == null) return null;
    await db.into(db.rewards).insert(RewardsCompanion.insert(item: next.sprite, source: source, day: today, placed: Value(!next.hat)));
    return next;
  });

  /// A game gives one present a week, for playing a round and not for a score.
  Future<Treat?> gameGift(String game) async {
    final had = await (db.select(db.rewards)..where((r) => r.source.equals('game:$game') & r.day.isBiggerOrEqualValue(today.monday))).get();
    return had.isEmpty ? giveTreat('game:$game') : null;
  }
}

/// Which surprise tonight brings. Decided by the date, not by chance.
bool factTonight(Ledger l, Day today) => facts(l, today).isNotEmpty && (today % 3 != 0 || l.rewards.length >= Treat.values.length);

String? factOf(Ledger l, Day today) {
  final f = facts(l, today);
  return f.isEmpty ? null : f[today % f.length];
}
