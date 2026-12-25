import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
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
import 'coin_pile.dart';
import 'number_pad.dart';

/// Type an amount, throw the coins at a creature, done.
///
/// The expense is reported through [onFed] the moment the coins leave the
/// hand; the animation that follows can always be tapped away.
class AddOverlay extends StatefulWidget {
  const AddOverlay({
    super.key,
    required this.origin,
    required this.critters,
    required this.onFed,
    required this.onClosed,
    this.startPaise = 0,
    this.focus,
    this.badge,
    this.tools = const [],
  });

  /// Most likely first; four fit in front, a swipe shows the next four.
  final List<Critter> critters;
  final int startPaise;

  /// Category to bring to the front, for example from a widget.
  final int? focus;

  /// Small line above the amount: merchant, date or note already chosen.
  final String? badge;
  final List<AddTool> tools;

  /// Centre of the mascot button that opened the sheet.
  final Offset origin;
  final void Function(Critter who, int paise) onFed;
  final VoidCallback onClosed;

  @override
  State<AddOverlay> createState() => AddOverlayState();
}

class AddTool {
  const AddTool(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _Spark {
  _Spark(this.angle, this.speed, this.turn);
  final double angle, speed, turn;
}

class AddOverlayState extends State<AddOverlay> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _frame = ValueNotifier(0);

  final _open = Spring(0, stiffness: 260, damping: .82);
  final _shake = Spring(0, stiffness: 900, damping: .22);
  final _page = Spring(0, stiffness: 260, damping: .9);
  late List<Critter> _who = widget.critters;
  late List<Spring> _rise = [for (final _ in _who) Spring(0, stiffness: 240, damping: .58)];
  late List<Actor> _actors = [for (final c in _who) Actor(c.sprite)];
  bool _paging = false;
  late final _pile = CoinPile(_landed);
  final List<_Spark> _sparks = [
    for (var i = 0; i < 9; i++) _Spark(-math.pi * (.08 + .84 * i / 8), 300 + (i * 97 % 160), i * .13),
  ];

  late AmountEntry _amount = AmountEntry.of(widget.startPaise);
  double _age = 0;
  int? _aimed, _fed;
  bool _closing = false;
  Offset _down = Offset.zero;
  Timer? _autoClose;
  late _Layout _l;

  @override
  void initState() {
    super.initState();
    _open.target = 1;
    _focus();
    _pile.setCount(_amount.coins);
    _ticker.start();
  }

  int get pages => (_who.length / _Layout.perPage).ceil();

  void _focus() {
    final i = _who.indexWhere((c) => c.categoryId == widget.focus);
    if (widget.focus != null && i >= 0) _page.jump((i ~/ _Layout.perPage).toDouble());
  }

  @override
  void didUpdateWidget(AddOverlay old) {
    super.didUpdateWidget(old);
    if (_fed != null) return;
    if (old.startPaise != widget.startPaise && widget.startPaise > 0) {
      _amount = AmountEntry.of(widget.startPaise);
      _pile.setCount(_amount.coins, still: calm(context));
    }
    final same = old.critters.length == widget.critters.length && [for (var i = 0; i < _who.length; i++) i].every((i) => _who[i] == widget.critters[i]);
    if (!same) {
      final gone = _actors;
      _who = widget.critters;
      _rise = [for (final _ in _who) Spring(0, stiffness: 240, damping: .58)];
      _actors = [for (final c in _who) Actor(c.sprite)];
      _aimed = null;
      _page.jump(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final a in gone) {
          a.dispose();
        }
      });
    }
    if (old.focus != widget.focus) _focus();
  }

  void _turnPage(int by) {
    if (_fed != null) return;
    _page.target = (_page.target + by).clamp(0, pages - 1).toDouble();
    Feel.tick();
  }

  @override
  void dispose() {
    _autoClose?.cancel();
    _ticker.dispose();
    for (final a in _actors) {
      a.dispose();
    }
    _frame.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    _age += dt;
    if (calm(context)) {
      _open.jump(_open.target);
      _shake.jump(0);
      for (final r in _rise) {
        r.jump(_closing ? 0 : 1);
      }
    }
    _open.tick(dt);
    _shake.tick(dt);
    if (calm(context)) _page.jump(_page.target);
    if (!_paging) _page.tick(dt);
    for (var i = 0; i < _rise.length; i++) {
      _rise[i].target = _closing || _age < .10 + (i % _Layout.perPage) * .05 ? 0 : 1;
      _rise[i].tick(dt);
    }
    _pile.tick(dt);
    if (_closing && _open.x < .02) {
      _ticker.stop();
      widget.onClosed();
      return;
    }
    _frame.value++;
  }

  void close() {
    if (_closing) return;
    _autoClose?.cancel();
    _closing = true;
    _open
      ..target = 0
      ..stiffness = 380
      ..damping = 1;
  }

  void _key(String k) {
    if (_fed != null || _closing) return;
    setState(() => _amount = _amount.press(k));
    _pile.setCount(_amount.coins, still: calm(context));
  }

  void _clear() {
    if (_fed != null) return;
    setState(() => _amount = const AmountEntry());
    _pile.setCount(0);
  }

  // ------------------------------------------------------------- throwing

  void _aim(int? i) {
    if (_aimed == i) return;
    if (_aimed case final old?) _actors[old].giveUp();
    _aimed = i;
    if (i != null) {
      _actors[i].openMouth();
      Feel.tick();
    }
  }

  /// The creature a throw or drag is heading for.
  int? _targetFor(Offset at, Offset velocity) {
    var best = -1;
    var score = double.infinity;
    final fast = velocity.distance > 350 && velocity.dy < -120;
    final first = _page.target.round() * _Layout.perPage;
    for (var i = first; i < math.min(first + _Layout.perPage, _actors.length); i++) {
      final to = _l.mouth(i) - at;
      final double s;
      if (to.distance < _l.box * .36) {
        // Already on top of the creature: direction no longer matters.
        s = -1;
      } else if (fast) {
        s = ((to.direction - velocity.direction + math.pi) % (2 * math.pi) - math.pi).abs();
      } else {
        s = to.distance > _l.box * .55 ? double.infinity : to.distance;
      }
      if (s < score) {
        score = s;
        best = i;
      }
    }
    if (fast && score > 1.1) return null;
    return best < 0 ? null : best;
  }

  void _dragStart(DragStartDetails d) {
    if (_fed != null) return;
    if (_down.dy < _l.sheet.top + _Layout.labels) {
      _paging = pages > 1;
      return;
    }
    if (_amount.paise == 0 || !_l.grabZone.contains(_down)) return;
    _pile.grab(d.localPosition);
    Feel.light();
  }

  void _dragUpdate(DragUpdateDetails d) {
    if (_paging) {
      _page.x = (_page.x - d.delta.dx / _l.size.width).clamp(-.15, pages - .85);
      return;
    }
    if (!_pile.held) return;
    _pile.drag(d.localPosition);
    _aim(_targetFor(d.localPosition, Offset.zero));
  }

  void _dragEnd(DragEndDetails d) {
    if (_paging) {
      _paging = false;
      final v = d.velocity.pixelsPerSecond.dx / _l.size.width;
      _page.v = -v;
      final to = v.abs() > .6 ? (v < 0 ? (_page.x + .02).ceil() : (_page.x - .02).floor()) : _page.x.round();
      _page.target = to.clamp(0, pages - 1).toDouble();
      Feel.tick();
      return;
    }
    if (!_pile.held) return;
    final v = d.velocity.pixelsPerSecond;
    final i = _targetFor(d.localPosition, v);
    if (i == null) {
      _aim(null);
      _pile.letGo();
      return;
    }
    _feed(i, v);
  }

  void _dragCancel() {
    _paging = false;
    _page.target = _page.x.round().clamp(0, pages - 1).toDouble();
    _aim(null);
    _pile.letGo();
  }

  void _feed(int i, Offset velocity) {
    if (_fed != null || _closing) return;
    if (_amount.paise == 0) {
      _actors[i].play('poke');
      _shake.v = 26;
      Feel.light();
      return;
    }
    setState(() => _fed = i);
    _aim(i);
    widget.onFed(_who[i], _amount.paise);
    if (calm(context)) {
      _pile.setCount(0);
      _actors[i].swallow();
      _finishSoon(500);
      return;
    }
    _pile.throwTo(_l.mouth(i), velocity, fromAbove: const {'biri', 'kavar'}.contains(_who[i].sprite));
  }

  void _landed(bool last) {
    final a = _actors[_fed!];
    a.bump(last ? 4 : 1.8);
    if (last) {
      Feel.thud();
      Feel.creature(_who[_fed!].sprite);
      Feel.play('coin');
      a.swallow();
      _finishSoon(950);
    } else {
      Feel.tick();
    }
  }

  void _finishSoon(int ms) => _autoClose = Timer(Duration(milliseconds: ms), close);

  // ------------------------------------------------------------- building

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      _l = _Layout(c.biggest, MediaQuery.paddingOf(context), this);
      _pile.base = _l.pile;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (d) => _down = d.localPosition,
        onPanStart: _dragStart,
        onPanUpdate: _dragUpdate,
        onPanEnd: _dragEnd,
        onPanCancel: _dragCancel,
        child: ListenableBuilder(
          listenable: _frame,
          child: _sheet(),
          builder: (_, sheet) => Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Semantics(
                  button: true,
                  label: 'Close',
                  child: GestureDetector(
                    onTap: close,
                    child: ColoredBox(
                      color: const Color(0xFFF3F9FF).withValues(alpha: .86 * clamp01(_open.x)),
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < _actors.length; i++)
                if ((i ~/ _Layout.perPage - _page.x).abs() < 1) _creature(i),
              _morph(sheet!),
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _CoinPainter(this)),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  /// The coin button itself grows into the sheet.
  Widget _morph(Widget sheet) {
    final t = _open.x;
    final from = Rect.fromCircle(center: widget.origin, radius: 34);
    final r = Rect.lerp(from, _l.sheet, t)!;
    return Positioned(
      left: r.left,
      top: r.top,
      width: math.max(1, r.width),
      height: math.max(1, r.height + 40),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.lerp(Tint.gold, Tint.paper, clamp01(t * 1.6)),
          borderRadius: BorderRadius.vertical(
            top: const Radius.circular(38),
            bottom: Radius.circular(lerp(38, 0, clamp01(t))),
          ),
          boxShadow: const [BoxShadow(color: Color(0x266B4A2B), blurRadius: 30, offset: Offset(0, -4))],
        ),
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minWidth: _l.sheet.width,
            maxWidth: _l.sheet.width,
            minHeight: _l.sheet.height,
            maxHeight: _l.sheet.height,
            child: Opacity(opacity: clamp01((t - .35) / .4), child: sheet),
          ),
        ),
      ),
    );
  }

  Widget _creature(int i) {
    final who = _who[i];
    // A creature chosen outside, on the widget for example, stands out.
    final focus = _fed == null && _who.any((c) => c.categoryId == widget.focus) ? widget.focus : null;
    final chosen = focus != null ? who.categoryId == focus : _fed == null || _fed == i;
    final top = lerp(_l.sheet.top + 20, _l.creatureTop, _rise[i].x);
    return Positioned(
      left: _l.creatureX(i) - _l.box / 2,
      top: top,
      width: _l.box,
      height: _l.box,
      child: Semantics(
        button: true,
        selected: focus != null && chosen,
        label: '${who.label}, ${who.name}',
        excludeSemantics: true,
        onTap: () => _feed(i, Offset.zero),
        child: GestureDetector(excludeFromSemantics: true, 
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _actors[i].press(),
          onTapUp: (_) => _actors[i].release(),
          onTapCancel: () => _actors[i].release(),
          onTap: () => _feed(i, Offset.zero),
          child: AnimatedOpacity(
            opacity: chosen ? 1 : .45,
            duration: const Duration(milliseconds: 200),
            child: Transform.scale(
              scale: focus == null ? 1 : (chosen ? 1.1 : .9),
              alignment: Alignment.bottomCenter,
              child: CreatureView(_actors[i], size: _l.box, shadow: who.color, tint: who.tint),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheet() => Column(
    children: [
      SizedBox(
        height: _Layout.labels,
        child: ListenableBuilder(
          listenable: _frame,
          builder: (context, _) => Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (var i = 0; i < _who.length; i++)
                if ((i ~/ _Layout.perPage - _page.x).abs() < 1)
                  Positioned(
                    left: _l.creatureX(i) - _l.slot / 2 + 3,
                    top: 2,
                    width: _l.slot - 6,
                    height: 34,
                    child: ExcludeSemantics(
                      child: Center(
                        child: Text(
                          _who[i].label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
                          style: Type.body(13, color: Tint.inkSoft, weight: 700).copyWith(height: 1.12),
                        ),
                      ),
                    ),
                  ),
              if (pages > 1)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var p = 0; p < pages; p++)
                        Container(
                          width: 7 + 11 * (1 - clamp01((_page.x - p).abs())),
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: Color.lerp(const Color(0x331F2A37), Tint.gold, 1 - clamp01((_page.x - p).abs())),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                ),
              if (pages > 1) ...[
                Positioned(left: 0, top: 0, bottom: 0, width: 30, child: _turn(-1, 'Previous creatures')),
                Positioned(right: 0, top: 0, bottom: 0, width: 30, child: _turn(1, 'More creatures')),
              ],
            ],
          ),
        ),
      ),
      SizedBox(
        height: _Layout.amount,
        child: ListenableBuilder(
          listenable: _frame,
          builder: (_, child) => Transform.translate(offset: Offset(_shake.x * 9, 0), child: child),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                if (widget.badge != null)
                  Text(widget.badge!, maxLines: 1, overflow: TextOverflow.ellipsis, textScaler: TextScaler.noScaling, style: Type.body(13, color: Tint.inkSoft, weight: 700)),
                Expanded(child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _amount.shown,
                textScaler: TextScaler.noScaling,
                style: Type.display(
                  58,
                  color: _amount.paise == 0 ? Tint.inkSoft.withValues(alpha: .55) : Tint.ink,
                ),
              ),
            )),
              ],
            ),
          ),
        ),
      ),
      SizedBox(height: _l.pileRoom),
      Expanded(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 8 + MediaQuery.paddingOf(context).bottom),
          child: Row(
            children: [
              _side([for (var i = 0; i < widget.tools.length; i += 2) widget.tools[i]]),
              Expanded(child: NumberPad(onKey: _key, onClear: _clear)),
              _side([for (var i = 1; i < widget.tools.length; i += 2) widget.tools[i]]),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _turn(int by, String label) {
    final on = by < 0 ? _page.target > 0 : _page.target < pages - 1;
    if (!on) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: label,
      onTap: () => _turnPage(by),
      child: GestureDetector(excludeFromSemantics: true, 
        behavior: HitTestBehavior.opaque,
        onTap: () => _turnPage(by),
        child: Icon(by < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: Tint.inkSoft, size: 24),
      ),
    );
  }

  Widget _side(List<AddTool> tools) => SizedBox(
    width: 56,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [for (final t in tools) Dot(t.icon, label: t.label, onTap: t.onTap, size: 48)],
    ),
  );
}

