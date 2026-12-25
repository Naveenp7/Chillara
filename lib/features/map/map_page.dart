import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/bake.dart';
import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/db/seed.dart';
import '../../core/money/money.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/day.dart';
import '../../engine/geo.dart';
import '../../engine/ledger.dart';
import '../shell/nav_bar.dart' show NavBar;
import '../world/stage.dart';
import 'place_sheets.dart';
import 'relief.dart';

final geoProvider = FutureProvider<GeoMap>((_) async => GeoMap.parse(await rootBundle.loadString('assets/geo/map.json')));

/// Where the money goes: India, Kerala, then the streets around me.
class MapScene extends ConsumerStatefulWidget {
  const MapScene({super.key, required this.size, required this.clock});

  final Size size;
  final StageClock clock;

  @override
  ConsumerState<MapScene> createState() => _MapSceneState();
}

class _Drop {
  _Drop(this.x, this.y, this.born);
  final double x, y, born;
}

class _MapSceneState extends ConsumerState<MapScene> {
  final _eye = Eye(0, 0, 0);

  /// The running camera move and how far it is, 0..1.
  ({double x0, double y0, double z0, double x1, double y1, double z1})? _flight;
  double _flown = 0;
  final _rise = <String, Spring>{};
  final _delay = <String, double>{};
  final _repaint = _Beat();
  final _drops = <_Drop>[];
  ui.FragmentShader? _mist;
  GeoMap? _geo;

  bool _all = false;
  int? _only;
  String? _picked;

  /// Day shown by the slider, counted from the start; null is the whole period.
  double? _day;
  bool _playing = false;
  double _age = 0;

  /// The mist drifts only while the map moves. At rest one picture is shown.
  double _haze = 0, _rest = 0;
  bool _settled = false;
  int _stamp = 0;
  final _bake = Bake();

  void _stir() {
    _rest = 0;
    _settled = false;
    _stamp++;
  }

  late double _zIndia, _zKerala, _zNear;
  int _level = 1;

  // What the painter needs, rebuilt when data changes.
  MapTotals _now = MapTotals();
  Map<String, int> _states = {}, _districts = {}, _hexes = {};
  Map<String, int> _maxOf = {};
  Set<String> _visited = {};

  @override
  void initState() {
    super.initState();
    Shaders.load('mist').then((s) => mounted ? setState(() => _mist = s) : s.dispose());
    widget.clock.addListener(_tick);
    AtlasStore.instance.addListener(_stir);
  }

  @override
  void dispose() {
    widget.clock.removeListener(_tick);
    _mist?.dispose();
    _repaint.dispose();
    AtlasStore.instance.removeListener(_stir);
    _bake.dispose();
    super.dispose();
  }

  double get dpr => MediaQuery.devicePixelRatioOf(context);

  /// Free space between the header and the slider.
  Rect get _view {
    final p = MediaQuery.paddingOf(context);
    return Rect.fromLTRB(0, p.top + 170, widget.size.width, widget.size.height - p.bottom - NavBar.height - 110);
  }

  void _setup(GeoMap g) {
    _geo = g;
    final v = _view;
    double fit(Region r, [double pad = 1.12]) => math.log(math.min(v.width / (r.right - r.left), v.height / ((r.bottom - r.top) * Eye.tilt)) / pad);
    var l = double.infinity, r = -double.infinity, t = double.infinity, b = -double.infinity;
    for (final s in g.states) {
      l = math.min(l, s.left);
      r = math.max(r, s.right);
      t = math.min(t, s.top);
      b = math.max(b, s.bottom);
    }
    _zIndia = math.log(math.min(v.width / (r - l), v.height / ((b - t) * Eye.tilt)) / 1.06);
    _zKerala = fit(g.kerala, 1.10);
    // One hexagon is about 23 px from centre to corner.
    _zNear = math.log(23 / (.4 / 6371 / math.cos(10.5 * math.pi / 180)));
    _look(1, jump: true);
  }

  /// Keeps the wanted point in the middle of the free space, not the screen.
  double _shift(double zoom) => (widget.size.height / 2 - _view.center.dy) / math.exp(zoom) / Eye.tilt;

