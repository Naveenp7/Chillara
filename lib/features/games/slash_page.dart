import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/native.dart';
import '../../core/treats.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import 'bills.dart';
import 'slash.dart';
import 'table.dart';

class SlashGame extends FlameGame {
  SlashGame(this.onOver, {this.steady = false});

  final VoidCallback onOver;

  /// No shaking when animations are turned down.
  final bool steady;
  final rules = Slash(700);
  final score = ValueNotifier(0), seconds = ValueNotifier(Slash.length.toInt());
  final _trail = <({Offset at, double age})>[];
  Offset? _finger;
  bool _told = false;

  static const _heads = [Tint.gold, Color(0xFFFF8A7A), Color(0xFF7CC8F5), Color(0xFFB79BEA)];

  @override
  Color backgroundColor() => const Color(0x00000000);

  double get _k => size.x / Slash.width;

  void down(Offset p) {
    rules.begin();
    _trail.clear();
    _finger = p / _k;
  }

  void move(Offset p) {
    final to = p / _k, from = _finger ?? to;
    _finger = to;
    _trail.add((at: to, age: 0));
    final hit = rules.swipe(from, to);
    if (hit.bills > 0) {
      Feel.light();
      Feel.play('pop');
    }
    if (hit.coins > 0) {
      Feel.thud();
      Feel.play('coin');
    }
    score.value = rules.score;
  }

  @override
  void update(double dt) {
    super.update(dt);
    rules
      ..height = size.y / _k
      ..tick(math.min(dt, 1 / 30));
    seconds.value = rules.left.ceil();
    for (var i = 0; i < _trail.length; i++) {
      _trail[i] = (at: _trail[i].at, age: _trail[i].age + dt);
    }
    _trail.removeWhere((t) => t.age > .16);
    if (rules.over && !_told && rules.bits.isEmpty) {
      _told = true;
      onOver();
    }
  }

  void _coin(Canvas canvas, Flyer f, double opacity, double k) {
    final clip = AtlasStore.instance.sprites['coin']?.clips['loop'];
    if (clip == null) return;
    final s = 62.0 * k;
    canvas.translate(-s / 2, -s / 2);
    paintFrame(canvas, Size.square(s), clip, (rules.time * 14 + f.look * 4).floor() % clip.count, opacity);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.scale(_k);
    final hurt = rules.time - rules.oops;
    if (hurt < .3 && !steady) canvas.translate(math.sin(hurt * 70) * 5 * (1 - hurt / .3), 0);
    for (final f in rules.flyers) {
      canvas
        ..save()
        ..translate(f.at.dx, f.at.dy);
      if (f.coin) {
        // A green ring says "keep", by shape as well as by colour.
        canvas.drawCircle(Offset.zero, 32, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = Tint.backwater);
        _coin(canvas, f, 1, 1);
      } else {
        canvas.rotate(f.angle);
        paintBill(canvas, const Size(56, 66), head: _heads[f.look]);
      }
      canvas.restore();
    }
    for (final b in rules.bits) {
      final fade = clamp01((1.4 - b.age) / .5);
      canvas
        ..save()
        ..translate(b.at.dx, b.at.dy);
      if (b.flyer.coin) {
        _coin(canvas, b.flyer, fade, 1 + b.age * .5);
      } else {
        canvas
          ..rotate(b.cut + b.angle - b.flyer.angle)
          ..clipRect(b.side > 0 ? const Rect.fromLTRB(-90, 0, 90, 90) : const Rect.fromLTRB(-90, -90, 90, 0))
          ..rotate(b.flyer.angle - b.cut);
        if (fade < 1) canvas.saveLayer(const Rect.fromLTRB(-60, -60, 60, 60), Paint()..color = Color.fromRGBO(0, 0, 0, fade));
        paintBill(canvas, const Size(56, 66), head: _heads[b.flyer.look]);
        if (fade < 1) canvas.restore();
      }
      canvas.restore();
    }
    for (var i = 1; i < _trail.length; i++) {
      final t = 1 - _trail[i].age / .16;
      canvas.drawLine(
        _trail[i - 1].at,
        _trail[i].at,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 11 * t
          ..shader = ui.Gradient.linear(_trail[i - 1].at, _trail[i].at + const Offset(.1, .1), [Tint.laterite.withValues(alpha: .7 * t), Tint.gold.withValues(alpha: t)]),
      );
    }
  }
}

