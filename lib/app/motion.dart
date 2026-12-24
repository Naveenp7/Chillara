import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// True when the phone asks for fewer animations.
bool calm(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// A spring that can be retargeted at any moment and keeps its velocity,
/// so every motion continues from where it is.
class Spring {
  Spring(this.x, {this.stiffness = 320, this.damping = .72, this.within = .001}) : target = x;

  double x;
  double v = 0;
  double target;
  double stiffness;

  /// 1 settles without overshoot; lower values bounce.
  double damping;

  /// How close counts as arrived, in the unit of [x].
  final double within;

  bool get resting => (x - target).abs() < within && v.abs() < within * 10;

  void jump(double to) {
    x = target = to;
    v = 0;
  }

  void tick(double dt) {
    if (resting) {
      x = target;
      v = 0;
      return;
    }
    final c = 2 * damping * math.sqrt(stiffness);
    var left = math.min(dt, .064);
    while (left > 0) {
      final h = math.min(left, .004);
      v += ((target - x) * stiffness - v * c) * h;
      x += v * h;
      left -= h;
    }
  }
}

double clamp01(double v) => v.clamp(0.0, 1.0);

double lerp(double a, double b, double t) => a + (b - a) * t;