  void _look(int level, {bool jump = false, double? x, double? y}) {
    final g = _geo!;
    final z = [_zIndia, _zKerala, _zNear][level];
    var cx = x, cy = y;
    if (cx == null) {
      if (level == 0) {
        final l = g.states.map((s) => s.left).reduce(math.min), r = g.states.map((s) => s.right).reduce(math.max);
        final t = g.states.map((s) => s.top).reduce(math.min), b = g.states.map((s) => s.bottom).reduce(math.max);
        (cx, cy) = ((l + r) / 2, (t + b) / 2);
      } else if (level == 1) {
        final k = g.kerala;
        (cx, cy) = ((k.left + k.right) / 2, (k.top + k.bottom) / 2);
      } else {
        final top = _hottest;
        if (top == null) return;
        // The hottest corner and its neighbours within about 6 km.
        final c = hexCentre(top);
        var sum = 0.0, sx = 0.0, sy = 0.0;
        for (final e in _hexes.entries) {
          final o = hexCentre(e.key);
          if (e.value <= 0 || (o.x - c.x).abs() > .001 || (o.y - c.y).abs() > .001) continue;
          sum += e.value;
          sx += o.x * e.value;
          sy += o.y * e.value;
        }
        (cx, cy) = (sx / sum, sy / sum);
      }
    }
    cy = cy! + _shift(z);
    setState(() => _level = level);
    if (jump || calm(context)) {
      _flight = null;
      _eye
        ..x = cx
        ..y = cy
        ..zoom = z;
      _stir();
      _repaint.beat();
    } else {
      _flight = (x0: _eye.x, y0: _eye.y, z0: _eye.zoom, x1: cx, y1: cy, z1: z);
      _flown = 0;
    }
    if (!jump) Feel.light();
  }

