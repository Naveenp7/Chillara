import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/day.dart';
import '../../engine/days.dart';
import '../../engine/insights.dart';
import '../../engine/ledger.dart';
import '../timeline/pickers.dart' show dayWord;
import '../timeline/timeline.dart' show TxRow;

/// Every day is an island. Pinching the World shrinks today into its week and
/// the week into its month; an island can be opened again.
class TimeLayer extends ConsumerStatefulWidget {
  const TimeLayer({super.key, required this.island, required this.onClosed, required this.onCovered});

  /// Where today's island stands in the World.
  final Rect island;
  final VoidCallback onClosed;

  /// Whether the World is hidden completely and may rest.
  final ValueChanged<bool> onCovered;

  @override
  ConsumerState<TimeLayer> createState() => TimeLayerState();
}

/// 0 is a day, 1 a week, 2 a month.
const _names = ['Day', 'Week', 'Month'];

class TimeLayerState extends ConsumerState<TimeLayer> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _beat = ValueNotifier(0.0);
  final _zoom = Spring(0, stiffness: 130, damping: .86);

  /// Sideways, in pages.
  final _pan = Spring(0, stiffness: 170, damping: .92);

  /// Dips to hide a jump to a page that is not next door.
  final _show = Spring(1, stiffness: 260, damping: 1);
  late Day _today = ref.read(todayProvider), _focus = _today;
  double? _pinchFrom;
  bool _covered = false, _closing = false, _dragging = false;

  Ledger? _for;
  int? _forMonth;
  Map<int, DayFact> _facts = const {};
  late Day _first;

  int get _level => _zoom.target.round().clamp(0, 2);
  bool get _home => _focus == _today;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _beat.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    final still = calm(context);
    if (_pinchFrom == null) still ? _zoom.jump(_zoom.target) : _zoom.tick(dt);
    if (!_dragging) still ? _pan.jump(_pan.target) : _pan.tick(dt);
    still ? _show.jump(1) : _show.tick(dt);
    final covered = _zoom.x > .5 || !_home;
    if (covered != _covered) widget.onCovered(_covered = covered);
    if (_closing && _pinchFrom == null && _zoom.x < .012) {
      _ticker.stop();
      return widget.onClosed();
    }
    if (!still) _beat.value += dt;
    // Quiet when nothing moves and motion is off.
    if (still && (_beat.value - _zoom.x).abs() > 1e-6) _beat.value = _zoom.x;
  }

  // -------------------------------------------------------------- moving

  void pinchStart(Offset at) {
    // Opening a page means opening the island under the fingers.
    if (_zoom.x > .6) {
      final d = _near(at);
      if (d != null && d != _focus) setState(() => _focus = d);
    }
    _closing = false;
    _pinchFrom = _zoom.x;
  }

  void pinch(double scale) {
    final from = _pinchFrom;
    if (from == null) return;
    _zoom.jump((from - math.log(scale) / math.ln2 * 1.1).clamp(-.03, 2.1));
  }

  void pinchEnd() {
    final from = _pinchFrom;
    if (from == null) return;
    _pinchFrom = null;
    // A third of the way is enough to go on.
    final d = _zoom.x - from, at = from.round();
    final to = d.abs() < .3 ? at : (d > 0 ? math.max(at + 1, (_zoom.x - .3).ceil()) : math.min(at - 1, (_zoom.x + .3).floor()));
    go(to.clamp(0, 2));
  }

  void go(int level, [Day? day]) {
    if (level != _level) Feel.light();
    setState(() {
      if (day != null) _focus = day;
      _zoom.target = level.toDouble();
      _closing = level == 0 && _home;
    });
  }

  /// One step towards the World. The World itself is today.
  void back() {
    if (_level == 0 && !_home) return go(1);
    home();
  }

  void home() {
    if (!_home) {
      final near = switch (_level) {
        2 => _focus.year == _today.year && _focus.month == _today.month,
        _ => _focus.monday == _today.monday,
      };
      if (!near || _level == 0) _show.jump(0);
      _show.target = 1;
      // From another day the way leads over the week.
      if (_level == 0) _zoom.jump(math.max(_zoom.x, near ? .5 : 1));
    }
    go(0, _today);
  }

  Day _shift(int by) => switch (_level) {
    0 => _focus.plus(by),
    1 => _focus.plus(by * 7),
    _ => Day.monthDay(_focus.year, _focus.month + by, _focus.dayOfMonth),
  };

  /// First and last day of the page [by] pages away.
  ({Day from, Day to}) _page(int by) {
    final d = _shift(by);
    return switch (_level) {
      0 => (from: d, to: d),
      1 => weekOf(d),
      _ => monthOf(d),
    };
  }

  bool _can(int by) => by < 0 ? _page(by).to >= _first : _page(by).from <= _today;

  void _turn(int by) {
    if (!_can(by)) return;
    Feel.tick();
    var to = _shift(by);
    if (to > _today) to = _today;
    if (to < _first) to = _first;
    setState(() {
      _focus = to;
      _closing = false;
      // The new page is already where the finger left it.
      _pan
        ..x += by
        ..target = 0;
    });
  }

  // -------------------------------------------------------------- places

  static final _wind = [for (var i = 0; i < 7; i++) (i.isEven ? .27 : .70) + const [.02, .02, -.05, -.03, .03, .03, -.02][i]];

  /// Middle and width of a day's island for the current zoom.
  (Offset, double) _spot(Day d, Size s, EdgeInsets pad) {
    final page = _pan.x, z = _zoom.x.clamp(0.0, 2.0);
    final top = pad.top + 128, low = s.height - pad.bottom - 190;

    (Offset, double) day() => d == _today && _home
        ? (widget.island.center, widget.island.width)
        : (Offset(s.width * (.5 + (d - _focus) + page), pad.top + 128 + (low - top) * .24), math.min(s.width * .86, (low - top) * .62));
    (Offset, double) week() {
      final i = d.weekday - 1, weeks = (d.monday - _focus.monday) ~/ 7, row = (low - top) / 7;
      return (Offset(s.width * (_wind[i] + weeks + page), top + row * (i + .5)), math.min(s.width * .40, row * 1.75));
    }

    (Offset, double) month() {
      final m = (d.year - _focus.year) * 12 + d.month - _focus.month, first = Day.of(d.year, d.month, 1);
      final slot = first.weekday - 1 + d.dayOfMonth - 1, w = (s.width - 20) / 7;
      final rows = ((first.weekday - 1 + Day.daysIn(d.year, d.month) + 6) ~/ 7), row = math.min((low - top - 22) / rows, 98.0);
      return (Offset(10 + w * (slot % 7 + .5) + s.width * (m + page), top + 22 + row * (slot ~/ 7 + .42)), math.min(w * 1.02, row * .84));
    }

    final (a, b, t) = z <= 1 ? (day(), week(), z) : (week(), month(), z - 1);
    // Sizes change by ratio, so the zoom feels even.
    return (Offset.lerp(a.$1, b.$1, t)!, a.$2 * math.pow(b.$2 / a.$2, t));
  }

  Day? _near(Offset at) {
    final s = context.size!, pad = MediaQuery.paddingOf(context);
    Day? best;
    var close = double.infinity;
    for (final d in _facts.keys) {
      if (d > _today || d < _first) continue;
      final (c, _) = _spot(Day(d), s, pad);
      final far = (c - at).distance;
      if (far < close) (close, best) = (far, Day(d));
    }
    return best;
  }

  void _read(Ledger l) {
    final month = _focus.year * 12 + _focus.month;
    if (identical(l, _for) && month == _forMonth) return;
    _for = l;
    _forMonth = month;
    _first = firstDay(l) ?? _today;
    // Neighbouring months too, for the way there.
    _facts = daysOf(l, Day.of(_focus.year, _focus.month - 1, 1).monday, Day.of(_focus.year, _focus.month + 2, 7));
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    _today = ref.watch(todayProvider);
    _read(l);
    final size = MediaQuery.sizeOf(context), pad = MediaQuery.paddingOf(context), level = _level;
    final page = _page(0), days = [for (var d = page.from; d <= page.to; d = d.plus(1)) d];
    final total = days.fold(0, (s, d) => s + (_facts[d]?.spent ?? 0));
    final title = switch (level) {
      0 => dayWord(_focus, _today, _focus.date),
      1 => '${shortDate(page.from.date)} – ${shortDate(page.to.date)}',
      _ => '${const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][_focus.month - 1]}${_focus.year == _today.year ? '' : ' ${_focus.year}'}',
    };
    final low = pad.bottom + 116;
    // Words wait until the islands have arrived.
    Widget settled(Widget child, {int? at}) => AnimatedBuilder(
      animation: _beat,
      child: child,
      builder: (_, child) => Opacity(opacity: clamp01(1 - (_zoom.x - (at ?? level)).abs() * 3.2) * clamp01(_show.x), child: child),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onVerticalDragUpdate: (_) {},
            onTapUp: (e) {
              if (level == 0 || _pinchFrom != null) return;
              final d = _near(e.localPosition);
              if (d == null) return;
              final (c, w) = _spot(d, size, pad);
              // Room for the finger around the small ones, the label included.
              if ((c - e.localPosition).distance < math.max(30, w * .8)) go(0, d);
            },
            onHorizontalDragStart: (_) => _dragging = true,
            onHorizontalDragUpdate: (e) {
              if (_pinchFrom != null || (level == 0 && _home)) return;
              final by = e.delta.dx / size.width, side = _pan.x + by;
              // Resists where there is nothing more.
              _pan.x += _can(side > 0 ? -1 : 1) ? by : by * .25;
            },
            onHorizontalDragEnd: (e) {
              _dragging = false;
              final v = e.velocity.pixelsPerSecond.dx / size.width;
              _pan.v = v;
              if (_pinchFrom != null) return;
              if (_pan.x + v * .18 > .28) _turn(-1);
              if (_pan.x + v * .18 < -.28) _turn(1);
            },
            onHorizontalDragCancel: () => _dragging = false,
            child: RepaintBoundary(child: CustomPaint(painter: _Isles(this, l, pad, calm(context)))),
          ),
        ),
        if (level > 0)
          Positioned.fill(
            child: settled(
              AnimatedBuilder(
                animation: _beat,
                builder: (_, child) => Transform.translate(offset: Offset(_pan.x * size.width, 0), child: child),
                child: _Words(this, l, days, size, pad, level),
              ),
            ),
          ),
        Positioned(
          left: 12,
          right: 12,
          top: pad.top + 14,
          child: settled(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Dot(Icons.chevron_left_rounded, label: 'Earlier ${_names[level].toLowerCase()}', onTap: _can(-1) ? () => _turn(-1) : null),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(17, weight: 800)),
                        FittedBox(child: Text(_money(total), style: Type.display(44))),
                      ],
                    ),
                  ),
                ),
                Dot(Icons.chevron_right_rounded, label: 'Later ${_names[level].toLowerCase()}', onTap: _can(1) ? () => _turn(1) : null),
              ],
            ),
          ),
        ),
        if (level == 0 && !_home)
          Positioned(
            left: 14,
            right: 14,
            top: pad.top + 128 + (size.height - pad.bottom - 190 - pad.top - 128) * .50,
            bottom: low + 62,
            child: settled(_DayList(l, _focus)),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: low,
          child: AnimatedBuilder(
            animation: _beat,
            builder: (_, child) => Opacity(opacity: _home ? clamp01(_zoom.x * 2.5) : 1, child: child),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(color: Tint.paper.withValues(alpha: .92), borderRadius: BorderRadius.circular(30), boxShadow: softShadow),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Pebble(
                        _names[i],
                        on: level == i,
                        color: i == level ? Tint.gold : Tint.paper,
                        onTap: () => go(i, i == 0 && level > 0 && !_home ? _focus : null),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Returns can be larger than the spending of a day.
String _money(int v) => v < 0 ? '+${Money.format(-v)}' : Money.format(v);

/// The labels, which are also what a screen reader finds.
class _Words extends StatelessWidget {
  const _Words(this.t, this.l, this.days, this.size, this.pad, this.level);

  final TimeLayerState t;
  final Ledger l;
  final List<Day> days;
  final Size size;
  final EdgeInsets pad;
  final int level;

  @override
  Widget build(BuildContext context) {
    // The resting place, without the zoom or the drag of this moment.
    (Offset, double) rest(Day d) {
      final z = t._zoom.x, p = t._pan.x;
      t._zoom.x = level.toDouble();
      t._pan.x = 0;
      final r = t._spot(d, size, pad);
      t._zoom.x = z;
      t._pan.x = p;
      return r;
    }

    const short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Stack(
      children: [
        if (level == 2)
          for (var i = 0; i < 7; i++)
            Positioned(
              left: 10 + (size.width - 20) / 7 * i,
              width: (size.width - 20) / 7,
              top: pad.top + 122,
              child: ExcludeSemantics(child: Text(short[i], textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: Type.body(12, weight: 800))),
            ),
        for (final d in days)
          () {
            final (c, w) = rest(d);
            final f = t._facts[d];
            final open = d <= t._today && d >= t._first, today = d == t._today;
            final quiet = open && (f?.quiet ?? true);
            final name = '${short[d.weekday - 1]}, ${shortDate(d.date)}';
            if (level == 2) {
              final cell = (size.width - 20) / 7;
              return Positioned(
                left: c.dx - cell / 2,
                width: cell,
                top: c.dy - 26,
                height: 58,
                child: Semantics(
                  button: open,
                  enabled: open,
                  excludeSemantics: true,
                  label: open ? '$name, ${quiet ? 'nothing spent' : _money(f!.spent)}' : name,
                  onTap: open ? () => t.go(0, d) : null,
                  child: IgnorePointer(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 24),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(color: today ? Tint.ink : (quiet ? const Color(0xFFFFE3A0) : null), borderRadius: BorderRadius.circular(10)),
                        child: Text('${d.dayOfMonth}', textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: Type.body(13, weight: 800, color: today ? Tint.paper : (open ? Tint.ink : const Color(0xFF3F5560)))),
                      ),
                    ),
                  ),
                ),
              );
            }
            final onLeft = c.dx < size.width / 2, gap = c.dx + (onLeft ? w * .55 : -w * .55);
            return Positioned(
              left: onLeft ? gap : 14,
              right: onLeft ? 14 : size.width - gap,
              top: c.dy - 30,
              height: 60,
              child: Semantics(
                button: open,
                enabled: open,
                excludeSemantics: true,
                label: open ? '$name, ${quiet ? 'nothing spent' : _money(f!.spent)}' : name,
                onTap: open ? () => t.go(0, d) : null,
                child: GestureDetector(
                  excludeFromSemantics: true,
                  behavior: HitTestBehavior.opaque,
                  onTap: open ? () => t.go(0, d) : null,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: onLeft ? Alignment.centerLeft : Alignment.centerRight,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: onLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: today ? const EdgeInsets.symmetric(horizontal: 9, vertical: 1) : EdgeInsets.zero,
                          decoration: BoxDecoration(color: today ? Tint.ink : null, borderRadius: BorderRadius.circular(10)),
                          child: Text(today ? 'Today' : '${short[d.weekday - 1]} ${d.dayOfMonth}', style: Type.body(14, weight: 800, color: today ? Tint.paper : (open ? Tint.ink : const Color(0xFF3F5560)))),
                        ),
                        if (open) Text(quiet ? 'Rest day' : _money(f!.spent), style: Type.display(quiet ? 20 : 26)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }(),
      ],
    );
  }
}

/// What happened on the open day.
class _DayList extends StatelessWidget {
  const _DayList(this.l, this.day);

  final Ledger l;
  final Day day;

  @override
  Widget build(BuildContext context) {
    final list = l.between(day, day).toList();
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        decoration: BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.circular(30), boxShadow: softShadow),
        clipBehavior: Clip.antiAlias,
        child: list.isEmpty
            ? Padding(padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 22), child: Text('Nothing spent. A golden day.', textAlign: TextAlign.center, style: Type.display(22)))
            : ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(18, 8, 18, 10), children: [for (final t in list) TxRow(l: l, t: t, swipe: false)]),
      ),
    );
  }
}

