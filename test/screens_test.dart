import 'package:chillara/core/demo.dart';
import 'package:chillara/core/money/money.dart';
import 'package:chillara/engine/ledger.dart';
import 'package:chillara/engine/safe.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  testWidgets('World shows the engine number and the list edits it everywhere', (t) async {
    final handle = t.ensureSemantics();
    final s = await launch(t, before: fillDemo);
    final l = (await t.runAsync(s.read))!;
    final safe = safeToSpend(l, s.today);
    expect(find.bySemanticsLabel(RegExp('${RegExp.escape(Money.format(safe.safe))} safe today')), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Open payments list'));
    await run(t, 500);
    final first = l.txs.first;
    final row = find.byKey(ValueKey(first.id));
    await t.ensureVisible(row);
    await t.tap(row);
    await run(t, 500);
    await t.enterText(find.byType(TextField).first, '777');
    await t.tap(find.bySemanticsLabel('Save'));
    await settle(t, 600);
    final after = (await t.runAsync(s.read))!;
    expect(after.txs.firstWhere((x) => x.id == first.id).amountPaise, 77700);
    expect(after.spent(after.txs), l.spent(l.txs) + first.effect * (77700 - first.amountPaise));
    await run(t, 300);
    handle.dispose();
  });

  for (final (size, text) in [(const Size(320, 568), 1.0), (const Size(360, 640), 2.0), (const Size(412, 915), 2.0), (const Size(800, 1280), 1.0)]) {
    testWidgets('nothing overflows at $size, text x$text', (t) async {
      final handle = t.ensureSemantics();
      await launch(t, size: size, text: text, before: fillDemo);
      await t.tap(find.bySemanticsLabel('Add expense'));
      await run(t, 600);
      await keys(t, '9999999.99');
      await t.binding.handlePopRoute();
      await run(t, 600);
      await t.tap(find.bySemanticsLabel('Settings'));
      await run(t, 500);
      for (final page in ['Salary', 'EMIs & bills', 'Creatures & plans', 'Dream', 'UPI capture', 'Backup']) {
        final line = find.text(page);
        await t.scrollUntilVisible(line, 80, scrollable: find.byType(Scrollable).last);
        await t.ensureVisible(line);
        await t.pump();
        await t.tap(line);
        await run(t, 600);
        await t.binding.handlePopRoute();
        await run(t, 600);
      }
      handle.dispose();
    });
  }
}