  String? get _hottest => _hexes.isEmpty ? null : (_hexes.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;

  // ------------------------------------------------------------------ data

  late Day _from, _to;

  void _count(Ledger l, Day today) {
    final g = _geo!;
    final c = l.cycle(today);
    _from = _all ? (l.txs.isEmpty ? today : l.txs.last.day) : c.start;
    _to = today;
    final span = _to - _from;
    final upto = _day == null ? _to : _from.plus(math.min(span, _day!.floor()));
    final all = mapTotals(l, l.between(_from, _to), category: _only);
    _now = upto == _to ? all : mapTotals(l, l.between(_from, upto), category: _only);

    Map<String, int> by(MapTotals t, String? Function(Region? s, Region? d) f) => gather(l, t.places, (p) {
      final (s, d) = g.at(p.lat, p.lng);
      return f(s, d);
    });
    _states = by(_now, (s, _) => s?.name);
    _districts = by(_now, (_, d) => d?.name);
    _hexes = gather(l, _now.places, hexOf);
    int top(Map<String, int> m) => m.values.fold(1, math.max);
    // Heights keep one scale while the slider moves.
    _maxOf = {'s': top(by(all, (s, _) => s?.name)), 'd': top(by(all, (_, d) => d?.name)), 'h': top(gather(l, all.places, hexOf))};
    _visited = {for (final s in stamps(l, g)) s.name};

    void aim(String key, double to) {
      final s = _rise[key];
      if (s == null) {
        _rise[key] = Spring(0, stiffness: 150, damping: .5)..target = to;
        if (calm(context)) _rise[key]!.jump(to);
      } else {
        s.target = to;
        if (calm(context)) s.jump(to);
      }
    }

    double share(int? v, String k) => v == null || v <= 0 ? 0 : .22 + .78 * math.sqrt(v / _maxOf[k]!);
    for (final r in g.states) {
      aim('s${r.name}', share(_states[r.name], 's') + (_picked == r.name ? .35 : 0));
    }
    final k = g.kerala;
    for (final r in g.districts) {
      aim('d${r.name}', share(_districts[r.name], 'd') + (_picked == r.name ? .25 : 0));
      // North to south, like a wave along the coast.
      _delay['d${r.name}'] ??= .25 + .9 * (r.cy - k.top) / (k.bottom - k.top);
    }
    for (final id in {..._hexes.keys, for (final k in _rise.keys) if (k.startsWith('h')) k.substring(1)}) {
      aim('h$id', share(_hexes[id], 'h') + (_picked == id ? .25 : 0));
    }
  }

  void _tick() {
    final dt = widget.clock.dt;
    if (_geo == null) return;
    _age += dt;
    var moving = false;
    if (_flight case final f?) {
      moving = true;
      _flown = math.min(1, _flown + dt / 1.0);
      final t = Curves.easeInOutCubic.transform(_flown);
      _eye.zoom = lerp(f.z0, f.z1, t);
      // Sideways travel follows the zoom, so the target stays in sight.
      final a = math.exp(-f.z0), b = math.exp(-f.z1);
      final w = (a - b).abs() / math.max(a, b) < .05 ? t : (math.exp(-_eye.zoom) - a) / (b - a);
      _eye
        ..x = lerp(f.x0, f.x1, w)
        ..y = lerp(f.y0, f.y1, w);
      if (_flown >= 1) _flight = null;
    }
    for (final e in _rise.entries) {
      if (e.value.resting || _age < (_delay[e.key] ?? 0)) continue;
      moving = true;
      e.value.tick(dt);
    }
    if (_playing) _advance(dt);
    _drops.removeWhere((d) => _age - d.born > .9);
    if (moving || _drops.isNotEmpty) {
      _stir();
      _haze += dt;
      _repaint.beat();
    } else if (!_settled && (_rest += dt) > .15) {
      _settled = true;
      _repaint.beat();
    }
  }

  // ------------------------------------------------------------------ time

  void _play() {
    if (_playing) return setState(() => _playing = false);
    if (calm(context)) return setState(() => _day = null);
    Feel.light();
    setState(() {
      _playing = true;
      if (_day == null || _day! >= _to - _from) _day = 0;
    });
  }

  void _advance(double dt) {
    final span = _to - _from + 1;
    final before = _day!.floor();
    // The whole period takes ten seconds.
    final next = _day! + span * dt / 10;
    if (next.floor() == before) {
      _day = next;
      return;
    }
    final l = ref.read(ledgerProvider).requireValue;
    var i = 0;
    for (final t in l.between(_from.plus(before + 1), _from.plus(next.floor()))) {
      final p = l.places[t.placeId];
      if (p == null || t.effect <= 0 || whither(l, t) != Whither.place || (_only != null && !l.shares(t).containsKey(_only))) continue;
      final at = project(p.lat, p.lng);
      _drops.add(_Drop(at.x, at.y, _age + (i++) * .04));
    }
    if (i > 0) Feel.play('coin');
    setState(() {
      if (next >= span) {
        _playing = false;
        _day = null;
      } else {
        _day = next;
      }
    });
  }

  // --------------------------------------------------------------- touches

  Offset? _focal;
  double _startZoom = 0;

  void _start(ScaleStartDetails d) {
    _focal = d.localFocalPoint;
    _startZoom = _eye.zoom;
    _flight = null;
  }

  void _move(ScaleUpdateDetails d) {
    final s = widget.size;
    final under = _eye.from(_focal!, s);
    if (d.scale != 1) _eye.zoom = (_startZoom + math.log(d.scale)).clamp(_zIndia - .1, _zNear + .8);
    // The point under the fingers stays under them.
    final now = _eye.from(d.localFocalPoint, s);
    _eye
      ..x += under.$1 - now.$1
      ..y += under.$2 - now.$2;
    _stir();
    _repaint.beat();
    _focal = d.localFocalPoint;
    final level = _eye.zoom < (_zIndia + _zKerala) / 2 ? 0 : (_eye.zoom < _zKerala + 1.9 ? 1 : 2);
    if (level != _level) {
      Feel.tick();
      setState(() => _level = level);
    }
  }

  void _end(ScaleEndDetails d) {
    // Never lose the country.
    final g = _geo!, k = g.kerala;
    if (_level == 0 || (_level == 1 && (_eye.x < k.left - .02 || _eye.x > k.right + .02 || _eye.y < k.top - .02 || _eye.y > k.bottom + .02))) _look(_level);
  }

  void _tap(TapUpDetails d) {
    final g = _geo!, s = widget.size;
    if (_level == 2) {
      for (final e in _hexes.entries.toList()..sort((a, b) => b.value.compareTo(a.value))) {
        final c = hexCentre(e.key), at = _eye.to(c.x, c.y, s), h = _heightOf('h${e.key}', 74);
        if ((d.localPosition - at + Offset(0, h)).distance < 30 || Rect.fromLTRB(at.dx - 22, at.dy - h, at.dx + 22, at.dy + 10).contains(d.localPosition)) {
          _open(e.key, hex: true);
          return;
        }
      }
      return;
    }
    final regions = _level == 0 ? g.states : g.districts;
    final hits = [
      for (final r in regions)
        if (() {
          final h = _level == 0 ? _heightOf('s${r.name}', 34) : _heightOf('d${r.name}', 78);
          final p = _eye.from(d.localPosition + Offset(0, h), s);
          return r.contains(p.$1, p.$2);
        }())
          r,
    ]..sort((a, b) => (_rise['${_level == 0 ? 's' : 'd'}${b.name}']?.x ?? 0).compareTo(_rise['${_level == 0 ? 's' : 'd'}${a.name}']?.x ?? 0));
    if (hits.isNotEmpty) _open(hits.first.name);
  }

  double _heightOf(String key, double full) => math.max(0, _rise[key]?.x ?? 0) * full;

  Future<void> _open(String name, {bool hex = false}) async {
    Feel.thud();
    setState(() => _picked = name);
    final l = ref.read(ledgerProvider).requireValue, g = _geo!;
    final state = !hex && _level == 0;
    bool mine(Place p) {
      if (hex) return hexOf(p) == name;
      final (s, d) = g.at(p.lat, p.lng);
      return (state ? s?.name : d?.name) == name;
    }

    final txs = [for (final e in _now.visits.entries) if (mine(l.places[e.key]!)) ...e.value];
    final spots = {for (final t in txs) ?hexOf(l.places[t.placeId]!): 0};
    for (final h in spots.keys.toList()) {
      spots[h] = _hexes[h] ?? 0;
    }
    final closer = !hex && spots.isNotEmpty;
    final go = await showPaper<bool>(
      context,
      (_) => AreaSheet(
        title: hex ? _hexName(l, txs) : name,
        txs: txs,
        category: _only,
        stamp: hex ? null : stamps(l, g).where((s) => s.name == name).firstOrNull?.first,
        closer: closer,
      ),
    );
    if (!mounted) return;
    setState(() => _picked = null);
    if (go == true) {
      if (state && name == 'Kerala') return _look(1);
      final best = (spots.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
      final c = hexCentre(best);
      _look(2, x: c.x, y: c.y);
    }
  }

  String _hexName(Ledger l, List<Tx> txs) {
    final names = {for (final t in txs) if (l.places[t.placeId]!.label.isNotEmpty) l.places[t.placeId]!.label};
    return names.isEmpty ? 'Around here' : names.first;
  }

  void _filter(int? category) {
    Feel.light();
    setState(() => _only = _only == category ? null : category);
  }

  // -------------------------------------------------------------- building

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final today = ref.watch(todayProvider);
    final g = ref.watch(geoProvider).value;
    if (g == null) return const SizedBox.shrink();
    if (_geo == null) _setup(g);
    _stir();
    _count(l, today);
    final p = MediaQuery.paddingOf(context);
    final size = widget.size;
    final per = l.byCategory(l.between(_from, _to));
    final eaters = [for (final c in l.categories) if ((per[c.id] ?? 0) > 0 && c.id != Cat.vehicle) c]..sort((a, b) => per[b.id]!.compareTo(per[a.id]!));
    final chosen = l.category(_only);

    return DragTarget<int>(
      onAcceptWithDetails: (d) => setState(() {
        _only = d.data;
        Feel.thud();
      }),
      builder: (context, held, _) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onScaleStart: _start,
              onScaleUpdate: _move,
              onScaleEnd: _end,
              onTapUp: _tap,
              child: RepaintBoundary(child: CustomPaint(painter: _MapPainter(this, l), size: size)),
            ),
          ),
          if (held.isNotEmpty)
            Positioned.fromRect(
              rect: _view.deflate(8),
              child: IgnorePointer(
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), border: Border.all(color: Tint.gold, width: 4))),
              ),
            ),
          Positioned(left: 14, right: 14, top: p.top + 8, child: _head(l, chosen)),
          Positioned(left: 8, right: 8, top: p.top + 88, child: _off(l)),
          Positioned(right: 12, top: _view.top + 18, child: _levels()),
          Positioned(left: 8, top: _view.top + 60, child: _tray(eaters)),
          Positioned(left: 16, right: 16, bottom: p.bottom + 14 + NavBar.height + 40, child: _slider()),
        ],
      ),
    );
  }

  Widget _head(Ledger l, Category? chosen) => Row(
    children: [
      Expanded(
        flex: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (chosen != null) ...[
                  Press(
                    label: 'Show everyone again',
                    onTap: () => _filter(null),
                    child: Row(children: [Face(Critter.of(chosen), size: 34), const Icon(Icons.close_rounded, size: 18, color: Tint.inkSoft)]),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(Money.format(_now.total), maxLines: 1, style: Type.display(40)))),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 2,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Pebble(_all ? 'All time' : 'This month', on: false, onTap: () => setState(() {
            _all = !_all;
            _day = null;
            _playing = false;
          })),
        ),
      ),
    ],
  );

  /// Money with no spot on the ground, always beside the map.
  Widget _off(Ledger l) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final (name, v, txs, art) in [
        ('Cloud City', _now.cloud, _now.cloudTxs, const _CloudCity()),
        ('EMI Road', _now.road, _now.roadTxs, const _EmiRoad()),
        ('No place yet', _now.lost, _now.lostTxs, const Center(child: SpriteFrame('egg', width: 46))),
      ])
        Expanded(
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: txs.isEmpty ? .45 : 1,
            child: Press(
              label: '$name, ${Money.format(v)}',
              onTap: txs.isEmpty
                  ? null
                  : () => showPaper<void>(context, (_) => name == 'No place yet' ? LostSheet(since: _from) : AreaSheet(title: name, txs: txs, category: _only)),
              child: Column(
                children: [
                  SizedBox(
                    height: 52,
                    child: ListenableBuilder(
                      listenable: widget.clock,
                      child: art,
                      builder: (_, child) => Transform.translate(offset: Offset(0, name == 'Cloud City' ? 3 * math.sin(widget.clock.time * 1.2) : 0), child: child),
                    ),
                  ),
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(12, weight: 700)),
                  FittedBox(child: Text(Money.format(v), maxLines: 1, style: Type.display(16))),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  Widget _levels() => Container(
    decoration: BoxDecoration(color: Tint.paper.withValues(alpha: .92), borderRadius: BorderRadius.circular(26), boxShadow: softShadow),
    child: Column(
      children: [
        for (final (i, icon, name) in const [(0, Icons.public_rounded, 'India'), (1, Icons.terrain_rounded, 'Kerala'), (2, Icons.hexagon_rounded, 'Near me')])
          if (i != 2 || _hexes.isNotEmpty)
            Press(
              label: name,
              selected: _level == i,
              onTap: () => _look(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 48,
                height: 48,
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: _level == i ? Tint.gold : Tint.gold.withValues(alpha: 0), shape: BoxShape.circle),
                child: Icon(icon, size: 24, color: Tint.ink),
              ),
            ),
      ],
    ),
  );

  /// Creatures waiting to be dragged onto the map; a tap does the same.
  Widget _tray(List<Category> eaters) => Column(
    children: [
      for (final c in eaters.take(5))
        LongPressDraggable<int>(
          data: c.id,
          delay: const Duration(milliseconds: 90),
          feedback: Face(Critter.of(c), size: 84),
          childWhenDragging: const SizedBox(width: 52, height: 50),
          onDragStarted: () => Feel.creature(c.creatureId),
          child: Press(
            label: 'Only ${c.name}',
            selected: _only == c.id,
            onTap: () => _filter(c.id),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: _only == null || _only == c.id ? 1 : .4,
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 1), child: Face(Critter.of(c), size: 50)),
            ),
          ),
        ),
    ],
  );

  Widget _slider() {
    final span = math.max(1, _to - _from);
    final at = _day == null ? span.toDouble() : math.min(span.toDouble(), _day!);
    return Row(
      children: [
        Dot(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, label: _playing ? 'Pause' : 'Play', color: Tint.gold, onTap: _play),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 8,
              activeTrackColor: Tint.gold,
              inactiveTrackColor: Tint.paper,
              thumbColor: Tint.paper,
              overlayColor: Tint.gold.withValues(alpha: .2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 13, elevation: 4),
            ),
            child: Slider(
              value: at,
              max: span.toDouble(),
              semanticFormatterCallback: (v) => shortDate(_from.plus(v.floor()).date),
              onChanged: (v) {
                if (v.floor() != at.floor()) Feel.tick();
                setState(() {
                  _playing = false;
                  _day = v >= span ? null : v;
                });
              },
            ),
          ),
        ),
        SizedBox(width: 56, child: Text(shortDate(_from.plus(at.floor()).date), textAlign: TextAlign.end, maxLines: 1, style: Type.body(14, weight: 800))),
      ],
    );
  }
}

