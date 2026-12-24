import 'package:flutter/services.dart';

/// The Kotlin side. See android/.../MainActivity.kt.
abstract final class Native {
  static const _c = MethodChannel('chillara/native');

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
