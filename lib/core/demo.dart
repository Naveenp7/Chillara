import 'dart:math';

import 'package:drift/drift.dart';

import '../engine/day.dart';
import '../engine/ledger.dart';
import 'db/db.dart';
import 'db/seed.dart';
import 'geo_ids.dart';
import 'store.dart';
import 'treats.dart';

/// 90 days of made-up life in its own database file. Never mixed with real data.
Future<void> fillDemo(Store s) async {
  if (await s.get('demoVersion') == '3') return;
  final r = Random(42);
  final today = s.today;
  final db = s.db;
  await db.transaction(() async {
    for (final t in db.allTables) {
      if (t.actualTableName != 'categories') await db.customStatement('DELETE FROM "${t.actualTableName}"');
    }
    for (final (k, v) in [('name', 'Naveen'), ('salaryPaise', 4500000), ('payday', 1), ('savingsPaise', 500000), ('onboarded', 1), ('demoVersion', 3)]) {
      await s.set(k, v);
    }
    const plans = {Cat.fuel: 3500, Cat.food: 5000, Cat.tea: 1500, Cat.groceries: 5500, Cat.vehicle: 5000, Cat.travel: 1500, Cat.shopping: 3000, Cat.bills: 1800, Cat.subscriptions: 700, Cat.health: 1000, Cat.fun: 1500, Cat.family: 3000};
    for (final e in plans.entries) {
      await (db.update(db.categories)..where((c) => c.id.equals(e.key))).write(CategoriesCompanion(planPaise: Value(e.value * 100)));
    }
    final places = <String, int>{};
    for (final (n, lat, lng) in [
      ('Kakkanad', 10.0159, 76.3419), ('Edappally', 10.0261, 76.3085), ('MG Road', 9.9700, 76.2850), ('Aluva', 10.1076, 76.3516),
      ('Thrissur', 10.5276, 76.2144), ('Alappuzha', 9.4981, 76.3388), ('Munnar', 10.0889, 77.0595), ('Kozhikode', 11.2588, 75.7804),
    ]) {
      places[n] = await db.into(db.places).insert(placeRow(lat, lng, label: n));
    }
    final bike = await s.saveCommitment(CommitmentsCompanion.insert(
      kind: 'emi', name: 'My scooter', amountPaise: 385000, dueRule: 'monthly:5', startDay: today.plus(-400), categoryId: const Value(Cat.vehicle),
      principalPaise: const Value(11000000), rateBp: const Value(975), outstandingPaise: const Value(7600000), outstandingDay: Value(today.plus(-95)), model: const Value('scooter')));
    final net = await s.saveCommitment(CommitmentsCompanion.insert(kind: 'bill', name: 'Home internet', amountPaise: 70700, dueRule: 'monthly:12', startDay: today.plus(-400), categoryId: const Value(Cat.bills)));
    final music = await s.saveCommitment(CommitmentsCompanion.insert(kind: 'subscription', name: 'Music', amountPaise: 11900, dueRule: 'monthly:18', startDay: today.plus(-400), categoryId: const Value(Cat.subscriptions)));
    await db.into(db.goals).insert(GoalsCompanion.insert(name: 'Ladakh ride', targetPaise: 6000000, createdDay: today.plus(-80)));

    DateTime at(Day d, int h, [int? m]) => DateTime(d.year, d.month, d.dayOfMonth, h, m ?? r.nextInt(60));
    Future<void> pay(Day d, int h, int rupees, int cat, String who, String? where, {int? due, bool online = false}) async {
      final t = at(d, h);
      if (t.isAfter(s.now())) return;
      await s.add(Draft(paise: rupees * 100, categoryId: cat, merchant: who, at: t, source: 'demo', placeId: places[where], commitmentId: due, online: online));
    }

    int rand(int a, int b) => a + r.nextInt(b - a + 1);
    String near() => ['Kakkanad', 'Kakkanad', 'Kakkanad', 'Edappally', 'Edappally', 'MG Road', 'Aluva'][r.nextInt(7)];
    for (var d = today.plus(-90); d <= today; d = d.plus(1)) {
      final wk = d.weekday;
      if (d.dayOfMonth == 1) await s.add(Draft(paise: 4500000, type: 'income', merchant: 'Salary', at: at(d, 10), source: 'demo'));
      if (d.dayOfMonth == 5) await pay(d, 9, 3850, Cat.vehicle, 'Scooter EMI', null, due: bike);
      if (d.dayOfMonth == 12) await pay(d, 20, 707, Cat.bills, 'Fibre Net', null, due: net, online: true);
      if (d.dayOfMonth == 18) await pay(d, 7, 119, Cat.subscriptions, 'Music', null, due: music, online: true);
      if (d.dayOfMonth == 3) await pay(d, 19, 2000, Cat.family, 'Amma', null);
      if (d.dayOfMonth == 2) await pay(d, 11, 3000, Cat.savings, 'Savings pot', null, online: true);
      if (r.nextInt(12) == 0) continue; // a quiet day
      if (wk <= 6) await pay(d, 16, rand(1, 4) * 10, Cat.tea, r.nextBool() ? 'Raju Tea Stall' : 'Kaapi Corner', near());
      if (r.nextInt(3) > 0) await pay(d, 13, rand(80, 220), Cat.food, ['Sree Krishna Bakery', 'Paragon', 'Thaal Meals'][r.nextInt(3)], near());
      if (wk == 6 || r.nextInt(9) == 0) await pay(d, 21, rand(250, 750), Cat.food, ['Biriyani House', 'Grill Town'][r.nextInt(2)], near());
      if (d % 6 == 0) await pay(d, 8, rand(3, 6) * 100, Cat.fuel, 'Highway Fuels', near());
      if (wk == 7) await pay(d, 11, rand(500, 1400), Cat.groceries, 'Lulu Mart', 'Edappally');
      if (r.nextInt(8) == 0) await pay(d, 18, rand(40, 160), Cat.travel, ['Metro', 'Auto stand', 'Parking'][r.nextInt(3)], near());
      if (r.nextInt(16) == 0) await pay(d, 22, rand(299, 1800), Cat.shopping, 'Online Bazaar', null, online: true);
      if (r.nextInt(20) == 0) await pay(d, 19, rand(120, 600), Cat.health, 'City Pharmacy', near());
      if (wk == 6 && r.nextInt(3) == 0) await pay(d, 18, rand(180, 520), Cat.fun, 'Cinema', 'Edappally');
    }
    for (final (ago, town) in [(64, 'Munnar'), (40, 'Alappuzha'), (22, 'Thrissur'), (9, 'Kozhikode')]) {
      final d = today.plus(-ago);
      await pay(d, 12, rand(200, 500), Cat.food, 'Hill Top Cafe', town);
      await pay(d, 15, rand(100, 300), Cat.travel, 'Ferry point', town);
    }
    // Three friends still owe their part of a dinner and a film.
    final bills = [for (final t in (await s.read()).txs) if (t.type == 'expense' && t.categoryId == Cat.food && t.amountPaise >= 25000 && t.day < today) t];
    await s.lend(bills[0].id, {'Rahul': bills[0].amountPaise ~/ 3, 'Anu': bills[0].amountPaise ~/ 3});
    await s.lend(bills[1].id, {'Rahul': bills[1].amountPaise ~/ 4, 'Vishnu': bills[1].amountPaise ~/ 4});
    if (s.now().hour >= 10) {
      await s.add(Draft(paise: 24000, merchant: 'VM TRADERS', at: at(today, 9, 5), source: 'demo', ask: true));
    }
    for (var i = 1; i < 12; i++) {
      if (i != 4) await db.into(db.reviews).insert(ReviewsCompanion.insert(day: Value(today.plus(-i))));
    }
    for (var i = 0; i < 9; i++) {
      await s.giveTreat('egg');
    }
    for (final (i, km) in [(88, 14200), (45, 15120), (3, 16030)]) {
      await db.into(db.odometer).insert(OdometerCompanion.insert(commitmentId: Value(bike), day: today.plus(-i), km: km));
    }
  });
}
