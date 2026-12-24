import 'package:flutter/services.dart';

/// The Kotlin side. See android/.../MainActivity.kt.
abstract final class Native {
  static const _c = MethodChannel('chillara/native');

  /// Runs [f] when a notification, widget, shortcut or share asks for something.
  static void onWish(void Function()? f) => _c.setMethodCallHandler(f == null ? null : (c) async => c.method == 'wish' ? f() : null);

  /// What was asked, once.
  static Future<Map<String, String>?> wish() => _c.invokeMapMethod<String, String>('wish');

  static Future<void> secure(bool on) => _c.invokeMethod<void>('secure', on);

  static Future<({String uri, String name})?> pickFolder() async {
    final m = await _c.invokeMapMethod<String, String>('pickFolder');
    return m == null ? null : (uri: m['uri']!, name: m['name']!);
  }

  static Future<Uint8List?> pickFile() => _c.invokeMethod<Uint8List>('pickFile');

  static Future<bool> saveAs(String name, String mime, Uint8List bytes) async =>
      await _c.invokeMethod<bool>('saveAs', {'name': name, 'mime': mime, 'bytes': bytes}) ?? false;

  static Future<void> backupTo(String folder, String name, Uint8List bytes, {int keep = 7}) =>
      _c.invokeMethod<int>('backupTo', {'folder': folder, 'name': name, 'bytes': bytes, 'keep': keep});
}