/// All islands in one picture, so forty of them cost little.
class _Isles extends CustomPainter {
  _Isles(this.t, this.l, this.pad, this.still) : super(repaint: Listenable.merge([t._beat, AtlasStore.instance]));

  final TimeLayerState t;
  final Ledger l;
  final EdgeInsets pad;
  final bool still;

  static const _kinds = ['isle_palm', 'isle_hut', 'isle_flower'];

  @override
  void paint(Canvas canvas, Size size) {
    final z = t._zoom.x, home = t._home, time = still ? 0.0 : t._beat.value;
    final sea = home ? Curves.easeOut.transform(clamp01(z / .5)) : 1.0;
    if (sea <= 0) return;
    _sea(canvas, size, sea, time);

    final show = clamp01(t._show.x);
    final all = <(Day, Offset, double)>[];
    for (final n in t._facts.keys) {
      final (c, w) = t._spot(Day(n), size, pad);
      if (c.dx < -w || c.dx > size.width + w || c.dy < -w || c.dy > size.height + w) continue;
      all.add((Day(n), c, w));
    }
    // Months next door would lie over this one while the zoom is between two levels.
    final between = z > 1 && z < 1.98;
    if (between) all.removeWhere((e) => (e.$1.year != t._focus.year || e.$1.month != t._focus.month) && e.$1.monday != t._focus.monday);
    if (z > .02 && z < .98) all.removeWhere((e) => e.$1.monday != t._focus.monday);
    if (z >= .6 && z < 1.6) _path(canvas, size, clamp01(1 - (z - 1).abs() * 2.4) * show);
    all.sort((a, b) => a.$2.dy.compareTo(b.$2.dy));
    for (final (d, c, w) in all) {
      _island(canvas, d, c, w, show * (home && d == t._today ? clamp01(z * 5) : 1), time, z);
    }
  }

