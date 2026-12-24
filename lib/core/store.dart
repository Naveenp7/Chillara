import 'dart:async';

import 'package:drift/drift.dart';

import '../engine/cycle.dart';
import '../engine/day.dart';
import '../engine/garage.dart';
import '../engine/insights.dart';
import '../engine/ledger.dart';
import 'db/db.dart';
import 'db/seed.dart';

/// What the add sheet, the parser and imports hand over.
class Draft {
  const Draft({
    required this.paise,
    this.type = 'expense',
    this.categoryId,
    this.merchant = '',
    this.note = '',
    this.at,
    this.source = 'manual',
    this.upiRef,
    this.accountId,
    this.placeId,
    this.commitmentId,
    this.uniqueKey,
    this.ask = false,
    this.online = false,
  });

  final int paise;
  final String type;
  final int? categoryId;
  final String merchant;
  final String note;

  /// Wall-clock moment; now if null.
  final DateTime? at;
  final String source;
  final String? upiRef;
  final int? accountId;
  final int? placeId;
  final int? commitmentId;
  final String? uniqueKey;
  final bool ask;
  final bool online;

  Draft copyWith({int? paise, String? type, int? categoryId, String? merchant, String? note, DateTime? at, bool? ask}) => Draft(
    paise: paise ?? this.paise,
    type: type ?? this.type,
    categoryId: categoryId ?? this.categoryId,
    merchant: merchant ?? this.merchant,
    note: note ?? this.note,
    at: at ?? this.at,
    source: source,
    upiRef: upiRef,
    accountId: accountId,
    placeId: placeId,
    commitmentId: commitmentId,
    uniqueKey: uniqueKey,
    ask: ask ?? this.ask,
    online: online,
  );
}

/// The only way in and out of the database.
class Store {
  Store(this.db, {DateTime Function()? clock}) : now = clock ?? DateTime.now;

  final AppDb db;
  final DateTime Function() now;

  Day get today => Day.from(now());

  // ------------------------------------------------------------- reading

  Future<Ledger> read() => db.transaction(() async {
    return Ledger(
      txs: await db.select(db.transactions).get(),
      splits: await db.select(db.splitItems).get(),
      categories: await (db.select(db.categories)..orderBy([(c) => OrderingTerm(expression: c.sort)])).get(),
      merchants: await db.select(db.merchants).get(),
      places: await db.select(db.places).get(),
      accounts: await db.select(db.accounts).get(),
      commitments: await db.select(db.commitments).get(),
      payments: await db.select(db.commitmentPayments).get(),
      cycles: await db.select(db.cycles).get(),
      goals: await db.select(db.goals).get(),
      xp: await db.select(db.xpEvents).get(),
      rewards: await db.select(db.rewards).get(),
      quiz: await db.select(db.quizHistory).get(),
      reviews: {for (final r in await db.select(db.reviews).get()) r.day},
      odometer: await db.select(db.odometer).get(),
      settings: {for (final s in await db.select(db.settings).get()) s.key: s.value},
    );
  });

