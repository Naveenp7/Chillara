import 'dart:math' as math;
import 'dart:ui';

class Flyer {
  Flyer(this.coin, this.at, this.v, this.spin, this.look);
  final bool coin;
  Offset at, v;
  double angle = 0;
  final double spin;
  final int look;
  double get radius => coin ? 25 : 33;
}

/// Half of a cut bill, or the sparkle of a touched coin.
class Bit {
  Bit(this.flyer, this.cut, this.side, this.v);
  final Flyer flyer;
  final double cut;
  final int side;
  Offset v;
  double age = 0;
  late Offset at = flyer.at;
  late double angle = flyer.angle;
}

/// The Bill Slash rules on a 360 wide field, without any drawing.
class Slash {
  Slash(this.height, {math.Random? random}) : _r = random ?? math.Random();

  static const width = 360.0, length = 45.0, gravity = 760.0;

  double height;
  final math.Random _r;
  final flyers = <Flyer>[];
  final bits = <Bit>[];

  double time = 0, _wait = .5;
  int score = 0, cut = 0, touched = 0;

  /// Bills cut by the finger that is down now.
  int combo = 0;

  /// When a savings coin was last hit, for the gentle shake.
  double oops = -9;

  bool get over => time >= length;
  double get left => math.max(0, length - time);

  void tick(double dt) {
    if (!over) {
      time += dt;
      _wait -= dt;
      if (_wait <= 0 && left > 1.2) {
        final n = 1 + _r.nextInt(time < 12 ? 2 : (time < 28 ? 3 : 4));
        for (var i = 0; i < n; i++) {
          _throw(_r.nextInt(time < 8 ? 7 : 4) == 0);
        }
        _wait = 1.15 - .45 * time / length + _r.nextDouble() * .25;
      }
    }
    for (final f in flyers) {
      f
        ..v += Offset(0, gravity * dt)
        ..at += f.v * dt
        ..angle += f.spin * dt;
    }
    for (final b in bits) {
      b
        ..v += Offset(0, gravity * dt)
        ..at += b.v * dt
        ..angle += b.side * 2.4 * dt
        ..age += dt;
    }
    flyers.removeWhere((f) => f.at.dy > height + 80 && f.v.dy > 0);
    bits.removeWhere((b) => b.age > 1.4);
  }

  void _throw(bool coin) {
    final x = 50 + _r.nextDouble() * (width - 100);
    final top = height * (.16 + _r.nextDouble() * .30);
    final up = math.sqrt(2 * gravity * (height + 40 - top));
    final air = up / gravity;
    flyers.add(Flyer(coin, Offset(x, height + 40), Offset((60 + _r.nextDouble() * (width - 120) - x) / (air * 2), -up), (_r.nextDouble() - .5) * 3, _r.nextInt(4)));
  }

  void begin() => combo = 0;

  /// The finger moved from [a] to [b]. Returns what it cut.
  ({int bills, int coins}) swipe(Offset a, Offset b) {
    if (over || (b - a).distance < 2) return (bills: 0, coins: 0);
    var bills = 0, coins = 0;
    for (final f in [...flyers]) {
      final d = b - a, t = (((f.at - a).dx * d.dx + (f.at - a).dy * d.dy) / d.distanceSquared).clamp(0.0, 1.0);
      if ((a + d * t - f.at).distance > f.radius) continue;
      flyers.remove(f);
      if (f.coin) {
        coins++;
        touched++;
        oops = time;
        score = math.max(0, score - 2);
        bits.add(Bit(f, 0, 1, f.v));
      } else {
        bills++;
        cut++;
        combo++;
        // Three or more in one stroke count double.
        score += combo >= 3 ? 2 : 1;
        final n = Offset(-d.dy, d.dx) / d.distance * 90;
        bits
          ..add(Bit(f, d.direction, 1, f.v * .6 + n))
          ..add(Bit(f, d.direction, -1, f.v * .6 - n));
      }
    }
    return (bills: bills, coins: coins);
  }
}
