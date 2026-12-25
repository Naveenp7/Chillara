import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/capture.dart';
import '../core/db/open.dart';
import '../core/demo.dart';
import '../core/frame_log.dart';
import '../core/store.dart';
import '../engine/day.dart';
import '../engine/ledger.dart';

/// Small device-only switches that must be known before the database opens.
/// They are never part of a backup.
class DeviceFlags {
  DeviceFlags(this.values);
  final Map<String, String> values;
  bool on(String k) => values[k] == '1';
}

class DeviceNotifier extends AsyncNotifier<DeviceFlags> {
  @override
  Future<DeviceFlags> build() async {
    final raw = await readSecret('device');
    return DeviceFlags(raw == null ? {} : (jsonDecode(raw) as Map).cast<String, String>());
  }

  Future<void> put(String key, String? value) async {
    final v = {...(await future).values};
    value == null ? v.remove(key) : v[key] = value;
    await secrets.write(key: 'device', value: jsonEncode(v));
    state = AsyncData(DeviceFlags(v));
  }
}

final deviceProvider = AsyncNotifierProvider<DeviceNotifier, DeviceFlags>(DeviceNotifier.new);

final demoProvider = Provider<bool>((ref) => ref.watch(deviceProvider.select((d) => d.value?.on('demo') ?? false)));

final storeProvider = FutureProvider<Store>((ref) async {
  await ref.read(deviceProvider.future);
  mark('flags');
  final demo = ref.watch(demoProvider);
  final store = Store(await openDb(demo: demo));
  if (demo) await fillDemo(store);
  mark('store');
  ref.onDispose(store.db.close);
  return store;
});

final ledgerProvider = StreamProvider<Ledger>((ref) async* {
  final store = await ref.watch(storeProvider.future);
  yield* store.watch();
});

/// Today, refreshed at midnight and whenever the app returns.
class TodayNotifier extends Notifier<Day> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  Day build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      _timer?.cancel();
      WidgetsBinding.instance.removeObserver(this);
    });
    return _arm();
  }

  Day _arm() {
    final n = DateTime.now();
    _timer?.cancel();
    _timer = Timer(DateTime(n.year, n.month, n.day + 1).difference(n) + const Duration(seconds: 1), refresh);
    return Day.from(n);
  }

  void refresh() {
    final d = _arm();
    if (d != state) state = d;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) refresh();
  }
}

final todayProvider = NotifierProvider<TodayNotifier, Day>(TodayNotifier.new);

/// Permissions behind capture, checked again each time the app returns.
class CaptureNotifier extends AsyncNotifier<CaptureStatus> with WidgetsBindingObserver {
  @override
  Future<CaptureStatus> build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    return Capture.status();
  }

  Future<void> refresh() async => state = AsyncData(await Capture.status());

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) refresh();
  }
}

final captureProvider = AsyncNotifierProvider<CaptureNotifier, CaptureStatus>(CaptureNotifier.new);

/// Moves captured payments from the phone's inbox into the store. Returns the
/// creatures that ate while you were away.
Future<List<int>> drainInbox(Store store) async {
  final waiting = await Capture.waiting();
  if (waiting.isEmpty) return const [];
  final fed = <int>[];
  for (final c in waiting) {
    final r = await store.capture(c);
    if (r != null && r.fresh && r.category != null) fed.add(r.category!);
  }
  await Capture.took([for (final c in waiting) c.id]);
  return fed;
}

extension StoreAccess on WidgetRef {
  Store get store => read(storeProvider).requireValue;
  Ledger get ledger => watch(ledgerProvider).requireValue;
}
