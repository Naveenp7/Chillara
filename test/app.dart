import 'package:chillara/app/ai.dart';
import 'package:chillara/app/state.dart';
import 'package:chillara/core/db/db.dart';
import 'package:chillara/core/store.dart';
import 'package:chillara/creatures/atlas.dart';
import 'package:chillara/features/add/add_overlay.dart';
import 'package:chillara/main.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Client;

class FakeDevice extends DeviceNotifier {
  FakeDevice(this.start);
  final Map<String, String> start;

  @override
  Future<DeviceFlags> build() async => DeviceFlags({...start});

  @override
  Future<void> put(String key, String? value) async {
    final v = {...(await future).values};
    value == null ? v.remove(key) : v[key] = value;
    state = AsyncData(DeviceFlags(v));
  }
}

class FakeKey extends KeyNotifier {
  FakeKey(this.start);
  final String? start;

  @override
  Future<String?> build() async => start;

  @override
  Future<void> put(String? key) async => state = AsyncData(key);
}

/// Springs and sprites run on tickers, so advance real frames.
Future<void> run(WidgetTester t, int ms) async {
  for (var i = 0; i < ms; i += 16) {
    await t.pump(const Duration(milliseconds: 16));
  }
}

/// The real app over an in-memory database.
Future<Store> launch(
  WidgetTester t, {
  Size size = const Size(412, 915),
  bool calm = false,
  double text = 1,
  Map<String, String> flags = const {},
  Future<void> Function(Store)? before,
  Future<Object?> Function(MethodCall)? capture,
  Future<Object?> Function(MethodCall)? native,
  String? key,
  Client? http,
}) async {
  rootBundle.clear();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = text;
  t.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: calm);
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  await t.runAsync(AtlasStore.instance.init);
  final messenger = t.binding.defaultBinaryMessenger;
  const sensors = 'dev.fluttercommunity.plus/sensors';
  messenger.setMockMethodCallHandler(const MethodChannel('$sensors/method'), (_) async => null);
  messenger.setMockStreamHandler(const EventChannel('$sensors/accelerometer'), MockStreamHandler.inline(onListen: (_, _) {}));
  messenger.setMockMethodCallHandler(const MethodChannel('chillara/native'), native ?? (_) async => null);
  messenger.setMockMethodCallHandler(const MethodChannel('chillara/capture'), capture ?? (_) async => null);
  final store = Store(AppDb(NativeDatabase.memory()));
  await t.runAsync(() async {
    await store.set('onboarded', true);
    await before?.call(store);
  });
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        deviceProvider.overrideWith(() => FakeDevice(flags)),
        storeProvider.overrideWith((ref) async => store),
        keyProvider.overrideWith(() => FakeKey(key)),
        if (http != null) httpProvider.overrideWithValue(http),
      ],
      child: const ChillaraApp(),
    ),
  );
  await settle(t);
  addTearDown(() => t.runAsync(store.db.close));
  return store;
}

/// Lets the database answer, then draws.
Future<void> settle(WidgetTester t, [int ms = 160]) async {
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
    await run(t, ms ~/ 4);
  }
}

Future<void> keys(WidgetTester t, String s) async {
  for (final k in s.split('')) {
    await t.tap(find.descendant(of: find.byType(AddOverlay), matching: find.text(k)));
    await t.pump(const Duration(milliseconds: 30));
  }
}
