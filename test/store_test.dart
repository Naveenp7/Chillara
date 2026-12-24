import 'dart:io';

import 'package:chillara/core/backup.dart';
import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/open.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/day.dart';
import 'package:chillara/engine/garage.dart';
import 'package:chillara/engine/insights.dart';
import 'package:chillara/engine/ledger.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Store s;
  final clock = DateTime(2026, 6, 10, 18, 30);
  setUp(() => s = Store(AppDb(NativeDatabase.memory()), clock: () => clock));
  tearDown(() => s.db.close());

  test('starts with 13 categories', () async => expect((await s.read()).categories, hasLength(13)));

  test('add, edit, split, refund, delete and undo keep every total in step', () async {
    final a = (await s.add(const Draft(paise: 18000, categoryId: Cat.food, merchant: 'Sree Krishna Bakery')))!;
    var l = await s.read();
    expect(l.byCategory(l.txs), {Cat.food: 18000});
    expect(l.merchantName(l.txs.single), 'Sree Krishna Bakery');
    await s.split(a, {Cat.tea: 5000});
    l = await s.read();
    expect(l.byCategory(l.txs), {Cat.tea: 5000, Cat.food: 13000});
    await s.edit(a, const TransactionsCompanion(amountPaise: Value(20000)));
    l = await s.read();
    expect(l.byCategory(l.txs), {Cat.food: 20000}, reason: 'old split no longer fits');
    await s.add(const Draft(paise: 5000, type: 'refund', categoryId: Cat.food));
    expect((await s.read()).let((l) => l.spent(l.txs)), 15000);
    await s.remove(a);
    expect((await s.read()).let((l) => l.spent(l.txs)), -5000);
    await s.restore(a);
    expect((await s.read()).let((l) => l.spent(l.txs)), 15000);
    await s.undo(a);
    l = await s.read();
    expect(l.txs, hasLength(1));
    expect(l.xp.any((x) => x.key == 'log:$a'), false);
  });

  test('a split larger than the amount is refused', () async {
    final a = (await s.add(const Draft(paise: 100, categoryId: Cat.food)))!;
    expect(() => s.split(a, {Cat.tea: 101}), throwsArgumentError);
  });

  test('the same import twice changes nothing', () async {
    const d = Draft(paise: 100, categoryId: Cat.food, uniqueKey: 'sms:1');
    expect(await s.add(d), isNotNull);
    expect(await s.add(d), isNull);
    expect((await s.read()).txs, hasLength(1));
  });

  test('experience ignores the amount', () async {
    await s.add(const Draft(paise: 100, categoryId: Cat.food));
    await s.add(const Draft(paise: 10000000, categoryId: Cat.fuel));
    final l = await s.read();
    expect(xpOf(l, Cat.food), xpOf(l, Cat.fuel));
  });

  test('merchants learn, and a changed mind restarts the count', () async {
    for (final n in ['Lulu Mart', 'LULU  mart', 'lulu-mart']) {
      await s.add(Draft(paise: 100, categoryId: Cat.groceries, merchant: n));
    }
    var m = (await s.read()).merchants.values.single;
    expect((m.confirmations, m.defaultCategoryId), (3, Cat.groceries));
    await s.add(const Draft(paise: 100, categoryId: Cat.shopping, merchant: 'Lulu Mart'));
    m = (await s.read()).merchants.values.single;
    expect((m.confirmations, m.defaultCategoryId), (1, Cat.shopping));
  });

  test('paying an EMI splits it, and deleting the payment puts it back', () async {
    final c = await s.saveCommitment(CommitmentsCompanion.insert(kind: 'emi', name: 'Bike', amountPaise: 340000, dueRule: 'monthly:5', startDay: Day.of(2026, 6, 1),
        principalPaise: const Value(1000000), rateBp: const Value(1200), outstandingPaise: const Value(1000000), outstandingDay: Value(Day.of(2026, 6, 1))));
    final id = (await s.add(Draft(paise: 340000, categoryId: Cat.vehicle, commitmentId: c)))!;
    var l = await s.read();
    expect((l.payments.single.principalPaise, l.payments.single.interestPaise, l.payments.single.dueDay), (330000, 10000, Day.of(2026, 6, 5)));
    expect(loanView(l, l.commitments.single, s.today).outstanding, 670000);
    await s.remove(id);
    l = await s.read();
    expect(loanView(l, l.commitments.single, s.today).outstanding, 1000000);
    await s.restore(id);
    expect((await s.read()).payments, hasLength(1));
  });

  test('watch reports every change', () async {
    final seen = <int>[];
    final sub = s.watch().listen((l) => seen.add(l.txs.length));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await s.add(const Draft(paise: 100));
    await Future<void>.delayed(const Duration(milliseconds: 80));
    await sub.cancel();
    expect(seen.first, 0);
    expect(seen.last, 1);
  });

  test('backup round trip, wrong password, damage and CSV', () async {
    await s.add(Draft(paise: 18050, categoryId: Cat.food, merchant: '=Evil, "Cafe"', note: 'ചായ', at: DateTime(2026, 6, 9, 21, 5)));
    await s.set('payday', 28);
    final before = await s.read();
    final file = await makeBackup(s.db, 'തേങ്ങ 123');
    expect(String.fromCharCodes(file).contains('Evil'), false);
    final other = Store(AppDb(NativeDatabase.memory()));
    await other.add(const Draft(paise: 1));
    await expectLater(restoreBackup(other.db, file, 'nope'), throwsA(isA<WrongPassword>()));
    expect((await other.read()).txs, hasLength(1), reason: 'failure changes nothing');
    final broken = Uint8List.fromList(file)..[file.length ~/ 2] ^= 1;
    await expectLater(restoreBackup(other.db, broken, 'തേങ്ങ 123'), throwsA(isA<WrongPassword>()));
    await expectLater(restoreBackup(other.db, Uint8List(80), 'x'), throwsA(isA<BadBackup>()));
    await restoreBackup(other.db, file, 'തേങ്ങ 123');
    final after = await other.read();
    expect(after.txs, before.txs);
    expect(after.merchants, before.merchants);
    expect(after.settings, before.settings);
    expect(toCsv(after), contains('2026-06-09,21:05,expense,180.50,Food,"\'=Evil, ""Cafe""",ചായ,manual,'));
    await other.db.close();
  }, timeout: const Timeout(Duration(minutes: 1)));

  test('the file on disk is really encrypted', () async {
    final dir = await Directory.systemTemp.createTemp('chillara');
    final f = File('${dir.path}/x.db');
    final a = Store(AppDb(encrypted(f, 'a1b2', background: false)));
    await a.add(const Draft(paise: 100, merchant: 'SecretBakery'));
    await a.db.close();
    final raw = String.fromCharCodes(f.readAsBytesSync());
    expect(raw.startsWith('SQLite format 3'), false);
    expect(raw.contains('SecretBakery'), false);
    final wrong = AppDb(encrypted(f, 'ffff', background: false));
    await expectLater(wrong.select(wrong.merchants).get(), throwsA(anything));
    final again = Store(AppDb(encrypted(f, 'a1b2', background: false)));
    expect((await again.read()).txs, hasLength(1));
    await again.db.close();
    await dir.delete(recursive: true);
  });
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
