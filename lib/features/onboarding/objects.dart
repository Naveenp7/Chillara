import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../creatures/actor.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';

/// A big knob. One notch is ₹1,000; the waterfall beside it grows.
class SalaryDial extends StatefulWidget {
  const SalaryDial({super.key, required this.paise, required this.onChanged});

  final int paise;
  final ValueChanged<int> onChanged;

  @override
  State<SalaryDial> createState() => _SalaryDialState();
}

class _SalaryDialState extends State<SalaryDial> with SingleTickerProviderStateMixin {
  late final _flow = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  static const _notch = 100000, _perTurn = 24;
  late double _angle = widget.paise / _notch / _perTurn * math.pi * 2;
  double? _last;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calm(context)) _flow.stop();
  }

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  void _turn(Offset local, double size, {bool start = false}) {
    final a = (local - Offset(size / 2, size / 2)).direction;
    if (!start && _last != null) {
      var d = a - _last!;
      if (d > math.pi) d -= math.pi * 2;
      if (d < -math.pi) d += math.pi * 2;
      _angle = math.max(0, _angle + d);
      final v = (_angle / (math.pi * 2) * _perTurn).round() * _notch;
      if (v != widget.paise) {
        Feel.tick();
        widget.onChanged(v);
      }
    }
    _last = a;
  }

  Future<void> _type() async {
    final c = TextEditingController(text: widget.paise == 0 ? '' : plainRupees(widget.paise));
    final v = await showPaper<int>(
      context,
      (x) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Field('Every month', controller: c, number: true, prefix: '₹ ', autofocus: true, onDone: (s) => Navigator.pop(x, parsePaise(s))),
          ToyButton('Done', onTap: () => Navigator.pop(x, parsePaise(c.text))),
        ],
      ),
    );
    if (v == null) return;
    _angle = v / _notch / _perTurn * math.pi * 2;
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = math.min(box.maxHeight - 76, box.maxWidth * .62).clamp(120.0, 300.0);
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: AnimatedBuilder(animation: _flow, builder: (_, _) => CustomPaint(painter: _Falls(_flow.value, clamp01(widget.paise / 12000000))))),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Press(
                label: '${Money.format(widget.paise)}. Type it instead',
                onTap: _type,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                  decoration: BoxDecoration(color: Tint.paper.withValues(alpha: .85), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(Money.format(widget.paise), textScaler: TextScaler.noScaling, style: Type.display(38)))),
                      const SizedBox(width: 8),
                      const Icon(Icons.edit_rounded, size: 18, color: Tint.inkSoft),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Semantics(
                slider: true,
                label: 'Salary dial',
                value: Money.format(widget.paise),
                increasedValue: Money.format(widget.paise + _notch),
                decreasedValue: Money.format(math.max(0, widget.paise - _notch)),
                onIncrease: () => widget.onChanged(widget.paise + _notch),
                onDecrease: () => widget.onChanged(math.max(0, widget.paise - _notch)),
                child: GestureDetector(
                  onPanStart: (d) => _turn(d.localPosition, size, start: true),
                  onPanUpdate: (d) => setState(() => _turn(d.localPosition, size)),
                  onPanEnd: (_) => _last = null,
                  child: CustomPaint(size: Size.square(size), painter: _Knob(_angle)),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

class _Falls extends CustomPainter {
  _Falls(this.t, this.k);
  final double t, k;

  @override
  void paint(Canvas canvas, Size size) {
    if (k <= 0) return;
    final w = size.width * (.10 + .62 * math.sqrt(k)), left = (size.width - w) / 2;
    final r = Rect.fromLTWH(left, 14, w, size.height + 60);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(w * .2)),
      Paint()..shader = ui.Gradient.linear(r.topLeft, r.topRight, const [Color(0x8814A8A0), Color(0x665FD3C6), Color(0x8814A8A0)], const [0, .45, 1]),
    );
    canvas.save();
    canvas.clipRect(r);
    final p = Paint()
      ..color = const Color(0x88FFFFFF)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 16; i++) {
      final x = left + w * ((i * .618) % 1), len = 26.0 + (i * 37 % 40), v = 1 + i % 3;
      final y = ((t * v + i * .37) % 1) * (r.height + len) - len;
      canvas.drawLine(Offset(x, y), Offset(x, y + len), p..strokeWidth = 2.0 + i % 3);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Falls old) => old.t != t || old.k != k;
}

