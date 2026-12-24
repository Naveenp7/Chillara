import 'dart:async';
import 'dart:math' as math;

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
import 'coin_pile.dart';
import 'number_pad.dart';

/// Type an amount, throw the coins at a creature, done.
///
/// The expense is reported through [onFed] the moment the coins leave the
/// hand; the animation that follows can always be tapped away.
class AddOverlay extends StatefulWidget {
  const AddOverlay({super.key, required this.origin, required this.onFed, required this.onClosed});

  /// Centre of the mascot button that opened the sheet.
  final Offset origin;
  final void Function(Cast who, int paise) onFed;
  final VoidCallback onClosed;

  @override
  State<AddOverlay> createState() => AddOverlayState();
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
  late final _rise = [for (final _ in Cast.feedable) Spring(0, stiffness: 240, damping: .58)];
  final _actors = [for (final c in Cast.feedable) Actor(c.name)];
  late final _pile = CoinPile(_landed);
  final List<_Spark> _sparks = [
    for (var i = 0; i < 9; i++) _Spark(-math.pi * (.08 + .84 * i / 8), 300 + (i * 97 % 160), i * .13),
  ];

  AmountEntry _amount = const AmountEntry();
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
    _ticker.start();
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
    for (var i = 0; i < _rise.length; i++) {
      _rise[i].target = _closing || _age < .10 + i * .06 ? 0 : 1;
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
      HapticFeedback.selectionClick();
    }
  }

  /// The creature a throw or drag is heading for.
  int? _targetFor(Offset at, Offset velocity) {
    var best = -1;
    var score = double.infinity;
    final fast = velocity.distance > 350 && velocity.dy < -120;
    for (var i = 0; i < _actors.length; i++) {
      final to = _l.mouth(i) - at;
      final double s;
      if (fast) {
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
    if (_fed != null || _amount.paise == 0 || !_l.grabZone.contains(_down)) return;
    _pile.grab(d.localPosition);
    HapticFeedback.lightImpact();
  }

  void _dragUpdate(DragUpdateDetails d) {
    if (!_pile.held) return;
    _pile.drag(d.localPosition);
    _aim(_targetFor(d.localPosition, Offset.zero));
  }

  void _dragEnd(DragEndDetails d) {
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
    _aim(null);
    _pile.letGo();
  }

  void _feed(int i, Offset velocity) {
    if (_fed != null || _closing) return;
    if (_amount.paise == 0) {
      _actors[i].play('poke');
      _shake.v = 26;
      HapticFeedback.lightImpact();
      return;
    }
    setState(() => _fed = i);
    _aim(i);
    widget.onFed(Cast.feedable[i], _amount.paise);
    if (calm(context)) {
      _pile.setCount(0);
      _actors[i].swallow();
      _finishSoon(500);
      return;
    }
    _pile.throwTo(_l.mouth(i), velocity, fromAbove: Cast.feedable[i] == Cast.biri);
  }

  void _landed(bool last) {
    final a = _actors[_fed!];
    a.bump(last ? 4 : 1.8);
    if (last) {
      HapticFeedback.mediumImpact();
      a.swallow();
      _finishSoon(950);
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _finishSoon(int ms) => _autoClose = Timer(Duration(milliseconds: ms), close);

  // ------------------------------------------------------------- building

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      _l = _Layout(c.biggest, MediaQuery.paddingOf(context), widget.origin);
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
              for (var i = 0; i < _actors.length; i++) _creature(i),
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
    final who = Cast.feedable[i];
    final chosen = _fed == null || _fed == i;
    final top = lerp(_l.sheet.top + 20, _l.creatureTop, _rise[i].x);
    return Positioned(
      left: _l.creatureX(i) - _l.box / 2,
      top: top,
      width: _l.box,
      height: _l.box,
      child: Semantics(
        button: true,
        label: '${who.category}, ${who.label}',
        excludeSemantics: true,
        onTap: () => _feed(i, Offset.zero),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _actors[i].press(),
          onTapUp: (_) => _actors[i].release(),
          onTapCancel: () => _actors[i].release(),
          onTap: () => _feed(i, Offset.zero),
          child: AnimatedOpacity(
            opacity: chosen ? 1 : .45,
            duration: const Duration(milliseconds: 200),
            child: CreatureView(_actors[i], size: _l.box, shadow: who.color),
          ),
        ),
      ),
    );
  }

  Widget _sheet() => Column(
    children: [
      SizedBox(
        height: _Layout.labels,
        child: Row(
          children: [
            for (final c in Cast.feedable)
              Expanded(
                child: Center(
                  child: Text(
                    c.category!,
                    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                    style: Type.body(15, color: Tint.inkSoft, weight: 700),
                  ),
                ),
              ),
          ],
        ),
      ),
      SizedBox(
        height: _Layout.amount,
        child: ListenableBuilder(
          listenable: _frame,
          builder: (_, child) => Transform.translate(offset: Offset(_shake.x * 9, 0), child: child),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _amount.shown,
                textScaler: TextScaler.noScaling,
                style: Type.display(
                  58,
                  color: _amount.paise == 0 ? Tint.inkSoft.withValues(alpha: .55) : Tint.ink,
                ),
              ),
            ),
          ),
        ),
      ),
      SizedBox(height: _l.pileRoom),
      Expanded(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 8 + MediaQuery.paddingOf(context).bottom),
          child: NumberPad(onKey: _key, onClear: _clear),
        ),
      ),
    ],
  );
}

class _Layout {
  _Layout(this.size, EdgeInsets pad, Offset origin) {
    final h = math.min(size.height * .62, 520.0 + pad.bottom);
    sheet = Rect.fromLTWH(0, size.height - h, size.width, h);
    pileRoom = (h * .24).clamp(84.0, 124.0);
    pile = Offset(size.width / 2, sheet.top + labels + amount + pileRoom - 20);
    box = math.min(math.min(size.width / Cast.feedable.length * 1.30, (sheet.top - pad.top) * 1.16), 290);
    final info = AtlasStore.instance.sprites[Cast.feedable.first.name];
    creatureTop = sheet.top - box * .045 - box * (info?.ground ?? .8);
  }

  static const labels = 38.0, amount = 62.0;

  final Size size;
  late final Rect sheet;
  late final double pileRoom, box, creatureTop;
  late final Offset pile;

  /// Coins can be picked up here; the number pad below keeps its own touches.
  Rect get grabZone => Rect.fromLTRB(0, sheet.top + labels, size.width, pile.dy + 20);

  double creatureX(int i) => size.width * (i + .5) / Cast.feedable.length;

  Offset mouth(int i) {
    final m = AtlasStore.instance.sprites[Cast.feedable[i].name]?.mouth ?? const Offset(.5, .5);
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
