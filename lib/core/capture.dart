import 'dart:convert';

import 'package:flutter/services.dart';

import '../engine/day.dart';
import '../engine/entry_text.dart';
import '../engine/insights.dart';
import '../engine/ledger.dart';

/// One payment read on the phone by the Kotlin parser, waiting to be stored.
class Captured {
  Captured(this.j);
  final Map<String, dynamic> j;

  String get id => j['id'] as String;
  int get paise => j['paise'] as int;
  bool get out => j['out'] as bool;
  String get kind => j['kind'] as String;
  String get payee => j['payee'] as String;
  String get ref => j['ref'] as String;
  String get account => j['account'] as String;
  String get bank => j['bank'] as String;
  DateTime get at => DateTime.fromMillisecondsSinceEpoch(j['at'] as int);
  bool get sms => j['sms'] as bool;
  bool get online => j['online'] as bool;
  bool get imported => j['imported'] == true;
  int? get category => j['category'] as int?;
  String? get type => j['type'] as String?;
  double? get lat => (j['lat'] as num?)?.toDouble();
  double? get lng => (j['lng'] as num?)?.toDouble();
  double get accuracy => (j['accuracy'] as num?)?.toDouble() ?? 0;
}

class CaptureStatus {
  const CaptureStatus(this._m);
  final Map<String, Object?> _m;

  bool _on(String k) => _m[k] == true;
  bool get listener => _on('listener');
  bool get sms => _on('sms');
  bool get readSms => _on('readSms');
  bool get notify => _on('notify');
  bool get location => _on('location');
  bool get always => _on('always');
  bool get battery => _on('battery');
  int get lastSignal => _m['lastSignal'] as int? ?? 0;

  static const quietDays = 7;

  /// Switched on, but something it needs is missing or it went silent.
  bool paused(Ledger l, DateTime now) {
    if (!l.flag('capture')) return false;
    if (l.captureApps.isNotEmpty && !listener) return true;
    if (l.flag('captureSms') && !sms) return true;
    if (l.captureApps.isEmpty && !l.flag('captureSms')) return true;
    final last = [lastSignal, l.intSetting('captureSince', 0)].reduce((a, b) => a > b ? a : b);
    return last > 0 && now.millisecondsSinceEpoch - last > quietDays * 86400000;
  }
}

extension CaptureSettings on Ledger {
  Set<String> get captureApps => (settings['captureApps'] ?? '').split('|').where((s) => s.isNotEmpty).toSet();
}

/// The Kotlin side of capture. See android/.../capture/Bridge.kt.
abstract final class Capture {
  static const _c = MethodChannel('chillara/capture');

  static void onArrived(VoidCallback? f) => _c.setMethodCallHandler(f == null ? null : (call) async => call.method == 'arrived' ? f() : null);

  static Future<CaptureStatus> status() async => CaptureStatus(await _c.invokeMapMethod<String, Object?>('status') ?? const {});

  static Future<List<({String package, String name})>> sources() async => [
    for (final m in await _c.invokeListMethod<Map<Object?, Object?>>('sources') ?? const <Map<Object?, Object?>>[])
      (package: m['package']! as String, name: m['name']! as String),
  ];

  static Future<List<Captured>> waiting() async => [
    for (final j in jsonDecode(await _c.invokeMethod<String>('waiting') ?? '[]') as List) Captured((j as Map).cast<String, dynamic>()),
  ];

  static Future<void> took(List<String> ids) => _c.invokeMethod<void>('took', ids);

  static Future<List<({String sender, String text})>> unknown() async => [
    for (final j in jsonDecode(await _c.invokeMethod<String>('unknown') ?? '[]') as List)
      (sender: (j as Map)['sender'] as String, text: j['text'] as String),
  ];

  static Future<void> clearUnknown() => _c.invokeMethod<void>('clearUnknown');
  static Future<int> importSms(int days) async => await _c.invokeMethod<int>('importSms', {'days': days}) ?? 0;
  static Future<void> open(String what) => _c.invokeMethod<void>('open', what);
  static Future<bool> ask(List<String> permissions) async => await _c.invokeMethod<bool>('ask', permissions) ?? false;
  static Future<void> hints(String json) => _c.invokeMethod<void>('hints', json);
}

/// What Kotlin must know to answer while Flutter sleeps.
String captureHints(Ledger l, Day today) => jsonEncode({
  'on': l.flag('capture'),
  'since': l.intSetting('captureSince', 0),
  'sms': l.flag('captureSms'),
  'hideAmounts': l.flag('hideAmounts', true),
  'notify': l.flag('captureNotify', true),
  'place': l.flag('capturePlace'),
  'apps': [...l.captureApps],
  'categories': [
    for (final c in l.categories)
      if (c.adopted) {'id': c.id, 'name': c.name, 'creature': c.creatureName, 'sprite': c.creatureId},
  ],
  'words': [
    for (final e in categoryWords.entries) {'id': e.key, 'words': e.value},
  ],
  'byHour': [
    for (var h = 0; h < 24; h++) [for (final c in likely(l, today, h * 60 + 30).take(3)) c.id],
  ],
  'shops': [
    for (final m in l.merchants.values)
      if (m.defaultCategoryId != null)
        {'name': m.name, 'aliases': m.aliases, 'category': m.defaultCategoryId, 'confirmations': m.confirmations},
  ],
});