  /// A fresh Ledger now and after every change.
  Stream<Ledger> watch() {
    late final StreamController<Ledger> out;
    StreamSubscription<Object?>? sub;
    var busy = false, again = false;
    Future<void> push() async {
      if (busy) {
        again = true;
        return;
      }
      busy = true;
      try {
        do {
          again = false;
          final l = await read();
          if (!out.isClosed) out.add(l);
        } while (again);
      } catch (e, s) {
        if (!out.isClosed) out.addError(e, s);
      } finally {
        busy = false;
      }
    }

    out = StreamController(
      onListen: () {
        sub = db.tableUpdates().listen((_) => push());
        push();
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  // ------------------------------------------------------------- settings

  Future<void> set(String key, Object? value) async {
    if (value == null) {
      await (db.delete(db.settings)..where((s) => s.key.equals(key))).go();
      return;
    }
    final v = value is bool ? (value ? '1' : '0') : '$value';
    await db.into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: v));
  }

  Future<String?> get(String key) async =>
      (await (db.select(db.settings)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  // --------------------------------------------------------- transactions

  static String fold(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u0D00-\u0D7F]+'), ' ').trim();

  Future<Merchant?> findMerchant(String name) async {
    final f = fold(name);
    if (f.isEmpty) return null;
    for (final m in await db.select(db.merchants).get()) {
      if (fold(m.name) == f || m.aliases.split('|').contains(f)) return m;
    }
    return null;
  }

  Future<int?> merchantId(String name, {bool online = false}) async {
    if (name.trim().isEmpty) return null;
    final m = await findMerchant(name);
    if (m != null) return m.id;
    return db.into(db.merchants).insert(MerchantsCompanion.insert(name: name.trim(), isOnline: Value(online)));
  }

  /// Returns the row id, or null when this exact import already exists.
  Future<int?> add(Draft d) => db.transaction(() async {
    assert(d.paise > 0);
    if (d.uniqueKey != null) {
      final dup = await (db.select(db.transactions)..where((t) => t.uniqueKey.equals(d.uniqueKey!))).getSingleOrNull();
      if (dup != null) return null;
    }
    final at = d.at ?? now();
    final stamp = now().millisecondsSinceEpoch;
    final merchant = await merchantId(d.merchant, online: d.online);
    final id = await db.into(db.transactions).insert(
      TransactionsCompanion.insert(
        amountPaise: d.paise,
        direction: d.type == 'expense' ? 'out' : 'in',
        type: d.type,
        categoryId: Value(d.categoryId),
        merchantId: Value(merchant),
        accountId: Value(d.accountId),
        occurredAt: at.millisecondsSinceEpoch,
        tzOffset: at.timeZoneOffset.inMinutes,
        source: Value(d.source),
        upiRef: Value(d.upiRef),
        placeId: Value(d.placeId),
        commitmentId: Value(d.commitmentId),
        note: Value(d.note),
        status: Value(d.ask ? 'ask' : 'done'),
        uniqueKey: Value(d.uniqueKey),
        createdAt: stamp,
        updatedAt: stamp,
      ),
    );
    if (d.commitmentId != null && d.type == 'expense') await _payCommitment(id, d.commitmentId!, d.paise, Day.from(at));
    if (!d.ask) {
      await xp('log:$id', d.categoryId, 5);
      if (d.type == 'expense') await _learn(merchant, d.categoryId);
    }
    return id;
  });

  Future<Tx?> tx(int id) => (db.select(db.transactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> edit(int id, TransactionsCompanion change) => db.transaction(() async {
    final old = await tx(id);
    await (db.update(db.transactions)..where((t) => t.id.equals(id))).write(change.copyWith(updatedAt: Value(now().millisecondsSinceEpoch)));
    final t = await tx(id);
    if (old == null || t == null) return;
    // Splits no longer fit a changed amount.
    if (t.amountPaise != old.amountPaise) await (db.delete(db.splitItems)..where((s) => s.transactionId.equals(id))).go();
    if (t.commitmentId != old.commitmentId || t.amountPaise != old.amountPaise || t.type != old.type) {
      await (db.delete(db.commitmentPayments)..where((p) => p.transactionId.equals(id))).go();
      if (t.commitmentId != null && t.type == 'expense') await _payCommitment(id, t.commitmentId!, t.amountPaise, t.day);
    }
  });

  /// Answers a Mystery Egg or changes a category.
  Future<void> categorise(int id, int categoryId) => db.transaction(() async {
    final t = await tx(id);
    if (t == null) return;
    await edit(id, TransactionsCompanion(categoryId: Value(categoryId), status: const Value('done')));
    await xp('cat:$id', categoryId, 3);
    if (t.type == 'expense') await _learn(t.merchantId, categoryId);
  });

  /// Counts confirmations; a changed mind starts the count again.
  Future<void> _learn(int? merchantId, int? categoryId) async {
    if (merchantId == null || categoryId == null) return;
    final m = await (db.select(db.merchants)..where((x) => x.id.equals(merchantId))).getSingle();
    final same = m.defaultCategoryId == categoryId;
    await (db.update(db.merchants)..where((x) => x.id.equals(merchantId))).write(
      MerchantsCompanion(defaultCategoryId: Value(categoryId), confirmations: Value(same ? m.confirmations + 1 : 1)),
    );
  }

  Future<void> split(int id, Map<int, int> parts) => db.transaction(() async {
    final t = (await tx(id))!;
    final sum = parts.values.fold(0, (a, b) => a + b);
    if (sum > t.amountPaise || parts.values.any((v) => v <= 0)) throw ArgumentError('parts exceed the amount');
    await (db.delete(db.splitItems)..where((s) => s.transactionId.equals(id))).go();
    for (final e in parts.entries) {
      await db.into(db.splitItems).insert(SplitItemsCompanion.insert(transactionId: id, categoryId: e.key, amountPaise: e.value));
    }
    await (db.update(db.transactions)..where((x) => x.id.equals(id))).write(TransactionsCompanion(updatedAt: Value(now().millisecondsSinceEpoch)));
  });

  Future<void> remove(int id) => db.transaction(() async {
    await edit(id, TransactionsCompanion(deletedAt: Value(now().millisecondsSinceEpoch)));
    await (db.delete(db.commitmentPayments)..where((p) => p.transactionId.equals(id))).go();
  });

  Future<void> restore(int id) => db.transaction(() async {
    await edit(id, const TransactionsCompanion(deletedAt: Value(null)));
    final t = await tx(id);
    if (t?.commitmentId != null && t!.type == 'expense') await _payCommitment(id, t.commitmentId!, t.amountPaise, t.day);
  });

  /// Undo of a brand new entry: gone for good, with its experience.
  Future<void> undo(int id) => db.transaction(() async {
    await (db.delete(db.commitmentPayments)..where((p) => p.transactionId.equals(id))).go();
    await (db.delete(db.splitItems)..where((s) => s.transactionId.equals(id))).go();
    await (db.delete(db.xpEvents)..where((x) => x.key.isIn(['log:$id', 'cat:$id']))).go();
    await (db.delete(db.transactions)..where((t) => t.id.equals(id))).go();
  });

  // ----------------------------------------------------------- commitments

  Future<void> _payCommitment(int txId, int commitmentId, int paise, Day on) async {
    final c = await (db.select(db.commitments)..where((x) => x.id.equals(commitmentId))).getSingleOrNull();
    if (c == null) return;
    final pays = await (db.select(db.commitmentPayments)..where((p) => p.commitmentId.equals(commitmentId))).get();
    final paid = {for (final p in pays) if (!p.extra) p.dueDay};
    // The nearest unpaid due day, from one month back to one month ahead.
    final due = dueDays(c.dueRule, on.plus(-31), on.plus(31)).where((d) => d >= c.startDay && !paid.contains(d)).toList()
      ..sort((a, b) => (a - on).abs().compareTo((b - on).abs()));
    final extra = due.isEmpty || (c.kind == 'emi' && paise * 2 < c.amountPaise);
    final parts = extra && c.kind == 'emi' && outstandingNow(c, pays) != null
        ? (principal: paise, interest: 0)
        : splitEmi(c, pays, paise);
    await db.into(db.commitmentPayments).insert(
      CommitmentPaymentsCompanion.insert(
        commitmentId: commitmentId,
        transactionId: Value(txId),
        amountPaise: paise,
        principalPaise: Value(parts?.principal),
        interestPaise: Value(parts?.interest),
        dueDay: extra ? on : due.first,
        extra: Value(extra),
      ),
    );
  }

  Future<int> saveCommitment(CommitmentsCompanion c) async {
    if (c.id.present) {
      await (db.update(db.commitments)..where((x) => x.id.equals(c.id.value))).write(c);
      return c.id.value;
    }
    return db.into(db.commitments).insert(c);
  }

  // ---------------------------------------------------------- experience

  Future<void> xp(String key, int? categoryId, int points) => db.into(db.xpEvents).insert(
    XpEventsCompanion.insert(key: key, categoryId: Value(categoryId), points: points, day: today),
    mode: InsertMode.insertOrIgnore,
  );

  Future<void> tuckIn() => db.transaction(() async {
    await db.into(db.reviews).insert(ReviewsCompanion.insert(day: Value(today)), mode: InsertMode.insertOrIgnore);
    await xp('tuck:$today', null, 2);
  });

  /// Rewards for finished cycles that stayed inside the plan. Safe to repeat.
  Future<void> closeCycles() async {
    final l = await read();
    final first = firstDay(l);
    if (first == null) return;
    var c = previousCycle(l.cycle(today), l.payday);
    for (var i = 0; i < 3 && c.start >= first; i++) {
      for (final cat in l.categories) {
        if (cat.planPaise > 0 && cat.id != Cat.savings && spentOn(l, cat.id, c) <= cat.planPaise) {
          await xp('plan:${c.start}:${cat.id}', cat.id, 40);
        }
      }
      c = previousCycle(c, l.payday);
    }
  }
}
