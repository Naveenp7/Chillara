import 'package:chillara/core/capture.dart';
import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/engine/safe.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// What happens to payments after Kotlin has read them.
void main() {
  final now = DateTime(2026, 12, 24, 13, 5);
  late Store s;
  setUp(() => s = Store(AppDb(NativeDatabase.memory()), clock: () => now));
  tearDown(() => s.db.close());

  Captured pay(String id, {int paise = 18000, bool out = true, String payee = 'Sree Krishna Bakery', String ref = '', String kind = 'NORMAL', DateTime? at, int? category, String account = '', double? lat, double? lng, bool online = false}) => Captured({
    'id': id, 'paise': paise, 'out': out, 'kind': kind, 'payee': payee, 'vpa': '', 'ref': ref, 'account': account, 'bank': 'SBI',
    'at': (at ?? now).millisecondsSinceEpoch, 'sms': false, 'online': online, 'taken': false, 'changed': false,
    'category': ?category, 'lat': ?lat, 'lng': ?lng,
  });

  test('unknown shop becomes a Mystery Egg and still counts as spent', () async {
    await s.capture(pay('a'));
    final l = await s.read();
    expect(l.asking.length, 1);
    expect(l.spent(l.txs), 18000);
  });

  test('the same capture twice is one payment', () async {
    await s.capture(pay('a'));
    await s.capture(pay('a', ref: '635912345678', account: '1234'));
    final t = (await s.read()).txs.single;
    expect(t.upiRef, '635912345678');
    expect(t.accountId, isNotNull);
  });

  test('a payment written by hand a minute earlier is the same one', () async {
    await s.add(Draft(paise: 18000, categoryId: Cat.food, at: now.subtract(const Duration(minutes: 1))));
    await s.capture(pay('a', ref: '635912345678'));
    await s.capture(pay('a', ref: '635912345678'));
    final l = await s.read();
    expect(l.txs.single.categoryId, Cat.food);
    expect(l.merchantName(l.txs.single), 'Sree Krishna Bakery');
  });

  test('two equal teas are two teas', () async {
    await s.add(Draft(paise: 1000, categoryId: Cat.tea, at: now.subtract(const Duration(minutes: 9))));
    await s.capture(pay('a', paise: 1000));
    await s.capture(pay('b', paise: 1000, at: now.add(const Duration(minutes: 20))));
    expect((await s.read()).txs.length, 3);
  });

  test('saves by itself only after two confirmations', () async {
    for (var i = 0; i < 2; i++) {
      final r = await s.capture(pay('$i', at: now.subtract(Duration(days: 5 - i))));
      expect(r!.category, isNull);
      await s.categorise(r.id, Cat.food);
    }
    expect((await s.capture(pay('x')))!.category, Cat.food);
    expect((await s.read()).asking, isEmpty);
  });

  test('money received is not income until answered', () async {
    await s.set('salaryPaise', 4000000);
    final r = await s.capture(pay('a', out: false, paise: 50000, payee: 'Anil K'));
    var l = await s.read();
    expect(l.asking.single.direction, 'in');
    expect(incomeIn(l, l.cycle(s.today)), 0);
    await s.edit(r!.id, const TransactionsCompanion(type: Value('income'), status: Value('done')));
    l = await s.read();
    expect(incomeIn(l, l.cycle(s.today)), 50000);
  });

  test('a refund goes back to the category that paid', () async {
    await s.capture(pay('a', payee: 'Amazon', paise: 50000, category: Cat.shopping, at: now.subtract(const Duration(days: 3))));
    await s.capture(pay('b', payee: 'Amazon', paise: 29900, out: false, kind: 'REFUND'));
    final l = await s.read();
    expect(l.asking, isEmpty);
    expect(l.byCategory(l.txs)[Cat.shopping], 20100);
  });

  test('moving money between my own accounts counts as nothing', () async {
    await s.capture(pay('a', ref: '111122223333', payee: 'Me'));
    await s.capture(pay('b', ref: '111122223333', payee: 'Me', out: false));
    final l = await s.read();
    expect(l.txs.map((t) => t.type).toSet(), {'transfer'});
    expect(l.spent(l.txs), 0);
    expect(l.asking, isEmpty);
  });

  test('a card bill does not count again when its purchases did', () async {
    await s.capture(pay('a', account: '9876', category: Cat.shopping, paise: 80000));
    await s.capture(pay('b', account: '9876', kind: 'CARD_BILL', paise: 80000, payee: '', at: now.add(const Duration(hours: 2))));
    final l = await s.read();
    expect(l.spent(l.txs), 80000);
  });

  test('a known commitment is paid', () async {
    final id = await s.saveCommitment(CommitmentsCompanion.insert(kind: 'subscription', name: 'Music India', amountPaise: 11900, dueRule: 'monthly:24', startDay: s.today.plus(-60), categoryId: const Value(Cat.subscriptions)));
    await s.capture(pay('a', payee: 'MUSIC INDIA', paise: 11900));
    final l = await s.read();
    expect(l.txs.single.commitmentId, id);
    expect(l.payments.single.commitmentId, id);
  });

  test('a place is reused nearby and remembered after two visits', () async {
    await s.capture(pay('a', lat: 10.0159, lng: 76.3419, at: now.subtract(const Duration(days: 2))));
    await s.capture(pay('b', lat: 10.01592, lng: 76.34192, at: now.subtract(const Duration(days: 1))));
    await s.capture(pay('c'));
    await s.capture(pay('d', payee: 'Flipkart', online: true, lat: 10.0159, lng: 76.3419, at: now.add(const Duration(hours: 1))));
    final l = await s.read();
    expect(l.places.length, 1);
    expect(l.txs.where((t) => t.placeId != null).length, 3);
  });

  test('a deleted payment stays deleted when its SMS arrives late', () async {
    final r = await s.capture(pay('a'));
    await s.remove(r!.id);
    expect(await s.capture(pay('a', ref: '635912345678')), isNull);
    expect((await s.read()).txs, isEmpty);
  });

  test('paused only when switched on and something is missing', () async {
    const all = CaptureStatus({'listener': true, 'sms': true});
    var l = await s.read();
    expect(all.paused(l, now), isFalse);
    await s.set('capture', true);
    await s.set('captureApps', 'com.phonepe.app');
    await s.set('captureSince', now.millisecondsSinceEpoch);
    l = await s.read();
    expect(all.paused(l, now), isFalse);
    expect(const CaptureStatus({}).paused(l, now), isTrue);
    expect(all.paused(l, now.add(const Duration(days: 8))), isTrue);
  });
}
