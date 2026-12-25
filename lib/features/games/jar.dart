import 'dart:math' as math;

import 'package:forge2d/forge2d.dart';

/// One ball in the jar.
class Ball {
  Ball(this.level, this.body, this.born);
  final int level;
  final Body body;
  final double born;

  /// Seconds spent above the rim line.
  double over = 0;
}

typedef Pop = ({double x, double y, int level, double at});

/// The Creature Merge rules, in metres, without any drawing.
/// y grows downwards and 0 is the rim.
class Jar {
  Jar({math.Random? random}) : _random = random ?? math.Random() {
    for (final (x, y, w, h) in const [(-width / 2 - .5, height / 2 - 2, .5, height), (width / 2 + .5, height / 2 - 2, .5, height), (0.0, height + .5, width, .5)]) {
      world.createBody(BodyDef(position: Vector2(x, y))).createShape(Polygon.box(w, h), ShapeDef(material: SurfaceMaterial(friction: .4)));
    }
    next = _random.nextInt(3);
    after = _random.nextInt(4);
  }

  static const width = 7.0, height = 8.6;
  static const radii = [.44, .60, .80, 1.02, 1.26, 1.52, 1.82, 2.15];

  /// Time above the rim before the round ends.
  static const patience = 1.6;

  final world = World(gravity: Vector2(0, 22));
  final math.Random _random;
  final balls = <Ball>[];
  final pops = <Pop>[];

  late int next, after;
  int merges = 0;

  /// Biggest level made so far.
  int biggest = 0;
  bool full = false;
  double _now = 0, _dropped = -1;

  double get now => _now;
  bool get ready => !full && _now - _dropped > .45;

  double clampX(double x, int level) => x.clamp(-width / 2 + radii[level] + .02, width / 2 - radii[level] - .02);

  bool drop(double x) {
    if (!ready) return false;
    _dropped = _now;
    _add(next, clampX(x, next), -radii[next] - .25, Vector2(0, 3));
    next = after;
    after = _random.nextInt(4);
    return true;
  }

  Ball _add(int level, double x, double y, Vector2 v) {
    final body = world.createBody(BodyDef(type: BodyType.dynamic, position: Vector2(x, y), linearVelocity: v, angularDamping: 1.2))
      ..createShape(Circle(radius: radii[level]), ShapeDef(density: 1, material: SurfaceMaterial(friction: .35, restitution: .12)));
    final b = Ball(level, body, _now);
    balls.add(b);
    return b;
  }

  void tick(double dt) {
    if (full) return;
    _now += dt;
    world.step(dt, subStepCount: 6);
    _merge();
    pops.removeWhere((p) => _now - p.at > .5);
    for (final b in balls) {
      final high = b.body.position.y - radii[b.level] < 0;
      b.over = high && _now - b.born > .8 ? b.over + dt : 0;
      if (b.over > patience) full = true;
    }
  }

  void _merge() {
    for (var i = 0; i < balls.length; i++) {
      for (var j = i + 1; j < balls.length; j++) {
        final a = balls[i], b = balls[j];
        if (a.level != b.level) continue;
        final p = a.body.position, q = b.body.position, reach = radii[a.level] * 2 + .04;
        if ((p - q).length2 > reach * reach) continue;
        final mid = (p + q) * .5, v = (a.body.linearVelocity + b.body.linearVelocity) * .3;
        balls
          ..removeAt(j)
          ..removeAt(i);
        a.body.destroy();
        b.body.destroy();
        merges++;
        pops.add((x: mid.x, y: mid.y, level: a.level, at: _now));
        // Two of the biggest wave goodbye and make room.
        if (a.level + 1 < radii.length) {
          biggest = math.max(biggest, a.level + 1);
          _add(a.level + 1, clampX(mid.x, a.level + 1), math.min(mid.y, height - radii[a.level + 1]), v);
        }
        return _merge();
      }
    }
  }

  void dispose() => world.destroy();
}
