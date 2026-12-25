import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/db/seed.dart';
import '../../core/money/money.dart';
import '../../core/treats.dart';
import '../../creatures/actor.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/insights.dart';
import '../../engine/ledger.dart';
import '../../engine/safe.dart';
import '../../engine/seasons.dart';
import '../settings/festivals_page.dart' show seasonsProvider;
import '../../engine/friends.dart';
import '../boats/boat_view.dart';
import 'bubble.dart';
import 'stage.dart';
import 'water.dart';

/// Keeps one actor per creature while the app lives, so nothing jumps when a
/// screen is rebuilt.
class Troupe {
  final Map<int, Actor> _all = {};
  final Map<int, Body> bodies = {};
  final chillu = Actor('chillu', pause: 2.6);

  Actor of(Critter c) {
    final old = _all[c.categoryId];
    if (old != null && old.sprite == c.sprite) return old;
    return _all[c.categoryId!] = Actor(c.sprite);
  }

  Body body(int id) => bodies[id] ??= Body();

  /// Resting neighbours look up when someone is poked.
  void cheer(Critter from) {
    for (final e in _all.entries) {
      if (e.key != from.categoryId && e.value.clip == 'idle') e.value.play('happy');
    }
  }

  void tumble() {
    final r = math.Random();
    for (final b in bodies.values) {
      b
        ..y = -.01
        ..vy = -420.0 - r.nextInt(380)
        ..vx = -160.0 + r.nextInt(320);
    }
    for (final a in _all.values) {
      a.play('poke');
    }
  }

  void dispose() {
    for (final a in _all.values) {
      a.dispose();
    }
    chillu.dispose();
  }
}

/// Where a creature is, relative to its own spot, in pixels.
class Body {
  double x = 0, y = 0, vx = 0, vy = 0;
  bool held = false;
  bool get calm => !held && y == 0 && vy == 0 && vx == 0;

  void tick(double dt, Actor a, double room) {
    if (held || calm) return;
    vy += 2600 * dt;
    x += vx * dt;
    y += vy * dt;
    x = x.clamp(-room, room);
    if (y >= 0) {
      y = 0;
      if (vy > 260) {
        a.bump(vy / 260);
        Feel.tick();
        vy = -vy * .34;
        vx *= .5;
      } else {
        vy = vx = 0;
      }
    }
  }
}

class WorldScene extends ConsumerStatefulWidget {
  const WorldScene({super.key, required this.size, required this.clock, required this.troupe, required this.onPull, required this.onSettings, required this.onEggs, required this.onTuck, required this.onAsk, required this.onOpen, required this.onFocus, required this.onBoats, required this.onBuy, required this.onPast, this.focused, this.onGoal, this.badge});

  /// Where the island stands, so other views can grow out of it.
  static Rect islandIn(Size s) {
    final w = math.min(s.width * 1.3, 760.0), h = w * 1240 / 1440;
    return Rect.fromLTWH((s.width - w) / 2, s.height * .53 - h * .5, w, h);
  }

  final Size size;
  final StageClock clock;
  final Troupe troupe;
  final VoidCallback onPull;
  final VoidCallback onSettings;
  final VoidCallback onEggs;
  final VoidCallback onTuck;
  final VoidCallback onAsk;
  final ValueChanged<Tx> onOpen;
  /// A creature was held: show it up close, from where it stands. Null means
  /// it was carried instead.
  final void Function(int? id, Rect from) onFocus;

  /// The one that stepped forward, so it is missing here.
  final int? focused;
  final VoidCallback onBoats;
  final VoidCallback onBuy;
  final VoidCallback onPast;
  final VoidCallback? onGoal;

  /// "Capture paused" and similar, shown under the number.
  final Widget? badge;

  @override
  ConsumerState<WorldScene> createState() => _WorldSceneState();
}

class _Spot {
  const _Spot(this.x, this.y, this.z);
  final double x, y, z;
}

class _WorldSceneState extends ConsumerState<WorldScene> {
  late final _tilt = Tilt(onShake: _shake);
  final _water = WaterShaders();
  final _level = Spring(-1, stiffness: 30, damping: .8);
  int? _popped;

