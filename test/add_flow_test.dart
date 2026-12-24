import 'package:chillara/features/add/add_overlay.dart';
import 'package:chillara/features/shell/shell.dart';
import 'package:chillara/features/stage/day_log.dart';
import 'package:chillara/creatures/atlas.dart';
import 'package:chillara/creatures/cast.dart';
import 'package:chillara/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Springs and sprites run on tickers, so advance real frames.
Future<void> run(WidgetTester t, int ms) async {
  for (var i = 0; i < ms; i += 16) {
    await t.pump(const Duration(milliseconds: 16));
  }
}

Future<DayLog> open(WidgetTester t, {Size size = const Size(412, 915), bool calm = false, double text = 1}) async {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = text;
  t.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: calm);
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  await t.runAsync(AtlasStore.instance.init);
  final log = DayLog();
  await t.pumpWidget(ChillaraApp(home: Shell(log: log)));
  await run(t, 100);
  await t.tap(find.bySemanticsLabel('Add expense'));
  await run(t, 700);
  return log;
}

Future<void> keys(WidgetTester t, String s) async {
  for (final k in s.split('')) {
    await t.tap(find.descendant(of: find.byType(AddOverlay), matching: find.text(k)));
    await t.pump(const Duration(milliseconds: 30));
  }
}

const pile = Offset(206, 580);

void main() {
  testWidgets('tap to feed logs once, closes itself, and can be undone', (t) async {
    final handle = t.ensureSemantics();
    final log = await open(t);
    await keys(t, '180');
    expect(find.text('₹180'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Food, Biri'));
    await t.tap(find.bySemanticsLabel('Food, Biri'), warnIfMissed: false);
    expect(log.items.single.paise, 18000);
    expect(log.items.single.who, Cast.biri);
    await run(t, 2600);
    expect(find.byType(AddOverlay), findsNothing);
    await t.tap(find.bySemanticsLabel('Undo ₹180 Food'));
    await run(t, 400);
    expect(log.items, isEmpty);
    handle.dispose();
  });

  testWidgets('a fling up and left feeds the left creature', (t) async {
    final log = await open(t);
    await keys(t, '500');
    await run(t, 500);
    await t.flingFrom(pile, const Offset(-90, -200), 1500);
    expect(log.items.single.who, Cast.theepori);
    expect(log.items.single.paise, 50000);
    await run(t, 2600);
    expect(find.byType(AddOverlay), findsNothing);
  });

  testWidgets('a fling up and right feeds the right creature', (t) async {
    final log = await open(t);
    await keys(t, '20');
    await run(t, 500);
    await t.flingFrom(pile, const Offset(90, -200), 1500);
    expect(log.items.single.who, Cast.biri);
    await run(t, 2600);
  });

  testWidgets('dropping coins short logs nothing', (t) async {
    final log = await open(t);
    await keys(t, '20');
    await run(t, 400);
    await t.timedDragFrom(pile, const Offset(0, -40), const Duration(milliseconds: 600));
    await run(t, 600);
    expect(log.items, isEmpty);
    expect(find.byType(AddOverlay), findsOneWidget);
  });

  testWidgets('no amount means nothing is logged', (t) async {
    final handle = t.ensureSemantics();
    final log = await open(t);
    await t.tap(find.bySemanticsLabel('Fuel, Theepori'));
    await run(t, 300);
    expect(log.items, isEmpty);
    handle.dispose();
  });

  testWidgets('tapping away right after feeding keeps the expense', (t) async {
    final handle = t.ensureSemantics();
    final log = await open(t);
    await keys(t, '45');
    await t.tap(find.bySemanticsLabel('Fuel, Theepori'));
    await t.pump(const Duration(milliseconds: 60));
    await t.tapAt(const Offset(206, 40));
    await run(t, 600);
    expect(find.byType(AddOverlay), findsNothing);
    expect(log.totalPaise, 4500);
    await run(t, 6500);
    handle.dispose();
  });

  testWidgets('back closes the sheet without logging', (t) async {
    final log = await open(t);
    await keys(t, '45');
    await t.binding.handlePopRoute();
    await run(t, 700);
    expect(find.byType(AddOverlay), findsNothing);
    expect(log.items, isEmpty);
  });

  testWidgets('works with animations removed', (t) async {
    final handle = t.ensureSemantics();
    final log = await open(t, calm: true);
    await keys(t, '75');
    await t.tap(find.bySemanticsLabel('Food, Biri'));
    await run(t, 900);
    expect(log.totalPaise, 7500);
    expect(find.byType(AddOverlay), findsNothing);
    await run(t, 6500);
    handle.dispose();
  });

  for (final (size, text) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 640), 2.0),
    (const Size(412, 915), 2.0),
    (const Size(800, 1280), 1.0),
  ]) {
    testWidgets('nothing overflows at $size, text x$text', (t) async {
      final handle = t.ensureSemantics();
      await open(t, size: size, text: text);
      await keys(t, '9999999.99');
      await t.binding.handlePopRoute();
      await run(t, 600);
      for (final tab in ['Map', 'Flow', 'Den', 'World']) {
        await t.tap(find.bySemanticsLabel(tab));
        await run(t, 500);
      }
      handle.dispose();
    });
  }
}
