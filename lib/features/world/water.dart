import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';

/// Phone tilt, shared by the water. Listens only while someone is watching.
class Tilt {
  Tilt({this.onShake});

  final VoidCallback? onShake;
  final slope = Spring(0, stiffness: 28, damping: .28);
  double slosh = 0;
  StreamSubscription<AccelerometerEvent>? _sub;
  DateTime _shaken = DateTime(0);

  void start() => _sub ??= accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval).listen(
    (e) {
      final to = (-e.x / 9.8).clamp(-.8, .8) * .16;
      slosh = math.min(1, slosh + (to - slope.target).abs() * 1.6);
      slope.target = to;
      final g = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
      if (g > 24 && DateTime.now().difference(_shaken).inMilliseconds > 900) {
        _shaken = DateTime.now();
        onShake?.call();
      }
    },
    onError: (Object _) => stop(),
    cancelOnError: true,
  );

  void stop() {
    _sub?.cancel();
    _sub = null;
    slope.target = 0;
  }

  void tick(double dt) {
    slope.tick(dt);
    slosh = math.max(0, slosh - dt * .7);
  }
}

class WaterShaders {
  ui.FragmentShader? back, front;

  Future<void> load() async {
    back = await Shaders.load('water');
    front = await Shaders.load('water');
  }

  void dispose() {
    back?.dispose();
    front?.dispose();
  }
}

class WaterPainter extends CustomPainter {
  WaterPainter({required this.shader, required this.front, required this.tilt, required this.time, required this.level, required Listenable repaint, required this.cam, this.night = false})
    : super(repaint: repaint);

  final ui.FragmentShader? shader;
  final bool front;
  final Tilt tilt;
  final double Function() time;

  /// Surface height in pixels from the top.
  final double Function() level;
  /// How far the camera has moved to the next place, 0..1.
  final double Function() cam;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    if (cam() <= .001) return _water(canvas, size);
    // On the way to the Map the sea ends in a soft shore, not in a straight cut.
    final all = Offset.zero & size;
    canvas.saveLayer(all, Paint());
    _water(canvas, size);
    canvas
      ..drawRect(all, Paint()..blendMode = BlendMode.dstIn..shader = ui.Gradient.linear(Offset(size.width * .55, 0), Offset(size.width, 0), const [Color(0xFFFFFFFF), Color(0x00FFFFFF)]))
      ..restore();
  }

  void _water(Canvas canvas, Size size) {
    final s = shader;
    final top = night ? const Color(0xFF6FAFC4) : const Color(0xFF63D3C8);
    final deep = night ? const Color(0xFF4C7FA6) : Tint.backwater;
    final y = level();
    if (s == null) {
      canvas.drawRect(Rect.fromLTRB(0, y, size.width, size.height), Paint()..color = top.withValues(alpha: front ? .5 : 1));
      return;
    }
    final a = front ? .62 : 1.0;
    s
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time())
      ..setFloat(3, y)
      ..setFloat(4, tilt.slope.x)
      ..setFloat(5, tilt.slosh)
      ..setFloat(6, front ? 1 : 0);
    var i = 7;
    for (final c in [top, deep]) {
      s
        ..setFloat(i++, c.r)
        ..setFloat(i++, c.g)
        ..setFloat(i++, c.b)
        ..setFloat(i++, front && c == deep ? .94 : a);
    }
    // Only the band that can hold water is painted.
    canvas.drawRect(Rect.fromLTRB(0, math.max(0, y - 90), size.width, size.height), Paint()..shader = s);
  }

  @override
  bool shouldRepaint(WaterPainter old) => old.shader != shader || old.night != night;
}

/// Soft rain, drawn as a few falling streaks.
class RainPainter extends CustomPainter {
  RainPainter(this.time, Listenable repaint, {this.passing = false}) : super(repaint: repaint);

  /// A monsoon shower that comes and goes, unlike the steady rain of a tight month.
  final bool passing;

  final double Function() time;
  static final _r = math.Random(3);
  static final _drops = [for (var i = 0; i < 46; i++) (_r.nextDouble(), _r.nextDouble(), .7 + _r.nextDouble() * .6)];

  @override
  void paint(Canvas canvas, Size size) {
    final k = passing ? math.max(0.0, math.sin(time() * 2 * math.pi / 34)) : 1.0;
    if (k == 0) return;
    final p = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    for (final (x, y, v) in _drops) {
      final at = Offset(x * size.width, ((y + time() * .55 * v) % 1) * size.height);
      canvas.drawLine(at, at + Offset(-2, 13 * v), p..color = Color.fromRGBO(110, 160, 200, .30 * v * k));
    }
  }

  @override
  bool shouldRepaint(RainPainter old) => old.passing != passing;
}
