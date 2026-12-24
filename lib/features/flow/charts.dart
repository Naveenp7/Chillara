import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../creatures/critter.dart';
import '../../engine/cycle.dart';
import '../../engine/day.dart';
import '../../engine/facts.dart';
import '../../engine/insights.dart';
import '../../engine/ledger.dart';

/// Four small toys that show when and where money moves. Tap for exact figures.
class ChartsPage extends ConsumerWidget {
  const ChartsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger, today = ref.watch(todayProvider), c = l.cycle(today);
    final recent = [for (final t in l.between(today - 89, today)) if (t.commitmentId == null) t];
    return PaperPage(
      title: 'Patterns',
      children: recent.isEmpty
          ? [Padding(padding: const EdgeInsets.all(40), child: Text('Nothing yet', textAlign: TextAlign.center, style: Type.display(24, color: Tint.inkSoft)))]
          : [
              _Card('Creature race', 'this month', CreatureRace(l, c)),
              _Card('Pebble days', 'this month', PebbleMonth(byDay(l, c.start, c.end), c, today)),
              _Card('Day ring', '90 days', DayRingChart(byHour(l, recent))),
              _Card('Hills', '12 weeks', Hills(l, today)),
            ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.title, this.span, this.child);
  final String title, span;
  final Widget child;

  @override
  Widget build(BuildContext context) => Paper(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [Expanded(child: Text(title, style: Type.display(22))), Text(span, style: Type.body(13, color: Tint.inkSoft))],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

/// The exact figure under a chart, with room kept so nothing jumps.
class _Read extends StatelessWidget {
  const _Read(this.label, this.paise);
  final String label;
  final int paise;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      children: [Expanded(child: Text(label, style: Type.body(15, color: Tint.inkSoft, weight: 700))), Text(Money.format(paise), style: Type.display(22))],
    ),
  );
}

/// Creatures on a track; the one that ate most leads.
class CreatureRace extends StatelessWidget {
  const CreatureRace(this.l, this.c, {super.key});
  final Ledger l;
  final Cycle c;

  @override
  Widget build(BuildContext context) {
    final by = l.byCategory(l.inCycle(c).where((t) => t.commitmentId == null));
    final runners = [
      for (final e in by.entries)
        if (l.category(e.key) case final x? when e.value > 0) (x, e.value),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    if (runners.isEmpty) return Text('At the starting line', style: Type.body(15, color: Tint.inkSoft));
    final most = runners.first.$2;
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          for (final (i, (x, v)) in runners.take(8).indexed)
            Semantics(
              label: '${x.name}, ${Money.format(v)}',
              excludeSemantics: true,
              child: SizedBox(
                height: 46,
                child: TweenAnimationBuilder(
                  tween: Tween(begin: calm(context) ? 1.0 : 0.0, end: 1.0),
                  duration: Duration(milliseconds: 700 + i * 60),
                  curve: Curves.easeOutCubic,
                  builder: (_, t, _) {
                    final track = box.maxWidth - 92, at = 40 + (track - 40) * v / most * t;
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Positioned(left: 0, width: track, height: 18, child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFFF1F4F6), borderRadius: BorderRadius.circular(9)))),
                        Positioned(left: 0, width: at - 14, height: 18, child: DecoratedBox(decoration: BoxDecoration(color: Color.lerp(Color(x.colour), Tint.paper, .25), borderRadius: BorderRadius.circular(9)))),
                        Positioned(left: at - 42, child: Transform.translate(offset: Offset(0, t < 1 ? -5 * math.sin(t * math.pi * 6).abs() : 0), child: Face(Critter.of(x), size: 42))),
                        Positioned(right: 0, width: 86, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: Text(Money.format(v), style: Type.display(17)))),
                      ],
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Every day a pebble; the area grows with the amount.
class PebbleMonth extends StatefulWidget {
  const PebbleMonth(this.days, this.c, this.today, {super.key});
  final Map<int, int> days;
  final Cycle c;
  final Day today;

  @override
  State<PebbleMonth> createState() => _PebbleMonthState();
}

class _PebbleMonthState extends State<PebbleMonth> {
  late int _at = widget.today;

  @override
  Widget build(BuildContext context) {
    final c = widget.c, most = widget.days.values.fold(1, math.max);
    final lead = c.start.weekday - 1, rows = ((lead + c.length) / 7).ceil();
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth / 7, cell = math.min(w, 46.0);
        return Column(
          children: [
            Row(children: [for (final d in weekdays) Expanded(child: Text(d[0], textAlign: TextAlign.center, style: Type.body(12, color: Tint.inkSoft)))]),
            SizedBox(
              height: rows * cell,
              child: Stack(
                children: [
                  for (var d = c.start; d <= c.end; d = d.plus(1))
                    Positioned(
                      left: (lead + d - c.start) % 7 * w,
                      top: (lead + d - c.start) ~/ 7 * cell,
                      width: w,
                      height: cell,
                      child: Semantics(
                        button: true,
                        label: '${shortDate(d.date)}, ${Money.format(widget.days[d] ?? 0)}',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            Feel.tick();
                            setState(() => _at = d);
                          },
                          child: CustomPaint(painter: _Pebble(d > widget.today ? null : math.max(0, widget.days[d] ?? 0) / most, _at == d, d)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            _Read('${weekdays[Day(_at).weekday - 1]}, ${shortDate(Day(_at).date)}', widget.days[_at] ?? 0),
          ],
        );
      },
    );
  }
}

class _Pebble extends CustomPainter {
  _Pebble(this.v, this.on, this.seed);

  /// Null is a day still to come.
  final double? v;
  final bool on;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) => pebble(canvas, size.center(Offset.zero), size.shortestSide / 2 - 3, v, on, seed);

  @override
  bool shouldRepaint(_Pebble old) => old.v != v || old.on != on;
}

void pebble(Canvas canvas, Offset c, double full, double? v, bool on, int seed) {
  if (v == null) {
    canvas.drawCircle(c, 2.5, Paint()..color = const Color(0x331F2A37));
    return;
  }
  final r = v == 0 ? 5.0 : 6 + (full - 6) * math.sqrt(v), turn = seed * 1.3;
  final colour = v == 0 ? const Color(0xFFD5DDE2) : Color.lerp(const Color(0xFF9ADCD6), const Color(0xFF0C7C77), v)!;
  // A slightly uneven stone.
  final p = Path();
  for (var i = 0; i <= 24; i++) {
    final a = i / 24 * math.pi * 2, q = r * (1 + .07 * math.sin(a * 2 + turn) + .04 * math.sin(a * 3 + turn * 2));
    final at = c + Offset(math.cos(a) * q, math.sin(a) * q * .92);
    i == 0 ? p.moveTo(at.dx, at.dy) : p.lineTo(at.dx, at.dy);
  }
  canvas
    ..drawPath(p.shift(const Offset(1.5, 3)), Paint()..color = const Color(0x2E203040)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2))
    ..drawPath(p, Paint()..shader = ui.Gradient.radial(c - Offset(r * .4, r * .45), r * 1.7, [Color.lerp(colour, Tint.paper, .45)!, colour]));
  if (on) canvas.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = Tint.ink);
}

class PebbleIcon extends CustomPainter {
  const PebbleIcon();

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, v) in const [(.2, .7, .5), (.52, .32, 1.0), (.80, .74, .25), (.50, .82, .1)]) {
      pebble(canvas, Offset(size.width * x, size.height * y), 16, v, false, (x * 10).round());
    }
  }