  // Scene units, matching tools/blender/render_props.py (island).
  static const _across = 7.6, _lookZ = .75, _slope = 11 * math.pi / 180;
  static const _front = [_Spot(-.72, -1.55, -.05), _Spot(.72, -1.55, -.05), _Spot(-2.05, -1.25, -.05), _Spot(2.08, -1.25, -.05)];
  static const _back = [_Spot(-.30, 1.0, .54), _Spot(1.0, 1.0, .54), _Spot(2.0, .85, .54)];

  @override
  void initState() {
    super.initState();
    _water.load().then((_) => mounted ? setState(() {}) : null);
    widget.clock.addListener(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Muted tickers mean something covers the World: let the sensor sleep.
    TickerMode.valuesOf(context).enabled && !calm(context) ? _tilt.start() : _tilt.stop();
  }

  void _shake() {
    Feel.thud();
    widget.troupe.tumble();
  }

  void _tick() {
    final dt = widget.clock.dt;
    _tilt.tick(dt);
    dt == 0 ? _level.jump(_level.target) : _level.tick(dt);
  }

  @override
  void dispose() {
    widget.clock.removeListener(_tick);
    _tilt.stop();
    _water.dispose();
    super.dispose();
  }

  late double _w, _h, _unit, _left, _top;

  void _measure() {
    final s = widget.size;
    final r = WorldScene.islandIn(s);
    _w = r.width;
    _h = r.height;
    _unit = _w / _across;
    _left = r.left;
    _top = r.top;
  }

  Offset _ground(_Spot p) => Offset(
    _left + _w / 2 + p.x * _unit * .93,
    _top + _h / 2 - ((p.z - _lookZ) * math.cos(_slope) + p.y * math.sin(_slope)) * _unit,
  );

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final today = ref.watch(todayProvider);
    final hour = DateTime.now().hour;
    final safe = safeToSpend(l, today);
    final cycle = safe.cycle;
    final mine = l.between(today, today).toList();
    final fed = <int>{for (final t in mine) for (final k in l.shares(t).keys) ?k};
    _measure();

    // Fed today first, then the ones eaten most this cycle.
    final per = l.byCategory(l.inCycle(cycle));
    final cats = [for (final c in l.categories) if (c.adopted) c]
      ..sort((a, b) {
        final f = (fed.contains(b.id) ? 1 : 0) - (fed.contains(a.id) ? 1 : 0);
        return f != 0 ? f : (per[b.id] ?? 0).compareTo(per[a.id] ?? 0);
      });
    final shown = cats.take(7).toList();
    final night = hour >= 21 || hour < 5;

    final full = widget.size.height * .53 + (.34 + _lookZ) * _unit * math.cos(_slope);
    final empty = widget.size.height * .53 + (1.55 + _lookZ) * _unit * math.cos(_slope);
    _level.target = lerp(empty, full, safe.known ? safe.level : .75);
    if (_level.x < 0) _level.jump(_level.target);

    Widget water(bool front) => Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: WaterPainter(
              shader: front ? _water.front : _water.back,
              front: front,
              tilt: _tilt,
              time: () => widget.clock.time,
              level: () => _level.x,
              repaint: widget.clock,
              cam: () => widget.clock.cam.abs(),
              night: night,
            ),
          ),
        ),
      ),
    );

    // Far to near.
    final places = <(Category, _Spot, int)>[
      for (var i = 0; i < shown.length; i++) (shown[i], i < 4 ? _front[i] : _back[i - 4], i),
    ]..sort((a, b) => b.$2.y.compareTo(a.$2.y));

    final weather = weatherOf(l, safe, today);
    final goal = l.goals.where((g) => !g.done).firstOrNull;
    final egg = l.asking.length;
    final seasons = ref.watch(seasonsProvider).value;
    final festival = seasons?.festival(today, l.settings);
    final party = isBirthday(l.settings['birthday'], today) ? 'cake' : festival?.art;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (goal != null) _dream(l, goal),
        water(false),
        Positioned(
          left: _left,
          top: _top,
          child: _Bob(widget.clock, child: RepaintBoundary(child: SpriteFrame('island', width: _w))),
        ),
        if (festival?.id == 'christmas') _star(),
        ..._decor(l, near: false),
        if (party == 'xtree') _festive('xtree', const _Spot(.36, 1.55, .54), .20),
        for (final (c, spot, i) in places) _creature(l, c, spot, awake: fed.contains(c.id) || (i == 0 && hour >= 5 && hour < 11), animated: i < 5, night: night, spent: spentOn(l, c.id, cycle)),
        ..._decor(l, near: true, busy: party != null && party != 'xtree'),
        if (party != null && party != 'xtree') _festive(party, const _Spot(0, -2.2, -.05), const {'pookalam': .22, 'crescent': .11}[party] ?? .15),
        if (egg > 0) _egg(egg),
        water(true),
        if (l.rewards.any((r) => r.placed && r.item == 'boat') && boatsOf(l).length < 3) _boat(),
        ..._friends(boatsOf(l)),
        if (weather != Weather.rain && (seasons?.monsoon(today) ?? false))
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: RainPainter(() => widget.clock.time, widget.clock, passing: true)))),
        if (weather == Weather.rain)
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: RainPainter(() => widget.clock.time, widget.clock)))),
        ..._bubbles(l, mine),
        // Dragging up anywhere on the scene opens the list.
        Positioned(
          left: 0,
          right: 0,
          bottom: MediaQuery.paddingOf(context).bottom + 116,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Toy('isle_palm', 'Past days', widget.onPast),
              const SizedBox(width: 14),
              Flexible(child: _Handle(onTap: widget.onPull, count: mine.length)),
              const SizedBox(width: 14),
              _Toy('tag', 'Can I buy this?', widget.onBuy),
            ],
          ),
        ),
        _head(safe, l),
      ],
    );
  }

  // ---------------------------------------------------------------- number

  Widget _head(SafeToSpend s, Ledger l) {
    final pad = MediaQuery.paddingOf(context);
    return Positioned(
      left: 0,
      right: 0,
      top: pad.top + 10,
      child: Stack(
        // Room for both buttons, or their lower half could not be touched.
        clipBehavior: Clip.none,
        children: [
          Container(
            alignment: Alignment.topCenter,
            constraints: const BoxConstraints(minHeight: 112),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 70),
              child: Press(
                label: s.known
                    ? '${s.estimated ? 'About ' : ''}${Money.format(s.safe)} safe today'
                    : 'Set your salary',
                onTap: () => s.known ? showPaper<void>(context, (_) => SafeSheet(s)) : widget.onSettings(),
                child: Column(
                  children: [
                    if (s.known) ...[
                      Text(s.restDay ? 'Rest day' : 'Safe today', style: Type.body(15, color: Tint.inkSoft, weight: 700)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (s.estimated) Text('~', style: Type.display(40, color: Tint.inkSoft)),
                            // Whole rupees, rounded down; the exact figure is on tap.
                            RollingAmount(s.safe - s.safe % 100, style: Type.display(60)),
                          ],
                        ),
                      ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text('Set your salary', textAlign: TextAlign.center, style: Type.display(28)),
                      ),
                    ?widget.badge,
                  ],
                ),
              ),
            ),
          ),
          // From early evening until today has been looked at.
          if (DateTime.now().hour >= 18 && l.txs.isNotEmpty && !l.reviews.contains(ref.watch(todayProvider)))
            Positioned(left: 12, top: 0, child: Dot(Icons.nightlight_round, label: 'Tuck in', size: 56, ink: const Color(0xFF7C5CC4), onTap: widget.onTuck)),
          Positioned(
            right: 12,
            top: 0,
            child: Press(
              label: 'Settings',
              onTap: widget.onSettings,
              depth: .1,
              child: Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(color: Tint.paper, shape: BoxShape.circle, boxShadow: softShadow),
                alignment: const Alignment(0, .3),
                child: const Face(Critter.income, size: 40),
              ),
            ),
          ),
          if (l.txs.isNotEmpty) Positioned(right: 14, top: 62, child: Dot(Icons.question_answer_rounded, label: 'Ask Chillu', size: 48, onTap: widget.onAsk)),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- creatures

  final _boxes = <int, GlobalKey>{};
  Rect _boxOf(int id) {
    final r = _boxes[id]!.currentContext!.findRenderObject()! as RenderBox;
    return r.localToGlobal(Offset.zero) & r.size;
  }

  Widget _creature(Ledger l, Category c, _Spot spot, {required bool awake, required bool animated, required bool night, required int spent}) {
    final who = Critter.of(c);
    final actor = widget.troupe.of(who);
    final body = widget.troupe.body(c.id);
    final mood = c.id == Cat.savings ? Mood.happy : moodOf(spent, c.planPaise);
    final stage = stageOf(xpOf(l, c.id));
    actor
      ..hat = hatOf(l, c.creatureId)
      ..girth = switch (mood) {
        Mood.sleepy => .20,
        Mood.full => .09,
        _ => 0,
      }
      ..pause = animated && !night ? (awake ? 0 : 1.8) : double.infinity
      ..settle(night || mood == Mood.sleepy ? 'sleepy' : 'idle');
    final grow = switch (stage) {
      Growth.baby => .86,
      Growth.grown => 1.0,
      Growth.legendary => 1.1,
    };
    final box = 3.7 * _unit * (spot.y > 0 ? .50 : .56) * grow;
    final g = AtlasStore.instance.sprites[who.sprite]?.ground ?? .8;
    final at = _ground(spot);
    final moodWord = switch (mood) {
      Mood.playful => 'hungry and playful',
      Mood.happy => 'happy',
      Mood.full => 'full',
      Mood.sleepy => 'round and sleepy',
    };
    void poke() {
      Feel.creature(who.sprite);
      Feel.play('bubble');
      actor.play(actor.clip == 'poke' ? 'happy' : 'poke');
      // The neighbours turn to see what happened.
      Future<void>.delayed(const Duration(milliseconds: 260), () {
        if (mounted) widget.troupe.cheer(who);
      });
    }

    return Positioned(
      key: ValueKey(c.id),
      left: at.dx - box / 2,
      top: at.dy - box * g,
      width: box,
      height: box,
      child: ListenableBuilder(
        listenable: widget.clock,
        builder: (_, child) {
          body.tick(widget.clock.dt, actor, widget.size.width * .4);
          return Transform.translate(offset: Offset(body.x, body.y + _Bob.at(widget.clock.time)), child: child);
        },
        child: Stack(
          clipBehavior: Clip.none,
          key: _boxes[c.id] ??= GlobalKey(),
          children: [
            if (stage == Growth.legendary) Positioned.fill(child: CustomPaint(painter: _Halo(g))),
            if (widget.focused == c.id) SizedBox.square(dimension: box) else CreatureView(actor, size: box, shadow: who.color, tint: who.tint),
            // Touch only the character, not the empty corners of its frame.
            Positioned.fill(
              left: box * .2,
              right: box * .2,
              top: box * .26,
              bottom: box * .12,
              child: Semantics(
                button: true,
                label: '${who.name}, ${who.label}, $moodWord',
                onTap: poke,
                onLongPress: () => widget.onFocus(c.id, _boxOf(c.id)),
                child: GestureDetector(excludeFromSemantics: true, 
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => actor.press(),
                  onTapUp: (_) => actor.release(),
                  onTapCancel: actor.release,
                  onTap: poke,
                  onLongPressStart: (_) {
                    Feel.thud();
                    actor
                      ..release()
                      ..play('happy');
                    widget.onFocus(c.id, _boxOf(c.id));
                  },
                  // Held still it steps forward; moved, it is carried.
                  onLongPressMoveUpdate: (d) {
                    if (!body.held) {
                      if (d.offsetFromOrigin.distance < 26) return;
                      widget.onFocus(null, Rect.zero);
                      actor.play('poke');
                    }
                    body
                      ..held = true
                      ..x = (d.offsetFromOrigin.dx).clamp(-widget.size.width * .4, widget.size.width * .4)
                      ..y = math.min(0, d.offsetFromOrigin.dy);
                  },
                  onLongPressEnd: (d) {
                    if (!body.held) return;
                    body
                      ..held = false
                      ..vx = d.velocity.pixelsPerSecond.dx.clamp(-500, 500)
                      ..vy = d.velocity.pixelsPerSecond.dy.clamp(-900, 600);
                    if (body.y == 0) body.y = -.01;
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Found things: name, place on the island, size against the island.
  static const _things = [
    ('umbrella', _Spot(2.95, .15, -.05), .20),
    ('bench', _Spot(-1.05, 1.25, .54), .13),
    ('lantern', _Spot(1.55, 1.25, .54), .15),
    ('pinwheel', _Spot(-2.55, .05, -.05), .11),
    ('pot', _Spot(-1.40, -2.2, -.05), .062),
    ('mushroom', _Spot(1.40, -2.2, -.05), .066),
    ('football', _Spot(0, -2.2, -.05), .046),
  ];

  /// The centre of a festival or birthday, standing on the island.
  Widget _festive(String name, _Spot spot, double k) {
    final at = _ground(spot), r = AtlasStore.instance.sprites[name]?.clips['loop']?.rect;
    final w = _w * k / (r?.width ?? .8);
    return Positioned(
      key: const ValueKey('party'),
      left: at.dx - w / 2,
      top: at.dy - w * (r?.bottom ?? .9),
      child: IgnorePointer(child: _Bob(widget.clock, child: SpriteFrame(name, width: w))),
    );
  }

  /// A Christmas star on a long thread from the sky.
  Widget _star() => Positioned(
    left: widget.size.width * .10,
    top: 0,
    child: IgnorePointer(
      child: ListenableBuilder(
        listenable: widget.clock,
        builder: (_, child) => Transform.rotate(angle: .035 * math.sin(widget.clock.time * .8), alignment: Alignment.topCenter, child: child),
        child: Column(
          children: [
            Container(width: 1.6, height: widget.size.height * .19, color: const Color(0x667A3B22)),
            SpriteFrame('xstar', width: _w * .17),
          ],
        ),
      ),
    ),
  );

  List<Widget> _decor(Ledger l, {required bool near, bool busy = false}) {
    final own = {for (final r in l.rewards) if (r.placed) r.item};
    if (own.isEmpty) return const [];
    final sprites = AtlasStore.instance.sprites;
    return [
      for (final (name, spot, k) in _things)
        // A festival takes the middle spot for its days.
        if (own.contains(name) && (spot.y < -1.6) == near && !(busy && name == 'football'))
          () {
            final at = _ground(spot), w = _w * k / (sprites[name]?.clips['loop']?.rect.width ?? .8);
            final foot = sprites[name]?.clips['loop']?.rect.bottom ?? .9;
            return Positioned(
              key: ValueKey(name),
              left: at.dx - w / 2,
              top: at.dy - w * foot,
              child: IgnorePointer(child: _Bob(widget.clock, child: SpriteFrame(name, width: w))),
            );
          }(),
      if (!near && own.contains('kite'))
        Positioned(
          right: widget.size.width * .04,
          top: _top - 20,
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: widget.clock,
              builder: (_, child) {
                final t = widget.clock.time;
                return Transform.translate(offset: Offset(9 * math.sin(t * .7), 7 * math.sin(t * 1.1)), child: Transform.rotate(angle: .10 * math.sin(t * .9), child: child));
              },
              child: SpriteFrame('kite', width: _w * .19),
            ),
          ),
        ),
    ];
  }

  /// Floats on the front water, a little sunk in.
  Widget _boat() => Positioned(
          left: widget.size.width * .03,
          top: math.max(_level.target, _top + _h * .80) - _w * .20 * .64,
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: widget.clock,
              builder: (_, child) {
                final t = widget.clock.time;
                return Transform.translate(
                  offset: Offset(16 * math.sin(t * .22), 3 * math.sin(t * 1.2)),
                  child: Transform.rotate(angle: .05 * math.sin(t * .95), child: child),
                );
              },
              child: SpriteFrame('boat', width: _w * .20),
            ),
          ),
        );

  /// Friends who owe something, out on the near water. The rest are on the
  /// full sea.
  List<Widget> _friends(List<Boat> boats) {
    if (boats.isEmpty) return const [];
    final w = _w * .185, y = math.max(_level.target, _top + _h * .84);
    const spots = [(.78, .05), (.50, .12), (.24, .06)];
    return [
      for (final (i, b) in boats.take(3).indexed)
        Positioned(
          key: ValueKey('boat ${b.friend}'),
          left: widget.size.width * spots[i].$1 - w / 2,
          // On short screens they stay clear of the buttons below.
          top: math.min(y + _w * spots[i].$2 - w * .62, widget.size.height - MediaQuery.paddingOf(context).bottom - 180 - w),
          child: ListenableBuilder(
            listenable: widget.clock,
            builder: (_, child) {
              final t = widget.clock.time;
              return Transform.translate(
                offset: Offset(7 * math.sin(t * .31 + i * 2), 3 * math.sin(t * 1.15 + i * 1.6)),
                child: Transform.rotate(angle: .05 * math.sin(t * .9 + i * 2.2), alignment: const Alignment(0, .6), child: child),
              );
            },
            child: Press(label: "${b.friend}'s boat, ${Money.format(b.left)}", onTap: widget.onBoats, child: BoatView(b.friend, width: w)),
          ),
        ),
    ];
  }

  Widget _egg(int count) {
    final at = _ground(const _Spot(-1.35, .25, .2));
    final w = math.min(74.0, _w * .138);
    return Positioned(
      left: at.dx - w / 2,
      top: at.dy - w * .92,
      child: ListenableBuilder(
        listenable: widget.clock,
        builder: (_, child) {
          // Shakes in short bursts to be noticed.
          final t = widget.clock.time % 3.2;
          final shake = t < .7 ? math.sin(t * 34) * .10 * (1 - t / .7) : 0.0;
          return Transform.translate(
            offset: Offset(0, _Bob.at(widget.clock.time)),
            child: Transform.rotate(angle: shake, alignment: Alignment.bottomCenter, child: child),
          );
        },
        child: Press(
          label: count == 1 ? 'One payment needs a creature' : '$count payments need a creature',
          onTap: widget.onEggs,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SpriteFrame('egg', width: w),
              Positioned(
                right: -4,
                top: 2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: Tint.ink, shape: BoxShape.circle),
                  child: Text('$count', textScaler: TextScaler.noScaling, style: Type.body(14, color: Tint.paper, weight: 800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The thing being saved for: an island that comes closer as it fills.
  Widget _dream(Ledger l, Goal g) {
    final saved = savedFor(l, g);
    final t = g.targetPaise <= 0 ? 0.0 : clamp01(saved / g.targetPaise);
    final w = widget.size.width * lerp(.20, .34, t);
    return Positioned(
      left: widget.size.width * .06,
      top: widget.size.height * .30 - w * .2,
      child: Press(
        label: '${g.name}, ${(t * 100).floor()} percent saved',
        onTap: widget.onGoal ?? () => say(context, '${g.name}: ${Money.format(saved)} of ${Money.format(g.targetPaise)}'),
        child: Opacity(
          opacity: lerp(.55, .95, t),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SpriteFrame('island', width: w, tint: const Color(0xFFDDEBFA)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.circular(10)),
                child: Text('${(t * 100).floor()}%', style: Type.body(12, weight: 800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------- bubbles

  List<Widget> _bubbles(Ledger l, List<Tx> mine) {
    const spots = [Offset(.29, -2), Offset(.71, -22), Offset(.50, -62), Offset(.22, -78), Offset(.79, -92)];
    final items = mine.where((t) => t.type != 'transfer').take(5).toList();
    return [
      for (var i = 0; i < items.length; i++)
        () {
          final t = items[i], open = _popped == t.id;
          final spot = spots[t.id % 5];
          final who = t.type == 'income' ? Critter.income : (l.category(t.categoryId) == null ? Critter.egg : Critter.of(l.category(t.categoryId)!));
          final name = l.merchantName(t).isEmpty ? who.label : l.merchantName(t);
          return Positioned(
            key: ValueKey('b${t.id}'),
            left: widget.size.width * spot.dx - 90,
            top: _top + 56 + spot.dy,
            width: 180,
            child: ListenableBuilder(
              listenable: widget.clock,
              builder: (_, child) => Transform.translate(offset: Offset(0, 5 * math.sin(widget.clock.time * 1.1 + t.id * 1.7)), child: child),
              child: Center(
                child: Press(
                  label: '$name, ${Money.format(t.amountPaise)}',
                  onTap: () {
                    if (open) return widget.onOpen(t);
                    Feel.play('bubble');
                    setState(() => _popped = t.id);
                  },
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    // The air around a bubble counts as the bubble.
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: CustomPaint(
                      painter: BubblePainter(who.color),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${t.type == 'income' || t.type == 'refund' ? '+' : ''}${Money.format(t.amountPaise)}',
                              maxLines: 1,
                              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                              style: Type.display(17),
                            ),
                            if (open) Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(13, weight: 700)),
                          ],
                        ),
                      ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }(),
    ];
  }
}

/// Everything on the island floats together.
class _Bob extends StatelessWidget {
  const _Bob(this.clock, {required this.child});

  final StageClock clock;
  final Widget child;

  static double at(double time) => 4 * math.sin(time * .9);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: clock,
    child: child,
    builder: (_, child) => Transform.translate(offset: Offset(0, at(clock.time)), child: child),
  );
}

/// A small object on a white coin.
class _Toy extends StatelessWidget {
  const _Toy(this.sprite, this.label, this.onTap);

  final String sprite;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Press(
    label: label,
    onTap: onTap,
    depth: .1,
    child: Container(
      width: 54,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: Tint.paper.withValues(alpha: .92), shape: BoxShape.circle, boxShadow: softShadow),
      child: SpriteFrame(sprite, width: 44),
    ),
  );
}

class _Handle extends StatelessWidget {
  const _Handle({required this.onTap, required this.count});

  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) => Press(
    label: 'Open payments list',
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.fromLTRB(16, 9, 20, 9),
      decoration: BoxDecoration(color: Tint.paper.withValues(alpha: .92), borderRadius: BorderRadius.circular(24), boxShadow: softShadow),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.keyboard_arrow_up_rounded, color: Tint.ink),
          const SizedBox(width: 4),
          Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(count == 0 ? 'Payments' : '$count today', style: Type.body(14, weight: 800)))),
        ],
      ),
    ),
  );
}

class _Halo extends CustomPainter {
  _Halo(this.ground);

  final double ground;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * (ground - .02));
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..scale(1, .3)
      ..drawCircle(
        Offset.zero,
        size.width * .33,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = Tint.gold,
      )
      ..restore();
    for (var i = 0; i < 5; i++) {
      final a = math.pi * (1.15 + i * .175);
      final p = Offset(size.width / 2 + math.cos(a) * size.width * .36, size.height * .55 + math.sin(a) * size.height * .36);
      _star(canvas, p, i.isEven ? 5 : 3.4);
    }
  }

  void _star(Canvas canvas, Offset c, double r) {
    final p = Path()..moveTo(c.dx, c.dy - r);
    for (var i = 1; i < 8; i++) {
      final k = i.isOdd ? r * .36 : r, a = -math.pi / 2 + i * math.pi / 4;
      p.lineTo(c.dx + math.cos(a) * k, c.dy + math.sin(a) * k);
    }
    canvas.drawPath(p..close(), Paint()..color = Tint.gold);
  }

  @override
  bool shouldRepaint(_Halo old) => old.ground != ground;
}

/// How the big number was made. Every line comes from the engine.
class SafeSheet extends StatelessWidget {
  const SafeSheet(this.s, {super.key});

  final SafeToSpend s;

  @override
  Widget build(BuildContext context) {
    Widget row(String a, int v, {Color color = Tint.ink, String sign = ''}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(a, style: Type.body(16, weight: 700))),
          Text('$sign${Money.format(v)}', style: Type.body(17, weight: 800, color: color)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.shortfall > 0 ? '${Money.format(s.shortfall)} short today' : '${Money.format(s.safe)} today', style: Type.display(30)),
        const SizedBox(height: 8),
        row(s.estimated ? 'Income (expected)' : 'Income', s.available),
        row('Spent', s.spent, sign: s.spent > 0 ? '−' : ''),
        row('Bills & EMI left', s.commitmentsLeft, sign: s.commitmentsLeft > 0 ? '−' : ''),
        row('Savings', s.savingsLeft, sign: s.savingsLeft > 0 ? '−' : ''),
        const Divider(height: 18, color: Color(0x221F2A37)),
        row('Left for ${s.daysLeft} ${s.daysLeft == 1 ? 'day' : 'days'}', s.spendable, color: s.spendable < 0 ? Tint.laterite : Tint.backwater),
      ],
    );
  }
}
