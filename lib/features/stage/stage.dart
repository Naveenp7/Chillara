import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../core/money/money.dart';
import '../../creatures/actor.dart';
import '../../creatures/atlas.dart';
import '../../creatures/cast.dart';
import '../../creatures/creature_view.dart';
import '../shell/nav_bar.dart';
import 'day_log.dart';

/// Sky, clouds, the island and close-ups, joined by one moving camera.
class Stage extends StatefulWidget {
  const Stage({super.key, required this.place, required this.log, required this.actors});

  final Place place;
  final DayLog log;
  final Map<Cast, Actor> actors;

  @override
  State<Stage> createState() => _StageState();
}

class _StageState extends State<Stage> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _frame = ValueNotifier(0);
  late final _cam = Spring(widget.place.index.toDouble(), stiffness: 170, damping: .92);
  double _time = 0;

  @override
  void initState() {
    super.initState();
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
      if (_cam.resting) return;
      _cam.jump(_cam.target);
    } else {
      _time += dt;
      _cam.tick(dt);
    }
    _frame.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final size = c.biggest;
      return ListenableBuilder(
        listenable: _frame,
        builder: (context, _) {
          final cam = _cam.x;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Sky()))),
              _cloud('cloud1', size, .10, .15, 200, 7, cam),
              _cloud('cloud2', size, .66, .25, 150, 11, cam),
              _cloud('cloud1', size, .52, .085, 110, 5, cam),
              for (final p in Place.values)
                if ((cam - p.index).abs() < .98)
                  Positioned(
                    key: ValueKey(p),
                    left: (p.index - cam) * size.width,
                    top: 0,
                    width: size.width,
                    height: size.height,
                    child: p == Place.world
                        ? _World(size: size, log: widget.log, actors: widget.actors, time: _time, drift: cam)
                        : _CloseUp(who: Cast.values[p.index - 1], size: size),
                  ),
            ],
          );
        },
      );
    },
  );

  Widget _cloud(String name, Size size, double x, double y, double w, double speed, double cam) {
    final span = size.width + w * 2;
    final at = (x * size.width + _time * speed - cam * size.width * .22 + w) % span - w;
    return Positioned(
      left: at,
      top: y * size.height + 4 * math.sin(_time * .5 + x * 9),
      child: SpriteFrame(name, width: w),
    );
  }
}

class _Sky extends CustomPainter {
  const _Sky();

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas
      ..drawRect(
        all,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, size.height),
            const [Color(0xFFCDE9FF), Tint.skyTop, Tint.skyLow],
            const [0, .45, 1],
          ),
      )
      // Morning light from the top left.
      ..drawRect(
        all,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset(size.width * .06, size.height * .02),
            size.width * 1.05,
            const [Color(0xF2FFFBEF), Color(0x66FFF9EC), Color(0x00FFFFFF)],
            const [0, .4, 1],
          ),
      );
  }

  @override
  bool shouldRepaint(_Sky old) => false;
}

class _World extends StatelessWidget {
  const _World({
    required this.size,
    required this.log,
    required this.actors,
    required this.time,
    required this.drift,
  });

  final Size size;
  final DayLog log;
  final Map<Cast, Actor> actors;
  final double time;
  final double drift;

  // Scene units, matching tools/blender/render_props.py (island).
  static const _across = 7.6, _lookZ = .75, _tilt = 11 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    final w = math.min(size.width * 1.3, 720.0);
    final h = w * 1240 / 1440;
    final unit = w / _across;
    final float = 5 * math.sin(time * .9);
    final left = (size.width - w) / 2 + drift * size.width * .12;
    final top = size.height * .50 - h * .5 + float;
    Offset ground(double x, double y) => Offset(
      left + w / 2 + x * unit,
      top + h / 2 - (-_lookZ * math.cos(_tilt) + y * math.sin(_tilt)) * unit,
    );

