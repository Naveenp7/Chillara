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

  /// Opens a web page in the phone's browser.
  static Future<void> open(String url) => _c.invokeMethod<void>('open', url);

  /// An upright, smaller copy without place or camera details. The original
  /// temporary file is removed.
  static Future<({String path, Uint8List jpeg})> cleanPhoto(String path) async {
    final m = (await _c.invokeMapMethod<String, Object>('cleanPhoto', path))!;
    return (path: m['path']! as String, jpeg: m['jpeg']! as Uint8List);
  }

  static Future<void> forgetPhoto(String path) => _c.invokeMethod<void>('forgetPhoto', path);

  /// Starts the microphone. False when it was refused.
  static Future<bool> record() async => await _c.invokeMethod<bool>('record') ?? false;

  /// Loudness since the last call, 0 to 32767.
  static Future<int> loudness() async => await _c.invokeMethod<int>('loudness') ?? 0;

  /// Stops the microphone. The recording exists only in this reply.
  static Future<Uint8List?> recorded() => _c.invokeMethod<Uint8List>('recorded');

  /// Kinds of widget now on the home screen.
  static Future<Set<String>> widgetsShown() async => {...?await _c.invokeListMethod<String>('widgetsShown')};

  /// Asks the home screen to place a widget. False when it cannot.
  static Future<bool> pinWidget(String kind) async => await _c.invokeMethod<bool>('pinWidget', kind) ?? false;

  /// Facts and pictures for widgets, and the reminders to come.
  static Future<void> publish(String json, Map<String, Uint8List> pictures) => _c.invokeMethod<void>('publish', {'json': json, 'pictures': pictures});

  static Future<bool> saveAs(String name, String mime, Uint8List bytes) async =>
      await _c.invokeMethod<bool>('saveAs', {'name': name, 'mime': mime, 'bytes': bytes}) ?? false;

  static Future<void> backupTo(String folder, String name, Uint8List bytes, {int keep = 7}) =>
      _c.invokeMethod<int>('backupTo', {'folder': folder, 'name': name, 'bytes': bytes, 'keep': keep});
}