  @override
  bool shouldRepaint(PebbleIcon old) => false;
}

/// Twenty-four hours around a clock, noon on top.
class DayRingChart extends StatefulWidget {
  const DayRingChart(this.hours, {super.key});
  final List<int> hours;

  @override
  State<DayRingChart> createState() => _DayRingChartState();
}

class _DayRingChartState extends State<DayRingChart> {
  late int _at = widget.hours.indexOf(widget.hours.reduce(math.max));

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: 270,
      child: Semantics(
        slider: true,
        label: 'Hour',
        value: '${hourName(_at)}, ${Money.format(widget.hours[_at])}',
        increasedValue: hourName((_at + 1) % 24),
        decreasedValue: hourName((_at + 23) % 24),
        onIncrease: () => setState(() => _at = (_at + 1) % 24),
        onDecrease: () => setState(() => _at = (_at + 23) % 24),
        child: GestureDetector(
          onTapDown: (d) => _pick(d.localPosition),
          child: CustomPaint(
            painter: _RingPainter(widget.hours, _at),
            child: Center(
              child: ExcludeSemantics(
                child: SizedBox(
                  width: 92,
                  child: FittedBox(fit: BoxFit.scaleDown, child: Column(children: [Text(hourName(_at), style: Type.body(15, color: Tint.inkSoft, weight: 700)), Text(Money.format(widget.hours[_at]), style: Type.display(24))])),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  void _pick(Offset p) {
    final a = (p - const Offset(135, 135)).direction;
    Feel.tick();
    // Straight up is noon, clockwise.
    setState(() => _at = ((a + math.pi / 2) / (math.pi / 12) + 12).round() % 24);
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.hours, this.at);
  final List<int> hours;
  final int at;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), most = hours.fold(1, math.max);
    const inner = 56.0, reach = 58.0;
    canvas
      ..drawCircle(c, inner - 4, Paint()..color = const Color(0xFFF6F8F9))
      ..drawCircle(c, inner + reach + 4, Paint()..color = const Color(0x141F2A37)..style = PaintingStyle.stroke);
    for (var h = 0; h < 24; h++) {
      final a = (h - 12) * math.pi / 12 - math.pi / 2, len = 5 + reach * math.sqrt(hours[h] / most), k = hours[h] / most;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + dir * (inner + 6),
        c + dir * (inner + 1 + len),
        Paint()
          ..strokeWidth = 11
          ..strokeCap = StrokeCap.round
          ..color = hours[h] == 0 ? const Color(0xFFE3E9EC) : Color.lerp(const Color(0xFFFFD98A), const Color(0xFFD98300), k)!,
      );
      if (h == at) canvas.drawCircle(c + dir * (inner + reach + 12), 4, Paint()..color = Tint.ink);
    }
    for (final (h, s) in const [(12, 'noon'), (18, '6 pm'), (0, 'midnight'), (6, '6 am')]) {
      final a = (h - 12) * math.pi / 12 - math.pi / 2;
      final t = TextPainter(text: TextSpan(text: s, style: Type.body(11, color: Tint.inkSoft)), textDirection: TextDirection.ltr)..layout();
      final p = c + Offset(math.cos(a) * (size.width / 2 - (h % 12 == 6 ? 13 : 4)), math.sin(a) * (size.height / 2 - 4));
      // Sideways labels sit above their hour.
      t.paint(canvas, p - Offset(t.width / 2, t.height / 2 + (h % 12 == 6 ? 16 : 0)));
      t.dispose();
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.at != at || old.hours != hours;
}

/// Weekly totals as a hill walk.
class Hills extends StatefulWidget {
  const Hills(this.l, this.today, {super.key});
  final Ledger l;
  final Day today;

  @override
  State<Hills> createState() => _HillsState();
}

class _HillsState extends State<Hills> {
  int _at = 11;

  @override
  Widget build(BuildContext context) {
    final m = widget.today.monday;
    final weeks = [
      for (var i = 11; i >= 0; i--)
        math.max(0, widget.l.spent([for (final t in widget.l.between(m - 7 * i, m - 7 * i + 6)) if (t.commitmentId == null) t])),
    ];
    final start = m.plus(-7 * (11 - _at));
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, box) {
            void pick(Offset p) {
              final i = (p.dx / box.maxWidth * 12).floor().clamp(0, 11);
              if (i != _at) {
                Feel.tick();
                setState(() => _at = i);
              }
            }

            return Semantics(
              slider: true,
              label: 'Week',
              value: '${shortDate(start.date)}, ${Money.format(weeks[_at])}',
              onIncrease: () => setState(() => _at = math.min(11, _at + 1)),
              onDecrease: () => setState(() => _at = math.max(0, _at - 1)),
              increasedValue: 'later',
              decreasedValue: 'earlier',
              child: GestureDetector(
                onTapDown: (d) => pick(d.localPosition),
                onHorizontalDragUpdate: (d) => pick(d.localPosition),
                child: CustomPaint(size: Size(box.maxWidth, 150), painter: _HillPainter(weeks, _at)),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _Read(_at == 11 ? 'This week so far' : '${shortDate(start.date)} – ${shortDate(start.plus(6).date)}', weeks[_at]),
      ],
    );
  }
}

class _HillPainter extends CustomPainter {
  _HillPainter(this.v, this.at);
  final List<int> v;
  final int at;

  @override
  void paint(Canvas canvas, Size size) {
    final most = v.fold(1, math.max), step = size.width / v.length;
    Offset pt(int i) => Offset(step * (i + .5), size.height - 14 - (size.height - 44) * v[i] / most);
    final clip = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20));
    canvas
      ..save()
      ..clipRRect(clip)
      ..drawRRect(clip, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), const [Color(0xFFDDF1FF), Color(0xFFFFF6E2)]));
    canvas.drawCircle(Offset(size.width * .12, 26), 13, Paint()..color = const Color(0xFFFFD773));
    // Level tangents at every week: the line never rises above its values.
    final line = Path()..moveTo(-2, pt(0).dy);
    var last = Offset(-2, pt(0).dy);
    for (var i = 0; i < v.length; i++) {
      final p = pt(i), mid = (last.dx + p.dx) / 2;
      line.cubicTo(mid, last.dy, mid, p.dy, p.dx, p.dy);
      last = p;
    }
    line.lineTo(size.width + 2, last.dy);
    final land = Path.from(line)
      ..lineTo(size.width + 2, size.height)
      ..lineTo(-2, size.height)
      ..close();
    canvas
      ..drawPath(land, Paint()..shader = ui.Gradient.linear(Offset(0, 30), Offset(0, size.height), const [Color(0xFF8ED081), Color(0xFFCBEBBD)]))
      ..drawPath(line, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFF3F8F4A));
    final p = pt(at);
    canvas
      ..drawLine(p, Offset(p.dx, size.height), Paint()..color = const Color(0x331F2A37)..strokeWidth = 2)
      // A flag on the chosen week.
      ..drawLine(p, p - const Offset(0, 24), Paint()..color = Tint.ink..strokeWidth = 2.5..strokeCap = StrokeCap.round)
      ..drawPath(Path()..addPolygon([p - const Offset(0, 24), p + const Offset(15, -18.5), p - const Offset(0, 13)], true), Paint()..color = Tint.laterite)
      ..drawCircle(p, 5, Paint()..color = Tint.paper)
      ..drawCircle(p, 5, Paint()..color = Tint.ink..style = PaintingStyle.stroke..strokeWidth = 2.5)
      ..restore();
  }

  @override
  bool shouldRepaint(_HillPainter old) => old.at != at || old.v != v;
}
