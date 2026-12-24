import 'package:chillara/core/db/seed.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/core/db/db.dart';
import 'package:chillara/features/add/add_overlay.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

Future<Store> open(WidgetTester t, {Size size = const Size(412, 915), bool calm = false, double text = 1}) async {
  final s = await launch(t, size: size, calm: calm, text: text);
  await t.tap(find.bySemanticsLabel('Add expense'));
  await run(t, 700);
  return s;
}

Future<List<Tx>> saved(WidgetTester t, Store s) async {
  await settle(t);
  return (await t.runAsync(s.read))!.txs;
}

const pile = Offset(206, 595);

void main() {
  testWidgets('tap to feed saves once, closes itself, and can be undone', (t) async {
    final handle = t.ensureSemantics();
    final s = await open(t);
    await keys(t, '180');
    expect(find.text('₹180'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Food, Biri'));
    await t.tap(find.bySemanticsLabel('Food, Biri'), warnIfMissed: false);
    final tx = (await saved(t, s)).single;
    expect((tx.amountPaise, tx.categoryId, tx.type), (18000, Cat.food, 'expense'));
    await run(t, 2600);
    expect(find.byType(AddOverlay), findsNothing);
    await t.tap(find.bySemanticsLabel('Undo ₹180 Food'));
    expect(await saved(t, s), isEmpty);
    handle.dispose();
  });

  testWidgets('a fling feeds the creature it is thrown at', (t) async {
    final s = await open(t);
    await keys(t, '500');
    await run(t, 500);
    // Far left creature is Fuel.
    await t.flingFrom(pile, const Offset(-150, -260), 1500);
    expect((await saved(t, s)).single.categoryId, Cat.fuel);
    await run(t, 2600);
    expect(find.byType(AddOverlay), findsNothing);
    await run(t, 6500);
  });

  testWidgets('dropping coins short saves nothing', (t) async {
    final s = await open(t);
    await keys(t, '20');
    await run(t, 400);
    await t.timedDragFrom(pile, const Offset(0, -40), const Duration(milliseconds: 600));
    await run(t, 600);
    expect(await saved(t, s), isEmpty);
    expect(find.byType(AddOverlay), findsOneWidget);
  });

  testWidgets('a swipe over the creatures shows the next four', (t) async {
    final handle = t.ensureSemantics();
    final s = await open(t);
    await keys(t, '99');
    expect(find.bySemanticsLabel('Shopping, Kavar'), findsNothing);
    await t.flingFrom(const Offset(300, 300), const Offset(-160, 0), 900);
    await run(t, 700);
    await t.tap(find.bySemanticsLabel('Shopping, Kavar'));
    expect((await saved(t, s)).single.categoryId, Cat.shopping);
    await run(t, 9500);
    handle.dispose();
  });

  testWidgets('no amount means nothing is saved', (t) async {
    final handle = t.ensureSemantics();
    final s = await open(t);
    await t.tap(find.bySemanticsLabel('Fuel, Theepori'));
    await run(t, 300);
    expect(await saved(t, s), isEmpty);
    handle.dispose();
  });

  testWidgets('tapping away right after feeding keeps the expense', (t) async {
    final handle = t.ensureSemantics();
    final s = await open(t);
    await keys(t, '45');
    await t.tap(find.bySemanticsLabel('Fuel, Theepori'));
    await t.pump(const Duration(milliseconds: 60));
    await t.tapAt(const Offset(206, 60));
    await run(t, 600);
    expect(find.byType(AddOverlay), findsNothing);
    expect((await saved(t, s)).single.amountPaise, 4500);
    await run(t, 6500);
    handle.dispose();
  });

  testWidgets('back closes the sheet without saving', (t) async {
    final s = await open(t);
    await keys(t, '45');
    await t.binding.handlePopRoute();
    await run(t, 700);
    expect(find.byType(AddOverlay), findsNothing);
    expect(await saved(t, s), isEmpty);
  });

  testWidgets('works with animations removed', (t) async {
    final handle = t.ensureSemantics();
    final s = await open(t, calm: true);
    await keys(t, '75');
    await t.tap(find.bySemanticsLabel('Food, Biri'));
    expect((await saved(t, s)).single.amountPaise, 7500);
    await run(t, 900);
    expect(find.byType(AddOverlay), findsNothing);
    await run(t, 6500);
    handle.dispose();
  });

  testWidgets('pasting two payments asks once and saves both', (t) async {
    final handle = t.ensureSemantics();
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async => c.method == 'Clipboard.getData' ? {'text': 'chaya 20, petrol 500'} : null,
    );
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final s = await open(t);
    await t.tap(find.bySemanticsLabel('Paste'));
    await run(t, 600);
    await t.tap(find.bySemanticsLabel('Add 2'));
    final all = await saved(t, s);
    expect({for (final x in all) x.categoryId: x.amountPaise}, {Cat.tea: 2000, Cat.fuel: 50000});
    await run(t, 4000);
    handle.dispose();
  });
}