    Widget creature(Cast who, double x, double y, double scale) {
      final box = 3.7 * unit * scale;
      final g = AtlasStore.instance.sprites[who.name]?.ground ?? .8;
      final at = ground(x, y);
      final a = actors[who]!;
      return Positioned(
        left: at.dx - box / 2,
        top: at.dy - box * g,
        width: box,
        height: box,
        child: _Pokeable(who: who, actor: a, size: box),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(left: left, top: top, child: SpriteFrame('island', width: w)),
        creature(Cast.theepori, 1.18, -.05, .80),
        creature(Cast.biri, -1.36, -.10, .80),
        creature(Cast.chillu, -.08, -1.75, .66),
        Positioned.fill(
          child: ListenableBuilder(
            listenable: log,
            builder: (_, _) => Stack(clipBehavior: Clip.none, children: _bubbles(top)),
          ),
        ),
      ],
    );
  }

  /// Payments made in this session float above the island.
  List<Widget> _bubbles(double islandTop) {
    final items = log.items.reversed.take(5).toList();
    const spots = [Offset(.30, -34), Offset(.70, -48), Offset(.50, -104), Offset(.24, -122), Offset(.77, -130)];
    return [
      for (var i = 0; i < items.length; i++)
        Positioned(
          key: ValueKey(items[i].id),
          left: size.width * spots[items[i].id % 5].dx - 60,
          top: islandTop + 54 + spots[items[i].id % 5].dy + 5 * math.sin(time * 1.1 + items[i].id * 1.7),
          width: 120,
          child: Center(child: _Bubble(items[i])),
        ),
    ];
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.fed);

  final Fed fed;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: calm(context) ? 1.0 : 0.0, end: 1.0),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutBack,
    builder: (_, t, child) => Transform.scale(scale: t, child: child),
    child: Semantics(
      label: '${fed.who.category}, ${Money.format(fed.paise)}',
      excludeSemantics: true,
      child: CustomPaint(
        painter: _BubblePainter(fed.who.color),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
          child: Text(
            Money.format(fed.paise),
            maxLines: 1,
            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
            style: Type.display(18),
          ),
        ),
      ),
    ),
  );
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2));
    canvas
      ..drawRRect(
        r.shift(const Offset(3, 6)),
        Paint()
          ..color = color.withValues(alpha: .28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..drawRRect(
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset(size.width * .3, size.height * .1),
            size.width * .9,
            [const Color(0xFFFFFFFF), Color.lerp(color, Tint.paper, .62)!],
          ),
      )
      ..drawOval(
        Rect.fromLTWH(size.height * .38, size.height * .13, size.height * .42, size.height * .16),
        Paint()..color = const Color(0xE6FFFFFF),
      );
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.color != color;
}

class _Pokeable extends StatelessWidget {
  const _Pokeable({required this.who, required this.actor, required this.size});

  final Cast who;
  final Actor actor;
  final double size;

  @override
  Widget build(BuildContext context) {
    void poke() {
      HapticFeedback.lightImpact();
      actor.play(actor.clip == 'poke' ? 'happy' : 'poke');
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CreatureView(actor, size: size, shadow: who.color),
        // Touch only the character, not the empty corners of its frame.
        Positioned.fill(
          left: size * .22,
          right: size * .22,
          top: size * .28,
          bottom: size * .15,
          child: Semantics(
            button: true,
            label: who.label,
            onTap: poke,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => actor.press(),
              onTapUp: (_) => actor.release(),
              onTapCancel: actor.release,
              onTap: poke,
            ),
          ),
        ),
      ],
    );
  }
}

/// One character, large, turned with a finger.
class _CloseUp extends StatefulWidget {
  const _CloseUp({required this.who, required this.size});

  final Cast who;
  final Size size;

  @override
  State<_CloseUp> createState() => _CloseUpState();
}

class _CloseUpState extends State<_CloseUp> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _turn = ValueNotifier(0.0);
  double _speed = 0;
  bool _held = false;
  double _wait = .35;

  static const _step = 13.0;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    if (_held) return;
    if (_wait > 0) {
      // One gentle turn on arrival shows that it can be turned.
      _wait -= dt;
      if (_wait <= 0 && !calm(context)) _speed = 44;
      return;
    }
    if (_speed.abs() > .5) {
      _turn.value += _speed * dt;
      _speed *= math.exp(-1.85 * dt);
    } else if (_speed != 0) {
      _speed = 0;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final box = math.min(size.width * 1.42, size.height * .68);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) {
        _held = true;
        _wait = 0;
        _speed = 0;
      },
      onHorizontalDragUpdate: (d) => _turn.value += d.delta.dx / _step,
      onHorizontalDragEnd: (d) {
        _held = false;
        _speed = (d.velocity.pixelsPerSecond.dx / _step).clamp(-90, 90);
      },
      onHorizontalDragCancel: () => _held = false,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: (size.width - box) / 2,
            top: size.height * .50 - box * .60,
            child: Semantics(
              label: '${widget.who.label}, drag to turn',
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size.square(box),
                  painter: _TurnPainter(widget.who, _turn),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.paddingOf(context).top + size.height * .06,
            child: Center(
              child: Text(widget.who.label, style: Type.display(44)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TurnPainter extends CustomPainter {
  _TurnPainter(this.who, this.turn) : super(repaint: Listenable.merge([turn, AtlasStore.instance]));

  final Cast who;
  final ValueNotifier<double> turn;

  @override
  void paint(Canvas canvas, Size size) {
    final info = AtlasStore.instance.sprites[who.name];
    final clip = info?.clips['turn'];
    if (info == null || clip == null) return;
    paintContact(
      canvas,
      Offset(size.width / 2, info.ground * size.height - size.height * .012),
      info.foot * size.width,
      who.color,
      1,
    );
    paintFrame(canvas, size, clip, turn.value.floor() % clip.count, 1);
  }

  @override
  bool shouldRepaint(_TurnPainter old) => old.who != who;
}