class _Knob extends CustomPainter {
  _Knob(this.angle);
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2;
    canvas.drawCircle(c + Offset(r * .05, r * .10), r * .95, Paint()..color = const Color(0x40744A10)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    canvas.drawCircle(c, r * .96, Paint()..color = const Color(0xFFE79A00));
    canvas.drawCircle(
      c,
      r * .90,
      Paint()..shader = ui.Gradient.radial(c - Offset(r * .35, r * .4), r * 1.5, const [Color(0xFFFFE08A), Tint.gold, Color(0xFFF2A200)], const [0, .5, 1]),
    );
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(angle);
    for (var i = 0; i < 24; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(0, -r * .88), width: 5, height: r * .10), const Radius.circular(3)),
        Paint()..color = const Color(0x55744A10),
      );
      canvas.rotate(math.pi / 12);
    }
    canvas.drawCircle(Offset(0, -r * .62), r * .14, Paint()..color = const Color(0x55744A10));
    canvas.drawCircle(Offset(0, -r * .63), r * .115, Paint()..color = Tint.paper);
    canvas.restore();
    canvas.drawCircle(c, r * .36, Paint()..shader = ui.Gradient.radial(c + Offset(r * .15, r * .2), r * .6, const [Color(0xFFFFD25C), Color(0xFFF0A818)]));
    final t = TextPainter(text: TextSpan(text: '₹', style: Type.display(r * .42, color: const Color(0xCC744A10))), textDirection: TextDirection.ltr)..layout();
    t.paint(canvas, c - Offset(t.width / 2, t.height / 2));
  }

  @override
  bool shouldRepaint(_Knob old) => old.angle != angle;
}

/// Thirty-one days on a ring; drag the coin or tap a day.
class DayRing extends StatelessWidget {
  const DayRing({super.key, required this.day, required this.onChanged});

  final int day;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = math.min(box.maxHeight - 8, box.maxWidth - 30).clamp(200.0, 380.0);
      void pick(Offset p) {
        final a = (p - Offset(size / 2, size / 2)).direction + math.pi / 2;
        final d = ((a / (math.pi * 2) * 31).round() % 31) + 1;
        if (d != day) {
          Feel.tick();
          onChanged(d);
        }
      }

      return Center(
        child: Semantics(
          slider: true,
          label: 'Payday',
          value: '$day',
          increasedValue: '${day % 31 + 1}',
          decreasedValue: '${(day + 29) % 31 + 1}',
          onIncrease: () => onChanged(day % 31 + 1),
          onDecrease: () => onChanged((day + 29) % 31 + 1),
          child: GestureDetector(
            onTapDown: (d) => pick(d.localPosition),
            onPanUpdate: (d) => pick(d.localPosition),
            child: TweenAnimationBuilder(
              // Follows by the shorter way round.
              tween: Tween(end: day.toDouble()),
              duration: const Duration(milliseconds: 120),
              builder: (_, _, _) => CustomPaint(size: Size.square(size), painter: _Ring(day)),
            ),
          ),
        ),
      );
    },
  );
}