class _Layout {
  _Layout(this.size, EdgeInsets pad, this.s) {
    final h = math.min(size.height * .62, 520.0 + pad.bottom);
    sheet = Rect.fromLTWH(0, size.height - h, size.width, h);
    pileRoom = (h * .24).clamp(84.0, 124.0);
    pile = Offset(size.width / 2, sheet.top + labels + amount + pileRoom - 20);
    box = math.min(math.min(slot * (s._who.length < 3 ? 1.1 : 1.34), (sheet.top - pad.top) * 1.16), 290);
    final info = AtlasStore.instance.sprites[s._who.first.sprite];
    creatureTop = sheet.top - box * .045 - box * (info?.ground ?? .8);
  }

  static const labels = 52.0, amount = 64.0, perPage = 4;

  final AddOverlayState s;
  final Size size;

  int get _inRow => math.min(perPage, s._who.length);
  double get slot => size.width / _inRow;
  late final Rect sheet;
  late final double pileRoom, box, creatureTop;
  late final Offset pile;

  /// Coins can be picked up here; the number pad below keeps its own touches.
  Rect get grabZone => Rect.fromLTRB(0, sheet.top + labels, size.width, pile.dy + 20);

  double creatureX(int i) => slot * (i % perPage + .5) + (i ~/ perPage - s._page.x) * size.width;

