import 'package:chillara/core/demo.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

/// Every main screen: controls have names, are big enough to hit, and text
/// stands out from what is behind it.
void main() {
  final wrong = <String>[];
  setUp(wrong.clear);
  setUpAll(() async {
    // The usual test font is twice as wide as ours and would shrink buttons.
    for (final (family, file) in [('Baloo', 'BalooChettan2'), ('Manrope', 'Manrope')]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });
  Future<void> audit(WidgetTester t, String name) async {
    final bad = <String>[];
    for (final g in [androidTapTargetGuideline, labeledTapTargetGuideline]) {
      final r = await g.evaluate(t);
      if (!r.passed) bad.add(r.reason ?? '$g');
    }
    if (bad.isNotEmpty) wrong.add('== $name\n${bad.join('\n')}');
  }

  testWidgets('places', (t) async {
    final h = t.ensureSemantics();
    await launch(t, size: const Size(360, 740), before: fillDemo);
    await audit(t, 'World');
    for (final p in ['Map', 'Flow', 'Den']) {
      await t.tap(find.bySemanticsLabel(p));
      await settle(t, 1200);
      await audit(t, p);
    }
    expect(wrong.join('\n'), '');
    h.dispose();
  });

  testWidgets('adding', (t) async {
    final h = t.ensureSemantics();
    await launch(t, size: const Size(360, 740), before: fillDemo);
    await t.tap(find.bySemanticsLabel(RegExp('^Add')).first);
    await settle(t, 900);
    await audit(t, 'Add');
    expect(wrong.join('\n'), '');
    h.dispose();
  });

  testWidgets('settings pages', (t) async {
    final h = t.ensureSemantics();
    await launch(t, size: const Size(360, 740), before: fillDemo);
    await t.tap(find.bySemanticsLabel('Settings'));
    await settle(t, 900);
    await audit(t, 'Settings');
    for (final p in ['EMIs & bills', 'Creatures & plans', 'UPI capture', 'Reminders & widgets', 'Backup', 'Festivals', 'Gemini AI']) {
      await t.ensureVisible(find.text(p));
      await settle(t);
      await t.tap(find.text(p));
      await settle(t, 900);
      await audit(t, p);
      await t.tap(find.bySemanticsLabel('Back').last);
      await settle(t, 700);
    }
    expect(wrong.join('\n'), '');
    h.dispose();
  });
}