class _Ring extends CustomPainter {
  _Ring(this.day);
  final int day;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2 - 20;
    canvas.drawCircle(c + const Offset(3, 7), r, Paint()..color = const Color(0x1F6B4A2B)..style = PaintingStyle.stroke..strokeWidth = 38..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawCircle(c, r, Paint()..color = Tint.paper..style = PaintingStyle.stroke..strokeWidth = 38);
    void text(String s, Offset at, double fs, Color col) {
      final t = TextPainter(text: TextSpan(text: s, style: Type.display(fs, color: col)), textDirection: TextDirection.ltr)..layout();
      t.paint(canvas, at - Offset(t.width / 2, t.height / 2));
    }

    for (var d = 1; d <= 31; d++) {
      final a = (d - 1) / 31 * math.pi * 2 - math.pi / 2;
      final at = c + Offset(math.cos(a), math.sin(a)) * r;
      if (d == day) {
        canvas.drawCircle(at + const Offset(2, 4), 24, Paint()..color = const Color(0x40744A10)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        canvas.drawCircle(at, 24, Paint()..color = Tint.gold);
        text('$d', at, 22, Tint.ink);
      } else {
        text('$d', at, 13, Tint.inkSoft);
      }
    }
    text('$day', c - const Offset(0, 4), size.width * .28, Tint.ink);
  }

  @override
  bool shouldRepaint(_Ring old) => old.day != day;
}

/// A phone message turns into a coin and lands in a mouth. Loops.
class UpiMagic extends StatefulWidget {
  const UpiMagic({super.key, required this.who});
  final Critter who;

