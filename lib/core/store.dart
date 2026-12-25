import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../engine/cycle.dart';
import '../engine/day.dart';
import '../engine/friends.dart';
import '../engine/garage.dart';
import '../engine/insights.dart';
import '../engine/emi.dart';
import '../engine/ledger.dart';
import '../engine/safe.dart';
import 'capture.dart';
import 'db/db.dart';
import 'db/seed.dart';
import 'geo_ids.dart';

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
      debts: await db.select(db.debts).get(),
      debtPayments: await db.select(db.debtPayments).get(),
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
    // Creatures grow from what I log, not from what the app adds.
    if (!d.ask && d.source != byItself) {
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
    if (t.type != old.type || t.amountPaise != old.amountPaise) {
      // Money back from a friend: the same shares, with the new amount.
      final back = await (db.select(db.debtPayments)..where((p) => p.transactionId.equals(id))).get();
      if (back.isNotEmpty) {
        await (db.delete(db.debtPayments)..where((p) => p.transactionId.equals(id))).go();
        if (t.type == 'refund') await _allocate(id, [for (final p in back) p.debtId], t.amountPaise);
      }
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
    await (db.delete(db.debtPayments)..where((p) => p.transactionId.equals(id))).go();
    await (db.delete(db.debts)..where((d) => d.transactionId.equals(id))).go();
    await (db.delete(db.xpEvents)..where((x) => x.key.isIn(['log:$id', 'cat:$id']))).go();
    await (db.delete(db.transactions)..where((t) => t.id.equals(id))).go();
  });

  // -------------------------------------------------------------- capture

  /// Same shop? One name starts with the other, or they share a long word.
  static bool similar(String a, String b) {
    final x = fold(a), y = fold(b);
    if (x.isEmpty || y.isEmpty || x == y) return true;
    final (s, l) = x.length <= y.length ? (x, y) : (y, x);
    if (s.length >= 4 && l.replaceAll(' ', '').startsWith(s.replaceAll(' ', ''))) return true;
    final words = x.split(' ').where((w) => w.length >= 4).toSet();
    return y.split(' ').any(words.contains);
  }

  static const _byHand = {'manual', 'voice', 'photo', 'paste', 'share'};

  /// Stores one captured payment, or adds its details to the entry it belongs to.
  /// Doing it twice changes nothing. Anything unsure is left as a Mystery Egg.
  Future<({int id, bool fresh, int? category})?> capture(Captured c) => db.transaction(() async {
    final key = 'cap:${c.id}';
    final dir = c.out ? 'out' : 'in';
    var old = await (db.select(db.transactions)..where((t) => t.uniqueKey.equals(key))).getSingleOrNull();
    if (old?.deletedAt != null) return null;

    if (old == null && c.ref.isNotEmpty) {
      final same = await (db.select(db.transactions)..where((t) => t.upiRef.equals(c.ref))).get();
      old = same.where((t) => t.direction == dir).firstOrNull;
      // Both ends of one payment are mine, so it is only moving between accounts.
      final other = same.where((t) => t.direction != dir && t.amountPaise == c.paise && t.deletedAt == null).firstOrNull;
      if (old == null && other != null) {
        await edit(other.id, const TransactionsCompanion(type: Value('transfer'), categoryId: Value(null), status: Value('done')));
        final id = await add(Draft(paise: c.paise, type: 'transfer', at: c.at, source: c.sms ? 'sms' : 'notification', upiRef: c.ref, uniqueKey: key, accountId: await _account(c)));
        if (id != null && c.out) await edit(id, const TransactionsCompanion(direction: Value('out')));
        return id == null ? null : (id: id, fresh: true, category: null);
      }
    }
    if (old == null) {
      // Written down by hand a moment ago?
      final at = c.at.millisecondsSinceEpoch;
      final near = await (db.select(db.transactions)..where(
        (t) => t.amountPaise.equals(c.paise) & t.direction.equals(dir) & t.deletedAt.isNull() & t.uniqueKey.isNull() & t.upiRef.isNull() & t.occurredAt.isBetweenValues(at - 180000, at + 180000),
      )).get();
      for (final t in near) {
        if (!_byHand.contains(t.source)) continue;
        final m = t.merchantId == null ? null : await (db.select(db.merchants)..where((x) => x.id.equals(t.merchantId!))).getSingleOrNull();
        // A friend's bank name may look nothing like the name I use.
        final friend = await (db.select(db.debtPayments)..where((p) => p.transactionId.equals(t.id))).get();
        if (friend.isNotEmpty || similar(m?.name ?? '', c.payee)) old = t;
      }
      old ??= await _addedFor(c, dir);
    }

    final place = await _placeFor(c);
    if (old != null) {
      if (old.deletedAt != null) return null;
      final merchant = old.merchantId ?? await merchantId(c.payee, online: c.online);
      await edit(old.id, TransactionsCompanion(
        merchantId: Value(merchant),
        upiRef: Value(old.upiRef ?? (c.ref.isEmpty ? null : c.ref)),
        accountId: Value(old.accountId ?? await _account(c)),
        placeId: Value(old.placeId ?? place),
        uniqueKey: Value(old.uniqueKey ?? key),
        // The bank knows the exact salary.
        amountPaise: old.source == byItself ? Value(c.paise) : const Value.absent(),
      ));
      if (old.status == 'ask' && c.type != null) await edit(old.id, TransactionsCompanion(type: Value(c.type!), status: const Value('done')));
      if (old.status == 'ask' && c.category != null) await categorise(old.id, c.category!);
      if (old.uniqueKey == null && old.type == 'expense') await _learn(merchant, old.categoryId);
      return (id: old.id, fresh: false, category: null);
    }

    var type = c.out ? 'expense' : (c.type ?? 'income');
    var category = c.category;
    int? commitment;
    final shop = await findMerchant(c.payee);
    var ask = c.out ? category == null : c.type == null;
    if (c.kind == 'CARD_BILL') {
      // The card's own purchases already count, so its bill must not.
      final cards = await (db.select(db.accounts)..where((a) => a.lastDigits.equals(c.account) & a.lastDigits.equals('').not())).get();
      final spent = cards.isEmpty ? null : await (db.select(db.transactions)..where((t) => t.accountId.isIn([for (final a in cards) a.id]) & t.type.equals('expense'))..limit(1)).getSingleOrNull();
      if (!c.out || spent != null) {
        type = 'transfer';
        ask = false;
      }
    } else if (c.out) {
      if (shop != null && shop.confirmations >= 2) category ??= shop.defaultCategoryId;
      for (final k in await (db.select(db.commitments)..where((x) => x.active.equals(true) & x.amountPaise.equals(c.paise))).get()) {
        if (c.payee.isEmpty || !similar(k.name, c.payee)) continue;
        commitment = k.id;
        category ??= k.categoryId;
      }
      ask = category == null;
    } else if (c.kind == 'REFUND' && shop != null) {
      final bought = await (db.select(db.transactions)
            ..where((t) => t.merchantId.equals(shop.id) & t.type.equals('expense') & t.deletedAt.isNull() & t.amountPaise.isBiggerOrEqualValue(c.paise))
            ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])
            ..limit(1))
          .getSingleOrNull();
      if (bought?.categoryId != null) {
        type = 'refund';
        category = bought!.categoryId;
        ask = false;
      }
    }
    final id = await add(Draft(
      paise: c.paise, type: type, categoryId: category, merchant: c.payee, at: c.at, commitmentId: commitment, ask: ask, online: c.online,
      source: c.imported ? 'import' : (c.sms ? 'sms' : 'notification'), upiRef: c.ref.isEmpty ? null : c.ref, uniqueKey: key,
      accountId: await _account(c), placeId: place,
    ));
    if (id == null) return null;
    if (type == 'transfer' && c.out) await edit(id, const TransactionsCompanion(direction: Value('out')));
    final merchant = (await tx(id))!.merchantId;
    if (c.lat != null && place != null && merchant != null) await _learnPlace(merchant, place);
    return (id: id, fresh: true, category: ask ? null : category);
  });

  /// An EMI, bill or salary the app already added, that this bank message is about.
  Future<Tx?> _addedFor(Captured c, String dir) async {
    if (c.kind == 'REFUND' || c.kind == 'CARD_BILL') return null;
    const near = 10 * 86400000;
    final at = c.at.millisecondsSinceEpoch;
    final added = await (db.select(db.transactions)
          ..where((t) => t.source.equals(byItself) & t.direction.equals(dir) & t.deletedAt.isNull() & t.uniqueKey.isNull() & t.upiRef.isNull() & t.occurredAt.isBetweenValues(at - near, at + near))
          ..orderBy([(t) => OrderingTerm(expression: t.occurredAt)]))
        .get();
    for (final t in added) {
      if (!c.out) {
        if (t.type == 'income' && likeSalary(c.paise, t.amountPaise)) return t;
        continue;
      }
      if (t.amountPaise != c.paise || t.commitmentId == null) continue;
      final k = await (db.select(db.commitments)..where((x) => x.id.equals(t.commitmentId!))).getSingleOrNull();
      if (k != null && (k.kind == 'emi' || similar(k.name, c.payee))) return t;
    }
    return null;
  }

  Future<int?> _account(Captured c) async {
    if (c.account.isEmpty) return null;
    final a = await (db.select(db.accounts)..where((x) => x.lastDigits.equals(c.account))).get();
    if (a.isNotEmpty) return a.first.id;
    return db.into(db.accounts).insert(AccountsCompanion.insert(label: c.bank, kind: 'bank', lastDigits: Value(c.account)));
  }

  /// Where this was paid: the fix taken then, or the shop's known place.
  Future<int?> _placeFor(Captured c) async {
    if (c.online) return null;
    if (c.lat != null) return placeAt(c.lat!, c.lng!, accuracy: c.accuracy, label: c.payee);
    final m = await findMerchant(c.payee);
    return m != null && !m.isOnline && m.placeConfirmations >= 2 ? m.defaultPlaceId : null;
  }

  /// The place within 60 m of this point, or a new one.
  Future<int> placeAt(double lat, double lng, {double accuracy = 0, String label = ''}) async {
    int? best;
    var near = 60.0;
    for (final p in await db.select(db.places).get()) {
      final d = metres(p.lat, p.lng, lat, lng);
      if (d <= near) {
        near = d;
        best = p.id;
      }
    }
    return best ?? await db.into(db.places).insert(placeRow(lat, lng, label: label, accuracy: accuracy));
  }

  Future<void> setPlace(int txId, int? placeId) => db.transaction(() async {
    await edit(txId, TransactionsCompanion(placeId: Value(placeId)));
    final t = await tx(txId);
    if (placeId != null && t?.merchantId != null) await _learnPlace(t!.merchantId!, placeId);
  });

  /// A whole district, for when only that much is known. Its middle is stored
  /// with an accuracy of 30 km, so it never becomes a hotspot.
  Future<int> roughPlace(String name, double x, double y) async {
    final old = await (db.select(db.places)..where((p) => p.districtCode.equals(name) & p.accuracy.equals(30000))).getSingleOrNull();
    if (old != null) return old.id;
    final lat = (2 * math.atan(math.exp(-y)) - math.pi / 2) * 180 / math.pi;
    return db.into(db.places).insert(placeRow(lat, x * 180 / math.pi, accuracy: 30000).copyWith(districtCode: Value(name)));
  }

  Future<void> setOnline(int merchantId, bool on) =>
      (db.update(db.merchants)..where((m) => m.id.equals(merchantId))).write(MerchantsCompanion(isOnline: Value(on)));

  Future<void> _learnPlace(int merchantId, int placeId) async {
    final m = await (db.select(db.merchants)..where((x) => x.id.equals(merchantId))).getSingle();
    await (db.update(db.merchants)..where((x) => x.id.equals(merchantId))).write(
      MerchantsCompanion(defaultPlaceId: Value(placeId), placeConfirmations: Value(m.defaultPlaceId == placeId ? m.placeConfirmations + 1 : 1)),
    );
  }

  // -------------------------------------------------------------- friends

  /// Who owes what for one payment. Replaces what was said before, except
  /// shares that already brought money back.
  Future<void> lend(int txId, Map<String, int> shares) => db.transaction(() async {
    final t = (await tx(txId))!;
    final old = await (db.select(db.debts)..where((d) => d.transactionId.equals(txId))).get();
    final paid = {for (final p in await db.select(db.debtPayments).get()) p.debtId};
    final kept = [for (final d in old) if (paid.contains(d.id) || d.closedDay != null) d];
    final sum = shares.values.fold(0, (a, b) => a + b) + kept.fold(0, (a, d) => a + d.amountPaise);
    if (sum > t.amountPaise || shares.entries.any((e) => e.value <= 0 || e.key.trim().isEmpty)) throw ArgumentError('shares exceed the amount');
    for (final d in old) {
      if (!kept.contains(d)) await (db.delete(db.debts)..where((x) => x.id.equals(d.id))).go();
    }
    for (final e in shares.entries) {
      await db.into(db.debts).insert(DebtsCompanion.insert(friend: e.key.trim(), amountPaise: e.value, transactionId: txId, createdDay: t.day));
    }
  });

  /// Money came back. It lowers the spending it belonged to, so it is a
  /// return and not income. [txId] is an incoming payment that is already
  /// here; without one, a new entry is made. Returns the entry.
  Future<int> repay(String friend, List<int> debtIds, int paise, {int? txId}) => db.transaction(() async {
    final l = await read();
    final debts = [for (final id in debtIds) l.debts.firstWhere((d) => d.id == id)];
    final left = debts.fold(0, (s, d) => s + leftOf(l, d));
    if (paise <= 0 || paise > left) throw ArgumentError('more than is owed');
    // Every creature gets its own share back.
    final back = <int?, int>{};
    var rest = paise;
    for (final d in debts) {
      final part = math.min(rest, leftOf(l, d));
      if (part <= 0) continue;
      final cat = l.txs.where((t) => t.id == d.transactionId).firstOrNull?.categoryId;
      back[cat] = (back[cat] ?? 0) + part;
      rest -= part;
    }
    final main = back.keys.firstWhere((k) => k != null, orElse: () => null);
    final id = txId ?? (await add(Draft(paise: paise, type: 'refund', categoryId: main, merchant: friend)))!;
    if (txId != null) await edit(id, TransactionsCompanion(type: const Value('refund'), categoryId: Value(main), status: const Value('done')));
    await split(id, {for (final e in back.entries) if (e.key != null && e.key != main) e.key!: e.value});
    await _allocate(id, debtIds, paise);
    return id;
  });

  Future<void> _allocate(int txId, List<int> debtIds, int paise) async {
    final l = await read();
    var rest = paise;
    for (final id in debtIds) {
      final d = l.debts.where((d) => d.id == id).firstOrNull;
      final part = d == null ? 0 : math.min(rest, leftOf(l, d));
      if (part <= 0) continue;
      await db.into(db.debtPayments).insert(DebtPaymentsCompanion.insert(debtId: id, transactionId: txId, amountPaise: part));
      rest -= part;
    }
  }

  /// Takes back [repay]. An entry that was here before becomes income again.
  Future<void> unpay(int txId, {required bool wasHere}) => db.transaction(() async {
    if (!wasHere) return undo(txId);
    await (db.delete(db.splitItems)..where((s) => s.transactionId.equals(txId))).go();
    await edit(txId, const TransactionsCompanion(type: Value('income'), categoryId: Value(null)));
  });

  /// Stops asking for it, or starts again.
  Future<void> letGo(List<int> debtIds, {bool back = false}) =>
      (db.update(db.debts)..where((d) => d.id.isIn(debtIds))).write(DebtsCompanion(closedDay: Value(back ? null : today)));

  // ----------------------------------------------------------- commitments

  Future<void> _payCommitment(int txId, int commitmentId, int paise, Day on) async {
    final c = await (db.select(db.commitments)..where((x) => x.id.equals(commitmentId))).getSingleOrNull();
    if (c == null) return;
    final pays = await (db.select(db.commitmentPayments)..where((p) => p.commitmentId.equals(commitmentId))).get();
    // The nearest unpaid due day, from one month back to one month ahead.
    final due = dueDays(c.dueRule, on.plus(-31), on.plus(31)).where((d) => d >= c.startDay && !duePaid(c, pays, d)).toList()
      ..sort((a, b) => (a - on).abs().compareTo((b - on).abs()));
    final left = outstandingNow(c, pays);
    // A small amount is an extra payment, unless it is the last bit of the loan.
    final extra = due.isEmpty || (c.kind == 'emi' && paise * 2 < c.amountPaise && (left == null || paise < left));
    final parts = extra && c.kind == 'emi' && left != null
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

  /// A meter only counts up, so a smaller number than before is refused.
  Future<bool> addOdometer(int commitmentId, int km) => db.transaction(() async {
    final old = await (db.select(db.odometer)..where((o) => o.commitmentId.equals(commitmentId))).get();
    if (km <= 0 || old.any((o) => o.day < today && o.km > km)) return false;
    // A second reading on one day corrects the first.
    await (db.delete(db.odometer)..where((o) => o.commitmentId.equals(commitmentId) & o.day.equals(today))).go();
    await db.into(db.odometer).insert(OdometerCompanion.insert(commitmentId: Value(commitmentId), day: today, km: km));
    return true;
  });

  /// Adds the salary, EMIs and bills whose day has come, also for days the app
  /// was not opened. Each day is looked at once, so a deleted one stays deleted.
  /// Returns what was added.
  Future<List<({String name, int paise})>> catchUp() => db.transaction(() async {
    var l = await read();
    final out = <({String name, int paise})>[];
    if (!l.flag('onboarded') || l.settings.containsKey('demoVersion')) return out;
    // Where to start: after the last look, or with this cycle the first time.
    Day after(String key) => switch (int.tryParse(l.settings[key] ?? '')) {
      null => l.cycle(today).start,
      final last => Day(last > today ? today : last).plus(1),
    };
    DateTime on(Day d) => d == today ? now() : DateTime(d.year, d.month, d.dayOfMonth, 9);

    final salary = l.salaryPaise;
    if (salary == 0 || !l.flag('autoSalary', true)) {
      await set('autoSalaryDay', null);
    } else {
      final first = !l.settings.containsKey('autoSalaryDay');
      for (final d in dueDays(salaryRule(l), after('autoSalaryDay'), today)) {
        final there = l.between(d - 7, d + 10).where((t) => t.type == 'income' && likeSalary(t.amountPaise, salary)).firstOrNull;
        if (there != null) {
          if (there.status == 'ask') await edit(there.id, const TransactionsCompanion(status: Value('done')));
        } else if (!first || incomeIn(l, l.cycle(d)) * 2 < salary) {
          await add(Draft(paise: salary, type: 'income', merchant: 'Salary', at: on(d), source: byItself));
          out.add((name: 'Salary', paise: salary));
        }
      }
      await set('autoSalaryDay', today);
    }

    for (final c in l.commitments) {
      final key = 'autoDay:${c.id}';
      if (!c.active || !addsItself(l, c)) {
        await set(key, null);
        continue;
      }
      for (final d in dueDays(c.dueRule, after(key), today)) {
        if (d < c.startDay || (c.endDay != null && d > c.endDay!)) continue;
        final pays = await (db.select(db.commitmentPayments)..where((p) => p.commitmentId.equals(c.id))).get();
        final left = outstandingNow(c, pays);
        if (duePaid(c, pays, d) || left == 0) continue;
        // The last instalment is only what is left.
        final last = left == null ? c.amountPaise : left + monthInterest(left, c.rateBp!);
        final paise = last < c.amountPaise ? last : c.amountPaise;
        // Already here, but nobody said it was this one.
        l = await read();
        final there = l.between(d - 7, d + 10).where((t) => t.type == 'expense' && t.commitmentId == null && t.amountPaise == paise && (c.kind == 'emi' || similar(c.name, l.merchantName(t)))).firstOrNull;
        if (there != null) {
          await edit(there.id, TransactionsCompanion(commitmentId: Value(c.id), categoryId: Value(there.categoryId ?? c.categoryId), status: const Value('done')));
        } else {
          await add(Draft(paise: paise, categoryId: c.categoryId, merchant: c.name, at: on(d), commitmentId: c.id, source: byItself));
          out.add((name: c.name, paise: paise));
        }
      }
      await set(key, today);
    }
    return out;
  });

  /// Marks what the app added on its day.
  static const byItself = 'auto';

  /// EMIs and subscriptions leave by themselves; bills change, so they ask first.
  static bool addsItself(Ledger l, Commitment c) => l.flag('auto:${c.id}', c.kind != 'bill');

  /// A new salary also corrects this cycle's own entry, unless it was changed by hand.
  Future<void> setSalary(int paise) => db.transaction(() async {
    final l = await read(), old = l.salaryPaise;
    await set('salaryPaise', paise);
    if (paise == 0 || paise == old) return;
    for (final t in l.inCycle(l.cycle(today))) {
      if (t.source == byItself && t.type == 'income' && t.uniqueKey == null && t.amountPaise == old) await edit(t.id, TransactionsCompanion(amountPaise: Value(paise)));
    }
  });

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

  /// One answered quiz question. A small reward for playing, right or wrong.
  Future<void> answered(String questionKey, bool correct) => db.transaction(() async {
    await db.into(db.quizHistory).insert(QuizHistoryCompanion.insert(questionKey: questionKey, day: today, correct: correct));
    await xp('quiz:$today', null, 3);
  });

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
