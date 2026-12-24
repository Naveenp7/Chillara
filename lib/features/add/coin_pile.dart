import 'dart:math' as math;
import 'dart:ui';

import '../../app/motion.dart';

enum CoinState { pile, held, flying, leaving, gone }

/// One coin. It is always somewhere real on screen, so the eye can follow it
/// from the pile to the creature.
class Coin {
  Coin(this.slot, Offset at)
    : x = Spring(at.dx, stiffness: 520, damping: .62),
      y = Spring(at.dy, stiffness: 520, damping: .62);

  final int slot;
  final Spring x, y;
  CoinState state = CoinState.pile;
  double turn = 0;
  double size = 1;
  double alpha = 1;
  double wait = 0;

  // Flight
  double t = 0;
  late double span;
  late Offset from, launch, to, dive;

  Offset get at => Offset(x.x, y.x);
}

class CoinPile {
  CoinPile(this.onLand);

  /// Called as each coin arrives; true for the last one.
  final void Function(bool last) onLand;

  final List<Coin> coins = [];
  Offset base = Offset.zero;
  Offset _finger = Offset.zero;
  bool thrown = false;

  static const coinWidth = 58.0, layer = 10.5;

  bool get held => coins.any((c) => c.state == CoinState.held);
  Iterable<Coin> get _live => coins.where((c) => c.state == CoinState.pile || c.state == CoinState.held);

  Offset _home(int slot) => base + Offset(3.2 * math.sin(slot * 2.4), -slot * layer);

  /// Where the middle of the pile is.
  Offset get heart => base - Offset(0, _live.length * layer / 2);

  void setCount(int n, {bool still = false}) {
    if (thrown) return;
    final live = _live.toList();
    for (var i = live.length; i < n; i++) {
      final home = _home(i);
      final c = Coin(i, still ? home : home - Offset(0, 90 + 26.0 * (i - live.length)));
      c.x.target = home.dx;
      c.y.target = home.dy;
      if (!still) {
        c.alpha = 0;
        c.wait = .035 * (i - live.length);
      }
      coins.add(c);
    }
    for (var i = n; i < live.length; i++) {
      live[i]
        ..state = CoinState.leaving
        ..y.target = live[i].y.x - 46;
    }
  }

  void grab(Offset finger) {
    _finger = finger;
    for (final c in _live) {
      c.state = CoinState.held;
      // Lower coins follow later, so the pile trails like a tail.
      final k = math.max(140.0, 900 - c.slot * 95.0);
      c.x.stiffness = c.y.stiffness = k;
    }
  }

  void drag(Offset finger) => _finger = finger;

  void letGo() {
    for (final c in coins.where((c) => c.state == CoinState.held)) {
      c
        ..state = CoinState.pile
        ..x.stiffness = 520
        ..y.stiffness = 520;
    }
  }

  void throwTo(Offset mouth, Offset velocity, {required bool fromAbove}) {
    thrown = true;
    final live = _live.toList().reversed.toList();
    var v = velocity;
    if (v.distance > 2600) v = v / v.distance * 2600;
    if (v.dy > -500) v = Offset(v.dx * .4, -950);
    for (var i = 0; i < live.length; i++) {
      final c = live[i]
        ..state = CoinState.flying
        ..t = 0
        ..alpha = 1
        ..wait = i * .042
        ..from = live[i].at
        ..to = mouth;
      c.span = (.30 + (c.from - mouth).distance / 1900).clamp(.36, .58);
      c.launch = v * c.span * .85;
      c.dive = Offset((mouth.dx - c.from.dx) * .5, fromAbove ? 520 : -60);
    }
    if (live.isEmpty) onLand(true);
  }

  void tick(double dt) {
    for (final c in coins) {
      if (c.wait > 0) {
        c.wait -= dt;
        continue;
      }
      switch (c.state) {
        case CoinState.pile:
          final home = _home(c.slot);
          c.x.target = home.dx;
          c.y.target = home.dy;
          c.alpha = math.min(1, c.alpha + dt / .08);
          c.x.tick(dt);
          c.y.tick(dt);
        case CoinState.held:
          c.alpha = 1;
          c.x.target = _finger.dx + 3 * math.sin(c.slot * 2.4);
          c.y.target = _finger.dy - 12 - c.slot * layer * .7;
          c.x.tick(dt);
          c.y.tick(dt);
        case CoinState.flying:
          c.t = math.min(1, c.t + dt / c.span);
          final p = _hermite(c.from, c.launch, c.to, c.dive, c.t);
          c.x.jump(p.dx);
          c.y.jump(p.dy);
          c.turn += dt * (2.2 + c.slot * .15);
          c.size = 1 - .42 * c.t * c.t;
          if (c.t >= 1) {
            c.state = CoinState.gone;
            onLand(!coins.any((o) => o.state == CoinState.flying));
          }
        case CoinState.leaving:
          c.y.tick(dt);
          c.alpha -= dt / .16;
          if (c.alpha <= 0) c.state = CoinState.gone;
        case CoinState.gone:
          break;
      }
    }
    coins.removeWhere((c) => c.state == CoinState.gone);
  }

  static Offset _hermite(Offset a, Offset va, Offset b, Offset vb, double t) {
    final t2 = t * t, t3 = t2 * t;
    return a * (2 * t3 - 3 * t2 + 1) + va * (t3 - 2 * t2 + t) + b * (-2 * t3 + 3 * t2) + vb * (t3 - t2);
  }
}
