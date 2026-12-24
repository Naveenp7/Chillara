import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../creatures/creature_view.dart';
import '../../engine/safe.dart';
import '../shell/nav_bar.dart';

/// One light for the whole app: hour of day and weather.
@immutable
class SkyMood {
  const SkyMood(this.hour, this.weather, {this.glow = false});

  final int hour;
  final Weather weather;

  /// A quiet gold on days without spending.
  final bool glow;

  bool get night => hour >= 21 || hour < 5;

  List<Color> get colors {
    if (night) return const [Color(0xFFC9C3EE), Color(0xFFE2DBF7), Color(0xFFF6EAF5)];
    final base = switch (hour) {
      < 8 => const [Color(0xFFCFE6FF), Color(0xFFFCEFE6), Color(0xFFFFF1D9)],
      < 17 => const [Color(0xFFCDE9FF), Tint.skyTop, Tint.skyLow],
      < 19 => const [Color(0xFFFFDCC2), Color(0xFFFFEBD9), Color(0xFFFFF3E0)],
      _ => const [Color(0xFFD9CDF2), Color(0xFFF7DDE2), Color(0xFFFFEEDD)],
    };
    final grey = switch (weather) {
      Weather.rain => .55,
      Weather.cloudy => .28,
      _ => 0.0,
    };
    return [for (final c in base) Color.lerp(c, const Color(0xFFDDE4EA), grey)!];
  }

  @override
  bool operator ==(Object o) => o is SkyMood && o.hour == hour && o.weather == weather && o.glow == glow;

  @override
  int get hashCode => Object.hash(hour, weather, glow);
}

/// Sky, clouds and the four places, joined by one moving camera.
class Stage extends StatefulWidget {
  const Stage({super.key, required this.place, required this.sky, required this.builder});

  final Place place;
  final SkyMood sky;
  final Widget Function(BuildContext context, Place place, Size size, StageClock clock) builder;

  @override
  State<Stage> createState() => _StageState();
}

/// Ticks for everything drawn on the stage.
class StageClock extends ChangeNotifier {
  double time = 0;

  /// Camera position; 0 is World, 1 Map and so on.
  double cam = 0;

  /// Seconds since the last tick.
  double dt = 0;
  void beat() => notifyListeners();
}

class _StageState extends State<Stage> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _clock = StageClock();
  late final _cam = Spring(widget.place.index.toDouble(), stiffness: 170, damping: .92);
  late Set<Place> _shown = {widget.place};

  @override
  void initState() {
    super.initState();
    _clock.cam = _cam.x;
    _ticker.start();
  }

  @override
  void didUpdateWidget(Stage old) {
    super.didUpdateWidget(old);
    _cam.target = widget.place.index.toDouble();
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    if (calm(context)) {
      if (_cam.resting && _clock.cam == _cam.x) return;
      _cam.jump(_cam.target);
      _clock.dt = 0;
    } else {
      _clock
        ..time += dt
        ..dt = dt;
      _cam.tick(dt);
    }
    _clock.cam = _cam.x;
    // Places are built when they come into view and dropped when they leave.
    final shown = {for (final p in Place.values) if ((_cam.x - p.index).abs() < .98) p};
    if (shown.length != _shown.length || !shown.containsAll(_shown)) setState(() => _shown = shown);
    _clock.beat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final size = c.biggest;
      final grey = widget.sky.weather == Weather.cloudy || widget.sky.weather == Weather.rain;
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: SkyPainter(widget.sky)))),
          _cloud('cloud1', size, .10, .19, 200, 7, grey),
          _cloud('cloud2', size, .66, .27, 150, 11, grey),
          _cloud('cloud1', size, .52, .12, 110, 5, grey),
          if (grey) _cloud('cloud1', size, .32, .10, 240, 9, grey),
          if (grey) _cloud('cloud2', size, .86, .17, 210, 6, grey),
          for (final p in Place.values)
            if (_shown.contains(p))
              ListenableBuilder(
                key: ValueKey(p),
                listenable: _clock,
                child: SizedBox.fromSize(size: size, child: widget.builder(context, p, size, _clock)),
                builder: (_, child) => Transform.translate(offset: Offset((p.index - _clock.cam) * size.width, 0), child: child),
              ),
        ],
      );
    },
  );

  Widget _cloud(String name, Size size, double x, double y, double w, double speed, bool grey) => ListenableBuilder(
    listenable: _clock,
    child: RepaintBoundary(child: SpriteFrame(name, width: w, tint: grey ? const Color(0xFFDCE2EA) : null)),
    builder: (_, child) {
      final span = size.width + w * 2;
      final at = (x * size.width + _clock.time * speed - _clock.cam * size.width * .22 + w) % span - w;
      return Transform.translate(offset: Offset(at, y * size.height + 4 * math.sin(_clock.time * .5 + x * 9)), child: child);
    },
  );
}

class SkyPainter extends CustomPainter {
  const SkyPainter(this.mood);

  final SkyMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), mood.colors, const [0, .5, 1]));
    // Light from the top left; the moon is softer.
    final sun = mood.night ? const Color(0xB3FFFFFF) : const Color(0xF2FFFBEF);
    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.radial(Offset(size.width * .06, size.height * .02), size.width * (mood.night ? .6 : 1.05), [
          sun,
          sun.withValues(alpha: .4),
          sun.withValues(alpha: 0),
        ], const [0, .4, 1]),
    );
    if (mood.night) {
      final r = math.Random(5);
      for (var i = 0; i < 26; i++) {
        canvas.drawCircle(
          Offset(r.nextDouble() * size.width, r.nextDouble() * size.height * .42),
          .8 + r.nextDouble() * 1.5,
          Paint()..color = Color.fromRGBO(255, 255, 255, .5 + r.nextDouble() * .5),
        );
      }
    }
    if (mood.weather == Weather.rainbow) {
      const bands = [Color(0x66FF8A7A), Color(0x66FFC46B), Color(0x66FFF08A), Color(0x6699DE8D), Color(0x667CC8F5), Color(0x66B79BEA)];
      for (var i = 0; i < bands.length; i++) {
        canvas.drawCircle(
          Offset(size.width * .5, size.height * .56),
          size.width * (.78 - i * .030),
          Paint()
            ..color = bands[i]
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * .031,
        );
      }
    }
    if (mood.glow) {
      canvas.drawRect(
        all,
        Paint()
          ..shader = ui.Gradient.radial(Offset(size.width * .5, size.height * .5), size.width * .8, const [Color(0x59FFD566), Color(0x00FFD566)]),
      );
    }
  }

  @override
  bool shouldRepaint(SkyPainter old) => old.mood != mood;
}