  Offset mouth(int i) {
    final m = AtlasStore.instance.sprites[s._who[i].sprite]?.mouth ?? const Offset(.5, .5);
    return Offset(creatureX(i) - box / 2 + m.dx * box, creatureTop + m.dy * box);
  }
}

class _CoinPainter extends CustomPainter {
  _CoinPainter(this.s) : super(repaint: s._frame);

  final AddOverlayState s;

  @override
  void paint(Canvas canvas, Size size) {
    final info = AtlasStore.instance.sprites['coin'];
    if (info == null) return;
    final clip = info.clips['loop']!;
    void coin(Offset at, double w, double turn, double alpha) {
      canvas
        ..save()
        ..translate(at.dx - w / 2, at.dy - w / 2);
      paintFrame(canvas, Size.square(w), clip, ((turn % 1) * clip.count).floor(), clamp01(alpha));
      canvas.restore();
    }

    // The button bursts as it opens.
    final t = s._age / .55;
    if (t < 1 && !calm(s.context)) {
      for (final p in s._sparks) {
        final d = Offset(math.cos(p.angle), math.sin(p.angle)) * p.speed * (1 - (1 - t) * (1 - t)) * .55;
        coin(s.widget.origin + d + Offset(0, 190 * t * t), 30 * (1 - .4 * t), p.turn + t * 1.6, 2 * (1 - t));
      }
    }

    final fade = clamp01((s._open.x - .5) * 3);
    final pile = s._pile;
    final resting = pile.coins.where((c) => c.state == CoinState.pile).length;
    if (resting > 0) {
      paintContact(canvas, pile.base + const Offset(0, 9), 27, Tint.gold, fade * .9);
    }
    for (final c in pile.coins) {
      coin(c.at, CoinPile.coinWidth * c.size, c.turn, c.alpha * fade);
    }
  }

  @override
  bool shouldRepaint(_CoinPainter old) => old.s != s;
}