  @override
  State<UpiMagic> createState() => _UpiMagicState();
}

class _UpiMagicState extends State<UpiMagic> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400));
  late final _actor = Actor(widget.who.sprite);
  bool _fed = false;

  @override
  void initState() {
    super.initState();
    _t.addListener(() {
      if (_t.value < .4) _fed = false;
      if (_t.value > .46 && _t.value < .68) _actor.openMouth();
      if (_t.value >= .68 && !_fed) {
        _fed = true;
        _actor.swallow();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    calm(context) ? _t.value = .3 : _t.repeat();
  }

  @override
  void dispose() {
    _t.dispose();
    _actor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final h = box.maxHeight, w = box.maxWidth, s = math.min(h * .62, 230.0);
      final mouth = AtlasStore.instance.sprites[widget.who.sprite]?.mouth ?? const Offset(.5, .5);
      final from = Offset(w / 2, h * .14), to = Offset(w / 2 - s / 2 + s * mouth.dx, h - s + s * mouth.dy);
      return Semantics(
        image: true,
        label: 'A payment message becomes a coin and feeds a creature',
        child: Stack(
          children: [
            Positioned(left: (w - s) / 2, top: h - s, child: CreatureView(_actor, size: s, shadow: widget.who.color)),
            AnimatedBuilder(
              animation: _t,
              builder: (_, _) {
                final t = _t.value;
                final come = Curves.easeOutBack.transform(clamp01(t / .14));
                final melt = Curves.easeInOut.transform(clamp01((t - .34) / .12));
                final fall = clamp01((t - .48) / .20);
                // Must stay Positioned, or the Stack shrinks around it.
                if (t > .68) return const Positioned(left: 0, top: 0, child: SizedBox.shrink());
                final at = Offset(lerp(from.dx, to.dx, fall), lerp(from.dy, to.dy, fall * fall) - 50 * math.sin(fall * math.pi));
                final cw = lerp(math.min(290, w - 40), 46, melt), ch = lerp(64, 46, melt);
                return Positioned(
                  left: at.dx - cw / 2,
                  top: at.dy - ch / 2 - (1 - come) * 90,
                  child: Transform.scale(
                    scale: 1 - .4 * fall * fall,
                    child: Container(
                      width: cw,
                      height: ch,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Color.lerp(Tint.paper, Tint.gold, melt), borderRadius: BorderRadius.circular(23), boxShadow: softShadow),
                      child: melt < .5
                          ? Opacity(opacity: 1 - melt * 2, child: FittedBox(child: Text('  ₹180 · Sree Krishna Bakery  ', style: Type.body(16, weight: 700))))
                          : Text('₹', textScaler: TextScaler.noScaling, style: Type.display(26)),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

/// The folded map with drifting mist over it.
class FoggyMap extends StatefulWidget {
  const FoggyMap({super.key});

  @override
  State<FoggyMap> createState() => _FoggyMapState();
}

class _FoggyMapState extends State<FoggyMap> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: const Duration(seconds: 40));
  ui.FragmentShader? _mist;

  @override
  void initState() {
    super.initState();
    Shaders.load('mist').then((s) => mounted ? setState(() => _mist = s) : s.dispose());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    calm(context) ? _t.stop() : _t.repeat();
  }

  @override
  void dispose() {
    _t.dispose();
    _mist?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = math.min(box.maxHeight, box.maxWidth * .8);
      return Center(
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: s,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SpriteFrame('map', width: s * .86),
                if (_mist != null) Positioned.fill(child: AnimatedBuilder(animation: _t, builder: (_, _) => CustomPaint(painter: _MistPainter(_mist!, _t.value * 40)))),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _MistPainter extends CustomPainter {
  _MistPainter(this.shader, this.time);
  final ui.FragmentShader shader;
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time)
      ..setFloat(3, .93)
      ..setFloat(4, .97)
      ..setFloat(5, 1)
      ..setFloat(6, .82);
    final r = Offset.zero & size;
    canvas
      ..saveLayer(r, Paint())
      ..drawRect(r, Paint()..shader = shader)
      // Soft round edge, so the mist has no border.
      ..drawRect(
        r,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.radial(r.center, size.width / 2, const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], const [0, .55, 1]),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_MistPainter old) => old.time != time;
}

/// The sun or moon on its path; between 8 in the morning and 10 at night.
class SunArc extends StatelessWidget {
  const SunArc({super.key, required this.minute, required this.onChanged});

  final int minute;
  final ValueChanged<int> onChanged;
  static const first = 8 * 60, last = 22 * 60;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = math.min(box.maxHeight, 330.0);
      final r = math.min(w * .40, h - 70), c = Offset(w / 2, h - 24);
      void drag(Offset p) {
        final a = clamp01(((p - c).direction + math.pi) / math.pi);
        // Below the horizon keep the nearer end.
        final k = p.dy > c.dy ? (p.dx < c.dx ? 0.0 : 1.0) : a;
        final m = first + (k * (last - first) / 15).round() * 15;
        if (m != minute) {
          Feel.tick();
          onChanged(m);
        }
      }

      return Center(
        child: Semantics(
          slider: true,
          label: 'Reminder time',
          value: clock(minute),
          increasedValue: clock(math.min(last, minute + 15)),
          decreasedValue: clock(math.max(first, minute - 15)),
          onIncrease: () => onChanged(math.min(last, minute + 15)),
          onDecrease: () => onChanged(math.max(first, minute - 15)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => drag(d.localPosition),
            onPanUpdate: (d) => drag(d.localPosition),
            child: CustomPaint(size: Size(w, h), painter: _Arc(minute, c, r)),
          ),
        ),
      );
    },
  );
}

class _Arc extends CustomPainter {
  _Arc(this.minute, this.c, this.r);
  final int minute;
  final Offset c;
  final double r;

  @override
  void paint(Canvas canvas, Size size) {
    final k = (minute - SunArc.first) / (SunArc.last - SunArc.first), night = minute >= 18 * 60 + 30;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), math.pi, math.pi, false, Paint()..color = const Color(0x88FFFFFF)..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round);
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), math.pi, math.pi * k, false, Paint()..color = night ? const Color(0xFFB9A7E8) : Tint.gold..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round);
    canvas.drawLine(Offset(c.dx - r - 30, c.dy), Offset(c.dx + r + 30, c.dy), Paint()..color = const Color(0x331F2A37)..strokeWidth = 3..strokeCap = StrokeCap.round);
    final at = c + Offset(math.cos(math.pi + math.pi * k), math.sin(math.pi + math.pi * k)) * r;
    canvas.drawCircle(at + const Offset(3, 6), 30, Paint()..color = const Color(0x33744A10)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
    if (night) {
      canvas.drawCircle(at, 30, Paint()..color = const Color(0xFFF3EFFF));
      for (final (dx, dy, q) in const [(-8.0, -6.0, 6.0), (9.0, 4.0, 4.5), (-4.0, 11.0, 3.5)]) {
        canvas.drawCircle(at + Offset(dx, dy), q, Paint()..color = const Color(0xFFD9CFF5));
      }
    } else {
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5;
        canvas.drawLine(at + Offset(math.cos(a), math.sin(a)) * 34, at + Offset(math.cos(a), math.sin(a)) * 43, Paint()..color = Tint.gold..strokeWidth = 6..strokeCap = StrokeCap.round);
      }
      canvas.drawCircle(at, 29, Paint()..shader = ui.Gradient.radial(at - const Offset(8, 9), 44, const [Color(0xFFFFE595), Tint.gold]));
    }
    final t = TextPainter(text: TextSpan(text: clock(minute), style: Type.display(40)), textDirection: TextDirection.ltr)..layout();
    t.paint(canvas, Offset(c.dx - t.width / 2, c.dy - r * .52));
  }

  @override
  bool shouldRepaint(_Arc old) => old.minute != minute || old.r != r;
}

/// The first egg. A few shakes, a flash, and someone looks out.
class HatchingEgg extends StatefulWidget {
  const HatchingEgg({super.key, required this.who, required this.onHatched});

  final Critter who;
  final VoidCallback onHatched;

  @override
  State<HatchingEgg> createState() => _HatchingEggState();
}

class _HatchingEggState extends State<HatchingEgg> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final _actor = Actor(widget.who.sprite);
  bool _out = false;

  @override
  void initState() {
    super.initState();
    AtlasStore.instance.warm(widget.who.sprite, ['idle', 'happy']);
    _t.addListener(() {
      if (_t.value > .55 && !_out) {
        _out = true;
        Feel.creature(widget.who.sprite);
        _actor.play('happy');
        widget.onHatched();
      }
    });
  }

  @override
  void dispose() {
    _t.dispose();
    _actor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = math.min(box.maxHeight, 300.0);
      return Center(
        child: Press(
          label: _out ? widget.who.name : 'Hatch the egg',
          onTap: _out ? () => _actor.play('happy') : () => calm(context) ? _t.value = 1 : _t.forward(),
          child: SizedBox.square(
            dimension: s,
            child: AnimatedBuilder(
              animation: _t,
              builder: (_, _) {
                final t = _t.value;
                final shake = t < .5 ? math.sin(t * 90) * .22 * t : 0.0;
                final burst = clamp01((t - .5) / .4);
                return Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    if (t > .5) Positioned.fill(child: CustomPaint(painter: _Shells(burst))),
                    if (t > .5)
                      Transform.scale(scale: lerp(.5, 1, Curves.easeOutBack.transform(burst)), alignment: Alignment.bottomCenter, child: CreatureView(_actor, size: s, shadow: widget.who.color, tint: widget.who.tint))
                    else
                      Transform.rotate(angle: shake, alignment: Alignment.bottomCenter, child: Face(Critter.egg, size: s * .74)),
                  ],
                );
              },
            ),
          ),
        ),
      );
    },
  );
}

class _Shells extends CustomPainter {
  _Shells(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * .55);
    canvas.drawCircle(c, size.width * .55 * t, Paint()..color = Tint.paper.withValues(alpha: .7 * (1 - t)));
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + .3, d = size.width * (.18 + .42 * t);
      final at = c + Offset(math.cos(a) * d, math.sin(a) * d + 130 * t * t);
      final p = Path()
        ..moveTo(at.dx, at.dy - 9)
        ..lineTo(at.dx + 9, at.dy + 5)
        ..lineTo(at.dx - 8, at.dy + 7)
        ..close();
      canvas.drawPath(p, Paint()..color = (i.isEven ? const Color(0xFFFBF3F8) : const Color(0xFFD9CDE8)).withValues(alpha: 1 - t));
    }
  }

  @override
  bool shouldRepaint(_Shells old) => old.t != t;
}