class _Beat extends ChangeNotifier {
  void beat() => notifyListeners();
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.s, this.l) : super(repaint: Listenable.merge([s._repaint, AtlasStore.instance]));

  final _MapSceneState s;
  final Ledger l;

  static double _smooth(double a, double b, double v) {
    final t = clamp01((v - a) / (b - a));
    return t * t * (3 - 2 * t);
  }

  bool _off(Region r, Size size, [double pad = 0]) {
    final a = s._eye.to(r.left - pad, r.top - pad, size), b = s._eye.to(r.right + pad, r.bottom + pad, size);
    return b.dx < -20 || a.dx > size.width + 20 || b.dy < -20 || a.dy > size.height + 100;
  }

  @override
  void paint(Canvas canvas, Size size) => s._settled ? s._bake.paint(canvas, size, s.dpr, s._stamp, (c) => _paint(c, size)) : _paint(canvas, size);

  void _paint(Canvas canvas, Size size) {
    final g = s._geo;
    if (g == null) return;
    final eye = s._eye;
    // 0 India, 1 Kerala; then 0 Kerala, 1 streets.
    final k = _smooth(s._zIndia + .3, s._zKerala - .3, eye.zoom), n = _smooth(s._zKerala + 1, s._zNear - .8, eye.zoom);

    Slab slab(Region r, String key, int? v, int most, double full, double flat, double ease, {double fog = 1}) {
      final rings = ringsOf(r, eye, size);
      final up = math.max(0, s._rise[key]?.x ?? 0);
      final seen = s._visited.contains(r.name) || (key[0] == 's' && r == g.kerala && s._visited.isNotEmpty);
      final own = (v ?? 0) > 0 ? heat(v! / most) : (seen ? const Color(0xFFD3EBCB) : fogLand);
      return Slab(
        r.name,
        rings,
        path: pathOf(rings),
        height: lerp(6 + up * full, flat, ease),
        color: Color.lerp(own, const Color(0xFFE4EFE2), ease)!,
        fog: seen ? 0 : fog * (1 - ease * .4),
      );
    }

    final slabs = [
      for (final r in g.states)
        if (!_off(r, size) && !(r == g.kerala && k > .9)) slab(r, 's${r.name}', s._states[r.name], s._maxOf['s']!, 34, 3, k, fog: 1 - n),
    ];
    paintSlabs(canvas, slabs, mist: s._mist, size: size, time: s._haze);
    if (k > .02) {
      final own = [
        for (final r in g.districts)
          if (!_off(r, size)) slab(r, 'd${r.name}', s._districts[r.name], s._maxOf['d']!, 78, 5, n),
      ];
      if (k < 1) canvas.saveLayer(Offset.zero & size, Paint()..color = Color.fromRGBO(0, 0, 0, k));
      paintSlabs(canvas, own, mist: s._mist, size: size, time: s._haze);
      if (k < 1) canvas.restore();
      if (n < .5) _faces(canvas, size, g, 1 - n * 2, k);
    }
    if (n > .01) _streets(canvas, size, n);
    _coins(canvas, size, k, n);
  }

  /// The top creature stands on each busy district.
  void _faces(Canvas canvas, Size size, GeoMap g, double seen, double k) {
    if (k < .6) return;
    final best = s._districts.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
    final taken = <Rect>[];
    for (final e in best.take(8)) {
      final r = g.districts.firstWhere((d) => d.name == e.key);
      final at = s._eye.to(r.cx, r.cy, size) - Offset(0, 6 + s._heightOf('d${r.name}', 78));
      // The busier neighbour keeps the spot; the other one is a tap away.
      final spot = Rect.fromLTRB(at.dx - 38, at.dy - 34, at.dx + 38, at.dy + 16);
      if (taken.any(spot.overlaps)) continue;
      taken.add(spot);
      _face(canvas, at, 40, _topEater((p) => g.at(p.lat, p.lng).$2 == r), seen);
      _word(canvas, r.name, at + const Offset(0, 3), seen);
    }
  }

  Critter? _topEater(bool Function(Place) here) {
    final by = <int?, int>{};
    for (final e in s._now.visits.entries) {
      if (here(l.places[e.key]!)) l.byCategory(e.value).forEach((c, v) => by[c] = (by[c] ?? 0) + v);
    }
    if (by.isEmpty) return null;
    final c = l.category((by.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key);
    return s._only != null ? Critter.of(l.category(s._only)!) : (c == null ? Critter.egg : Critter.of(c));
  }

  void _face(Canvas canvas, Offset ground, double w, Critter? who, double opacity) {
    if (who == null) return;
    final info = AtlasStore.instance.sprites[who.sprite], clip = info?.clips['idle'] ?? info?.clips['loop'];
    if (info == null || clip == null) return;
    canvas
      ..save()
      ..translate(ground.dx - w / 2, ground.dy - w * info.ground);
    paintContact(canvas, Offset(w / 2, w * info.ground), info.foot * w, who.color, opacity);
    paintFrame(canvas, Size.square(w), clip, 0, opacity, tint: who.tint);
    canvas.restore();
  }

  void _word(Canvas canvas, String text, Offset at, double opacity) {
    final t = TextPainter(
      text: TextSpan(
        text: text,
        style: Type.body(12, weight: 800, color: Tint.ink.withValues(alpha: clamp01(opacity))).copyWith(shadows: [for (final o in const [Offset(1, 0), Offset(-1, 0), Offset(0, 1), Offset(0, -1)]) Shadow(color: Tint.paper.withValues(alpha: .8 * clamp01(opacity)), offset: o, blurRadius: 2)]),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(canvas, at - Offset(t.width / 2, 0));
    t.dispose();
  }

  void _streets(Canvas canvas, Size size, double n) {
    final eye = s._eye;
    final r = eye.scale * .4 / 6371 / math.cos(10.5 * math.pi / 180);
    final all = {for (final e in s._rise.keys) if (e.startsWith('h')) e.substring(1)};
    if (r < 1.2) return;
    // Mist over everything, thinner near places I know.
    if (s._mist case final m?) {
      m
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, s._haze)
        ..setFloat(3, .90)
        ..setFloat(4, .95)
        ..setFloat(5, .98)
        ..setFloat(6, .72 * n);
      final rect = Offset.zero & size;
      canvas
        ..saveLayer(rect, Paint())
        ..drawRect(rect, Paint()..shader = m);
      for (final id in all) {
        final c = hexCentre(id), at = eye.to(c.x, c.y, size);
        if (!rect.inflate(r * 4).contains(at)) continue;
        canvas.drawCircle(
          at,
          r * 3.4,
          Paint()
            ..blendMode = BlendMode.dstOut
            ..shader = ui.Gradient.radial(at, r * 3.4, const [Color(0xFF000000), Color(0x99000000), Color(0x00000000)], const [0, .5, 1]),
        );
      }
      canvas.restore();
    }
    final slabs = <Slab>[], tops = <(Offset, String)>[];
    for (final id in all) {
      final c = hexCentre(id), at = eye.to(c.x, c.y, size);
      if (at.dx < -r * 2 || at.dx > size.width + r * 2 || at.dy < -r * 2 || at.dy > size.height + 120) continue;
      final v = s._hexes[id] ?? 0;
      final h = (4 + s._heightOf('h$id', 74) * (.35 + .65 * n)) * math.min(1, r / 12);
      slabs.add(Slab(id, [hexRing(at, r * .94)], height: h, color: v > 0 ? heat(v / s._maxOf['h']!) : const Color(0xFFD3EBCB)));
      if (v > 0) tops.add((at - Offset(0, h), id));
    }
    // Cleared ground around each spot.
    for (final id in {
      for (final h in all)
        for (final (dq, dr) in const [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)]) '${int.parse(h.split(':')[0]) + dq}:${int.parse(h.split(':')[1]) + dr}',
    }.difference(all)) {
      final c = hexCentre(id), at = eye.to(c.x, c.y, size);
      if (!(Offset.zero & size).inflate(r * 2).contains(at)) continue;
      slabs.add(Slab(id, [hexRing(at, r * .94)], height: 2.5 * math.min(1, r / 12), color: const Color(0xFFDDEFD6)));
    }
    if (n < 1) canvas.saveLayer(Offset.zero & size, Paint()..color = Color.fromRGBO(0, 0, 0, n));
    paintSlabs(canvas, slabs);
    if (n < 1) canvas.restore();
    if (n < .7) return;
    tops.sort((a, b) => (s._hexes[b.$2] ?? 0).compareTo(s._hexes[a.$2] ?? 0));
    for (final (at, id) in tops.take(5).toList()..sort((a, b) => a.$1.dy.compareTo(b.$1.dy))) {
      _face(canvas, at + Offset(0, r * .25), math.min(62, r * 2), _topEater((p) => hexOf(p) == id), (n - .7) / .3);
      final label = l.places.values.where((p) => hexOf(p) == id && p.label.isNotEmpty).firstOrNull?.label;
      if (label != null) _word(canvas, label, at + Offset(0, r * .3), (n - .7) / .3);
    }
  }

  void _coins(Canvas canvas, Size size, double k, double n) {
    for (final d in s._drops) {
      final t = clamp01((s._age - d.born) / .55);
      if (s._age < d.born) continue;
      final at = s._eye.to(d.x, d.y, size) - Offset(0, 220 * (1 - t * t) + 20);
      final fade = clamp01((.9 - (s._age - d.born)) / .3);
      final turn = math.cos((s._age - d.born) * 14).abs() * .7 + .3;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(turn, 1)
        ..drawCircle(const Offset(1, 2), 9, Paint()..color = Color.fromRGBO(190, 120, 0, fade))
        ..drawCircle(Offset.zero, 9, Paint()..color = Tint.gold.withValues(alpha: fade))
        ..drawCircle(const Offset(-2, -2), 4, Paint()..color = Color.fromRGBO(255, 240, 190, .8 * fade))
        ..restore();
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final g = s._geo;
    if (g == null) return const [];
    CustomPainterSemantics node(Offset at, String label, VoidCallback tap) => CustomPainterSemantics(
      rect: Rect.fromCenter(center: at, width: 52, height: 48),
      properties: SemanticsProperties(label: label, button: true, textDirection: TextDirection.ltr, onTap: tap),
    );
    if (s._level == 2) {
      return [
        for (final e in s._hexes.entries)
          if (hexCentre(e.key) case final c) node(s._eye.to(c.x, c.y, size), 'Hotspot, ${Money.format(e.value)}', () => s._open(e.key, hex: true)),
      ];
    }
    final by = s._level == 0 ? s._states : s._districts;
    return [
      for (final r in s._level == 0 ? g.states : g.districts)
        if (by[r.name] case final v?) node(s._eye.to(r.cx, r.cy, size), '${r.name}, ${Money.format(v)}', () => s._open(r.name)),
    ];
  };

  @override
  bool shouldRebuildSemantics(_MapPainter old) => true;

  @override
  bool shouldRepaint(_MapPainter old) => true;
}

/// Three small towers on a cloud.
class _CloudCity extends StatelessWidget {
  const _CloudCity();

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomCenter,
    children: [
      Positioned(bottom: 16, child: CustomPaint(size: const Size(50, 34), painter: _Towers())),
      const Positioned(bottom: -6, child: SpriteFrame('cloud2', width: 84)),
    ],
  );
}

