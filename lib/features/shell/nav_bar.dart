import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../creatures/actor.dart';
import '../../creatures/creature_view.dart';

enum Place {
  world('World', 'house', Color(0xFFFF9C8A)),
  map('Map', 'map', Color(0xFF8FD67E)),
  flow('Flow', 'ribbon', Color(0xFF6FD6CC)),
  den('Den', 'egg', Color(0xFFFFC58F));

  const Place(this.label, this.icon, this.color);

  final String label;
  final String icon;
  final Color color;
}

/// Floating pill with four toy icons and the mascot in the middle.
class NavBar extends StatefulWidget {
  const NavBar({super.key, required this.place, required this.onPlace, required this.onAdd, required this.mascot});

  static const height = 70.0;
  static const coin = 92.0;

  final Place place;
  final ValueChanged<Place> onPlace;
  final VoidCallback onAdd;
  final Actor mascot;

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> with SingleTickerProviderStateMixin {
  static ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;

  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _repaint = ValueNotifier(0);

  // Slot positions 0..4; slot 2 is the coin.
  late final _lead = Spring(_slot(widget.place), stiffness: 420, damping: .74);
  late final _tail = Spring(_slot(widget.place), stiffness: 150, damping: .82);
  late final _lift = [
    for (final p in Place.values)
      Spring(p == widget.place ? 1 : 0, stiffness: 380, damping: .5),
  ];
  final _press = [for (final _ in Place.values) Spring(0, stiffness: 700, damping: .6)];
  final _clock = [for (final _ in Place.values) 1.0];
  late Color _color = widget.place.color;

  static double _slot(Place p) => (p.index < 2 ? p.index : p.index + 1).toDouble();

  @override
  void initState() {
    super.initState();
    _ticker.start();
    _loadShader();
  }

  Future<void> _loadShader() async {
    _program ??= await ui.FragmentProgram.fromAsset('assets/shaders/nav_liquid.frag');
    if (mounted) setState(() => _shader = _program!.fragmentShader());
  }

  @override
  void didUpdateWidget(NavBar old) {
    super.didUpdateWidget(old);
    if (old.place == widget.place) return;
    _lead.target = _tail.target = _slot(widget.place);
    for (final p in Place.values) {
      _lift[p.index].target = p == widget.place ? 1 : 0;
    }
    _clock[widget.place.index] = 0;
    if (calm(context)) {
      _lead.jump(_lead.target);
      _tail.jump(_tail.target);
      for (final s in _lift) {
        s.jump(s.target);
      }
      _clock[widget.place.index] = 1;
    }
    _repaint.value++;
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    final springs = [_lead, _tail, ..._lift, ..._press];
    final goal = widget.place.color;
    if (springs.every((s) => s.resting) && _clock.every((c) => c >= 1) && _color == goal) return;
    for (final s in springs) {
      s.tick(dt);
    }
    for (var i = 0; i < _clock.length; i++) {
      _clock[i] = math.min(1, _clock[i] + dt / .72);
    }
    _color = Color.lerp(_color, goal, clamp01(dt * 12))!;
    if ((_lead.x - _lead.target).abs() < .01) _color = goal;
    _repaint.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _shader?.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NavBar.height + 34,
      child: LayoutBuilder(
        builder: (context, box) {
          final slot = (box.maxWidth - 16) / 5;
          double centre(double s) => 8 + slot * (s + .5);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(top: 34, child: _pill(centre)),
              for (final p in Place.values)
                Positioned(
                  left: centre(_slot(p)) - slot / 2,
                  bottom: 0,
                  width: slot,
                  height: NavBar.height,
                  child: _tab(p),
                ),
              Positioned(
                left: centre(2) - NavBar.coin / 2,
                bottom: 2,
                width: NavBar.coin,
                height: NavBar.coin + 6,
                child: _MascotButton(actor: widget.mascot, onTap: widget.onAdd),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pill(double Function(double) centre) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(NavBar.height / 2),
      boxShadow: const [
        BoxShadow(color: Color(0x2B6B4A2B), blurRadius: 28, offset: Offset(6, 12)),
        BoxShadow(color: Color(0x14385070), blurRadius: 4, offset: Offset(1, 2)),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(NavBar.height / 2),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: CustomPaint(
          painter: _LiquidPainter(this, centre),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );

  Widget _tab(Place p) {
    final i = p.index;
    return Semantics(
      button: true,
      selected: widget.place == p,
      label: p.label,
      excludeSemantics: true,
      onTap: () => widget.onPlace(p),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press[i].target = 1,
        onTapCancel: () => _press[i].target = 0,
        onTapUp: (_) => _press[i].target = 0,
        onTap: () {
          HapticFeedback.selectionClick();
          _clock[i] = calm(context) ? 1 : 0;
          widget.onPlace(p);
        },
        child: ListenableBuilder(
          listenable: _repaint,
          builder: (_, _) {
            final up = _lift[i].x;
            final frame = _clock[i] >= 1 ? 0 : (_clock[i] * 16).floor();
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: const Size(48, 48),
                  painter: _IconShadow(p.color, up),
                ),
                Transform.translate(
                  offset: Offset(0, -9 * up),
                  child: Transform.scale(
                    scale: (1 + .16 * up) * (1 - .14 * _press[i].x),
                    child: SpriteFrame(p.icon, frame: frame, width: 51),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _IconShadow extends CustomPainter {
  _IconShadow(this.color, this.up);

  final Color color;
  final double up;

  @override
  void paint(Canvas canvas, Size size) => paintContact(
    canvas,
    Offset(size.width / 2 + 2 * up, size.height * .88 + 1.5 * up),
    size.width * (.30 - .03 * up),
    color,
    .55 + .35 * clamp01(up),
  );

  @override
  bool shouldRepaint(_IconShadow old) => old.up != up || old.color != color;
}

class _LiquidPainter extends CustomPainter {
  _LiquidPainter(this.s, this.centre) : super(repaint: s._repaint);

  final _NavBarState s;
  final double Function(double) centre;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2));
    canvas.drawRRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), const [
          Color(0xF2FFFFFF),
          Color(0xD9FFFBF4),
        ]),
    );
    final shader = s._shader;
    final y = size.height / 2;
    final a = Offset(centre(s._lead.x), y), b = Offset(centre(s._tail.x), y);
    const radius = 27.0;
    if (shader == null) {
      canvas.drawCircle(a, radius, Paint()..color = s._color);
    } else {
      final c = s._color;
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, a.dx)
        ..setFloat(3, a.dy)
        ..setFloat(4, b.dx)
        ..setFloat(5, b.dy)
        ..setFloat(6, radius)
        ..setFloat(7, c.r)
        ..setFloat(8, c.g)
        ..setFloat(9, c.b)
        ..setFloat(10, .62);
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
    }
    // A lit top edge makes the pill read as a solid object.
    canvas.drawRRect(
      r.deflate(.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), const [
          Color(0xFFFFFFFF),
          Color(0x00FFFFFF),
        ]),
    );
  }

  @override
  bool shouldRepaint(_LiquidPainter old) => true;
}

/// Chillu sits in the bar, blinks now and then, and squashes under the thumb.
class _MascotButton extends StatelessWidget {
  const _MascotButton({required this.actor, required this.onTap});

  final Actor actor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Add expense',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        actor.press();
      },
      onTapCancel: actor.release,
      onTapUp: (_) => actor.release(),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -NavBar.coin * .35,
            bottom: -NavBar.coin * .20,
            child: CreatureView(actor, size: NavBar.coin * 1.70, shadow: Tint.gold),
          ),
          Positioned(
            right: 6,
            bottom: 12,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Tint.ink,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 5, offset: Offset(1, 2))],
              ),
              child: const CustomPaint(painter: _Plus()),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Plus extends CustomPainter {
  const _Plus();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final p = Paint()
      ..color = Tint.paper
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(c - const Offset(5, 0), c + const Offset(5, 0), p)
      ..drawLine(c - const Offset(0, 5), c + const Offset(0, 5), p);
  }

  @override
  bool shouldRepaint(_Plus old) => false;
}
