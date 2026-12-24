import 'package:flutter/services.dart';

/// Haptics and sound in one place, so the settings switches always win.
abstract final class Feel {
  static bool haptics = true;
  static bool sound = false;
  static const _sound = MethodChannel('chillara/sound');

  static void tick() => haptics ? HapticFeedback.selectionClick() : null;
  static void light() => haptics ? HapticFeedback.lightImpact() : null;
  static void thud() => haptics ? HapticFeedback.mediumImpact() : null;

  /// Each creature answers with its own small rhythm.
  static Future<void> creature(String sprite) async {
    if (!haptics) return;
    final beat = _beats[sprite] ?? const [0];
    for (final gap in beat) {
      if (gap > 0) await Future<void>.delayed(Duration(milliseconds: gap));
      gap == 0 ? HapticFeedback.lightImpact() : HapticFeedback.selectionClick();
    }
  }

  static const _beats = {
    'chillu': [0, 90], 'theepori': [0, 60, 60], 'biri': [0, 140], 'chaya': [0, 200], 'thenga': [0, 80, 80, 80],
    'chakram': [0, 40, 40, 40, 40], 'autto': [0, 110, 50], 'kavar': [0, 70], 'minnu': [0, 50, 120], 'loopy': [0, 45, 55, 65],
    'thulasi': [0, 160], 'popo': [0, 35, 90], 'aana': [0, 180, 60], 'nidhi': [0, 60, 40],
  };

  /// wood, bubble, coin, pop. Silent until sounds are switched on.
  static void play(String name) {
    if (sound) _sound.invokeMethod<void>('play', name).ignore();
  }
}