class SlashPage extends ConsumerStatefulWidget {
  const SlashPage({super.key});

  @override
  ConsumerState<SlashPage> createState() => _SlashPageState();
}

class _SlashPageState extends ConsumerState<SlashPage> {
  SlashGame? _game;
  bool _over = false;
  Treat? _gift;

  bool _paused = false;

  @override
  void dispose() {
    Native.playing(false);
    super.dispose();
  }

  void _start() {
    Native.playing(true);
    setState(() {
      _game = _fresh();
      _over = false;
      _gift = null;
    });
  }

  /// A stray stroke must not end the round, so Back only pauses it.
  void _pause(bool on) {
    on ? _game?.pauseEngine() : _game?.resumeEngine();
    setState(() => _paused = on);
  }

  SlashGame _fresh() => SlashGame(steady: calm(context), () async {
    final score = _game!.rules.score;
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    unawaited(Native.playing(false));
    final gift = await finishGame(ref, 'slash', score);
    if (mounted) {
      setState(() {
        _over = true;
        _gift = gift;
      });
    }
  });

  @override
  Widget build(BuildContext context) {
    final game = _game;
    return PopScope(
      canPop: game == null || _over,
      onPopInvokedWithResult: (popped, _) => popped ? null : _pause(!_paused),
      child: Scaffold(
      body: SkyBack(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (game != null)
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) => game.down(e.localPosition),
                  onPointerMove: (e) => game.move(e.localPosition),
                  child: GameWidget(key: ObjectKey(game), game: game),
                ),
              ),
            Positioned(
              left: 14,
              right: 20,
              top: MediaQuery.paddingOf(context).top + 10,
              child: Row(
                  children: [
                    Dot(Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.pop(context)),
                    if (game != null) ...[
                      const Spacer(),
                      ValueListenableBuilder(valueListenable: game.score, builder: (_, n, _) => Text('$n', style: Type.display(44))),
                      const Spacer(),
                      ValueListenableBuilder(valueListenable: game.seconds, builder: (_, n, _) => Semantics(label: '$n seconds left', excludeSemantics: true, child: SizedBox(width: 48, child: Text('$n', textAlign: TextAlign.right, style: Type.body(22, color: Tint.inkSoft, weight: 700))))),
                    ],
                  ],
              ),
            ),
            if (_paused)
              Positioned.fill(
                child: ColoredBox(
                  color: const Color(0xD9FFF8EC),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ToyButton('Continue', onTap: () => _pause(false)),
                          const SizedBox(height: 8),
                          SoftButton('Leave', color: Tint.ink, onTap: () => Navigator.pop(context)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (game == null) _intro(),
            if (_over && game != null)
              Positioned.fill(
                child: Finish(
                  who: Critter.income,
                  big: '${game.rules.score}',
                  small: '${game.rules.cut} bills cut${game.rules.touched == 0 ? ', savings safe' : ''}',
                  gift: _gift,
                  onAgain: _start,
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _intro() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(26, 70, 26, 20),
      child: Column(
        children: [
          Text('Bill Slash', style: Type.display(38)),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Column(children: [const CustomPaint(size: Size(120, 140), painter: BillIcon()), const SizedBox(height: 14), Text('Slice bills', style: Type.display(22))]),
                  const SizedBox(width: 40),
                  Column(
                    children: [
                      Container(
                        width: 128,
                        height: 128,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Tint.backwater, width: 5)),
                        child: const SpriteFrame('coin', width: 112),
                      ),
                      const SizedBox(height: 14),
                      Text('Keep savings', style: Type.display(22)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          ToyButton('Start', onTap: _start),
        ],
      ),
    ),
  );
}