class _Towers extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, w, h, c) in const [(2.0, 14.0, 22.0, Color(0xFF9DBDF5)), (17.0, 16.0, 34.0, Color(0xFFFF9C8A)), (34.0, 14.0, 26.0, Color(0xFF8FD9D3))]) {
      final r = Rect.fromLTWH(x, size.height - h, w, h);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topRight, [Color.lerp(c, Tint.paper, .35)!, c, Color.lerp(c, Tint.ink, .15)!], const [0, .6, 1]));
      for (var i = 0; i < h ~/ 9; i++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + w * .3, r.top + 5 + i * 8, w * .4, 4), const Radius.circular(1)), Paint()..color = const Color(0xCCFFF3C4));
      }
    }
  }

  @override
  bool shouldRepaint(_Towers old) => false;
}

class _EmiRoad extends StatelessWidget {
  const _EmiRoad();

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomCenter,
    children: [
      Positioned(bottom: 1, child: CustomPaint(size: const Size(96, 13), painter: _Road())),
      const Positioned(bottom: -7, child: SpriteFrame('scooter', frame: 10, width: 66)),
    ],
  );
}

class _Road extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(7)), Paint()..color = const Color(0xFF6B7688));
    for (var x = 8.0; x < size.width - 8; x += 18) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 6, 9, 2.4), const Radius.circular(1)), Paint()..color = const Color(0xE6FFFFFF));
    }
  }

  @override
  bool shouldRepaint(_Road old) => false;
}
