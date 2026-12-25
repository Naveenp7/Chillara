import 'package:flutter/foundation.dart';

import '../app/motion.dart';
import 'atlas.dart';

/// Plays a character's clips. Any clip can interrupt any other; the switch is
/// hidden by a very short blend.
class Actor extends ChangeNotifier {
  Actor(this.sprite, {this.rest = 'idle', this.pause = 0}) : clip = rest;

  final String sprite;
  String rest;

  /// Seconds to stand still between idle loops; infinity rests on one pose.
  double pause;

  /// Rounder when over plan. 0 is the modelled shape.
  double girth = 0;

  /// Sprite name of the hat worn, or null.
  String? hat;
  double _paused = 0;

  String clip;
  double _pos = 0;
  String? lastClip;
  int lastFrame = 0;
  double blend = 1;
  bool _hold = false;
  bool still = false;

  /// Extra squash on top of the rendered pose: touch and impact.
  final squash = Spring(0, stiffness: 520, damping: .38);

  static const _fps = {'idle': 11.0, 'sleepy': 8.0, 'eat': 22.0, 'happy': 24.0, 'poke': 24.0};
  static const _openFrom = 5, _openTo = 10;

  SpriteInfo? get info => AtlasStore.instance.sprites[sprite];

  /// Spare bodies have fewer clips; the nearest one stands in.
  ClipInfo? clipInfo(String? name) {
    final c = info?.clips;
    if (c == null || name == null) return null;
    return c[name] ?? (name == 'happy' || name == 'poke' ? c['eat'] : null) ?? c['idle'] ?? c.values.first;
  }

  void settle(String next) {
    if (rest == next) return;
    final resting = clip == rest;
    rest = next;
    if (resting) play(next);
  }
  int get frame => _pos.floor();
  /// Slow loops melt from frame to frame; quick actions stay crisp.
  double get between => (clip == 'idle' || clip == 'sleepy') && _paused <= 0 && !still ? _pos - frame : 0;
  bool get mouthOpen => clip == 'eat' && _hold;

  void play(String next) {
    if (clip == next && next == rest) return;
    _paused = 0;
    if (still && next != 'eat') return;
    lastClip = clip;
    lastFrame = frame;
    blend = 0;
    clip = next;
    _pos = 0;
    _hold = false;
    notifyListeners();
  }

  /// Opens wide and waits for food.
  void openMouth() {
    if (mouthOpen) return;
    play('eat');
    _hold = true;
  }

  void swallow() {
    if (!mouthOpen) play('eat');
    _hold = false;
    if (_pos < _openTo) _pos = _openTo.toDouble();
  }

  void giveUp() {
    if (mouthOpen) play(rest);
  }

  void press() {
    squash.target = .12;
    notifyListeners();
  }

  void release() {
    squash.target = 0;
    notifyListeners();
  }

  void bump([double v = 3]) => squash.v += v;

  void tick(double dt) {
    final before = frame;
    final moving = !squash.resting || blend < 1;
    squash.tick(dt);
    if (blend < 1) blend = clamp01(blend + dt / .09);
    final n = clipInfo(clip)?.count ?? 1;
    if (still) {
      _pos = mouthOpen ? 7 : 0;
      if (!mouthOpen) clip = rest;
    } else if (_paused > 0 && clip == rest) {
      _paused -= dt;
    } else {
      _pos += dt * (_fps[clip] ?? 20);
      if (_hold && _pos >= _openTo) _pos = _openFrom.toDouble();
      if (_pos >= n) {
        if (clip == rest) {
          _pos = pause > 0 ? 0 : _pos % n;
          _paused = pause;
        } else {
          clip = rest;
          _pos = 0;
        }
      }
    }
    if (moving || frame != before || between > 0) notifyListeners();
  }
}