  void _sea(Canvas canvas, Size size, double a, double time) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, a)
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), const [Color(0xFFFFF4E0), Color(0xFFD9F3F1), Color(0xFFA8E4DC), Color(0xFF6BD0C5)], const [0, .2, .6, 1]),
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;
    for (var i = 0; i < 24; i++) {
      final v = (i * .618) % 1, y = size.height * (.16 + .84 * v), w = lerp(12, 26, v);
      final x = ((i * .377 + time * .008) % 1.1 - .05) * size.width + t._pan.x * 40;
      p.color = Color.fromRGBO(255, 255, 255, a * (.28 + .22 * math.sin(time * 1.2 + i * 2.1)));
      canvas.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + w / 2, y - 5, x + w, y)..quadraticBezierTo(x + w * 1.5, y + 5, x + w * 2, y), p);
    }
  }

  /// Stepping stones from Monday to Sunday.
  void _path(Canvas canvas, Size size, double a) {
    if (a <= 0) return;
    final p = Paint()..color = Color.fromRGBO(255, 255, 255, .85 * a), shade = Paint()..color = Color.fromRGBO(20, 110, 110, .16 * a);
    for (var i = 0; i < 6; i++) {
      final (from, w) = t._spot(t._focus.monday.plus(i), size, pad);
      final (to, _) = t._spot(t._focus.monday.plus(i + 1), size, pad);
      final n = ((to - from).distance / 17).floor(), clear = w * .46 / math.max(1, (to - from).distance);
      for (var k = 1; k < n; k++) {
        final u = k / n;
        if (u < clear || u > 1 - clear) continue;
        final at = Offset.lerp(from, to, u)! + Offset(0, 16 * math.sin(math.pi * u) + w * .06);
        canvas
          ..drawOval(Rect.fromCenter(center: at + const Offset(1, 3), width: 9, height: 5), shade)
          ..drawOval(Rect.fromCenter(center: at, width: 9, height: 5.4), p);
      }
    }
  }

  void _island(Canvas canvas, Day d, Offset c, double w, double show, double time, double z) {
    final f = t._facts[d]!, known = d <= t._today && d >= t._first, today = d == t._today;
    // Days that have not come, or were never written down, are mist.
    final a = show * (known ? 1 : .38);
    if (a <= 0) return;
    final size = clamp01(w / 150), bob = 3.4 * size * math.sin(time * .9 + d * 1.3);
    final name = today && t._home ? 'island' : _kinds[d % 3];
    final info = AtlasStore.instance.sprites[name], clip = info?.clips['loop'];
    if (info == null || clip == null) return;
    // The frame of each sprite has its own margins; the land is what counts.
    final fw = name == 'island' ? w : w / clip.rect.width, fh = fw / info.aspect;
    final box = name == 'island' ? Rect.fromCenter(center: c, width: fw, height: fh) : Rect.fromLTWH(c.dx - fw / 2, c.dy - fh * .58, fw, fh);

    canvas.drawOval(Rect.fromCenter(center: Offset(c.dx + w * .03, box.top + fh * .90), width: w * .74, height: w * .16), Paint()..color = Color.fromRGBO(12, 96, 100, .17 * a));
    if (known && f.quiet) {
      final r = w * .72;
      canvas.drawCircle(c, r, Paint()..shader = ui.Gradient.radial(c, r, [Color.fromRGBO(255, 205, 80, .75 * a), const Color(0x00FFCD50)]));
    }
    canvas
      ..save()
      ..translate(box.left, box.top + bob);
    paintFrame(canvas, box.size, clip, 0, a);
    canvas.restore();
    if (!known || f.eaters.isEmpty) return;

    final near = clamp01(1 - z), few = z > 1.5 ? 1 : (z > .55 ? 3 : 5);
    // In the World the real ones are still there while today shrinks.
    final own = a * (today && t._home ? clamp01((z - .15) / .35) : 1);
    if (own <= 0) return;
    final eaters = [for (final id in f.eaters.take(few)) ?l.category(id)];
    final body = w * (few == 1 ? .66 : lerp(.33, eaters.length > 3 ? .36 : .44, near)) * (name == 'island' ? .82 : 1);
    const stand = [Offset(0, .10), Offset(-.25, .055), Offset(.23, .06), Offset(-.13, -.055), Offset(.12, -.05)];
    for (final i in [for (var k = eaters.length - 1; k >= 0; k--) k]) {
      final who = Critter.of(eaters[i]), art = AtlasStore.instance.sprites[who.sprite];
      final pose = w > 210 ? (art?.clips['idle'] ?? art?.clips['face']) : art?.clips['face'];
      if (art == null || pose == null) continue;
      final face = identical(pose, art.clips['face']);
      final foot = Offset(c.dx + stand[i].dx * w, c.dy + stand[i].dy * w + bob);
      paintContact(canvas, foot, body * .28, who.color, .8 * own);
      canvas
        ..save()
        ..translate(foot.dx - body / 2, foot.dy - body * (face ? .94 : art.ground));
      paintFrame(canvas, Size.square(body), pose, still || face ? 0 : ((time * 20 + i * 7) % pose.count).floor(), own, tint: who.tint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Isles old) => true;
}
