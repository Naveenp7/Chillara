import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Curve;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/treats.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/ledger.dart';
import 'bills.dart';
import 'jar.dart';
import 'table.dart';

/// Small to big. The ones fed in the last seven days come first, because only
/// the four smallest sizes appear in the queue.
List<Critter> mergeCast(Ledger l, int today) {
  final fed = l.byCategory(l.between(today - 6, today));
  final list = [...l.categories]
    ..sort((a, b) {
      int rank(int id, bool adopted) => (fed[id] ?? 0) > 0 ? 0 : (adopted ? 1 : 2);
      final r = rank(a.id, a.adopted).compareTo(rank(b.id, b.adopted));
      return r != 0 ? r : a.sort.compareTo(b.sort);
    });
  // Categories may share a body.
  final seen = <String>{};
  return [for (final c in list) if (seen.add('${c.creatureId}${c.colour}')) Critter.of(c)].take(Jar.radii.length).toList();
}

class MergeGame extends FlameGame {
  MergeGame(this.cast, this.onOver);

  final List<Critter> cast;
  final VoidCallback onOver;
  final jar = Jar();
  final score = ValueNotifier(0);
  double _aim = 0;
  int _merges = 0;
  bool _told = false;

  @override
  Color backgroundColor() => const Color(0x00000000);

  double get _unit => math.min(size.x / (Jar.width + 1.1), size.y / (Jar.height + 3.4));
  Offset get _origin => Offset(size.x / 2, size.y - (Jar.height + .7) * _unit);

  void aim(Offset p) => _aim = (p.dx - _origin.dx) / _unit;

  void release() {
    if (jar.drop(_aim)) Feel.light();
  }

  @override
  void update(double dt) {
    super.update(dt);
    jar.tick(math.min(dt, 1 / 30));
    if (jar.merges != _merges) {
      _merges = jar.merges;
      score.value = _merges;
      Feel.creature(cast[jar.pops.last.level % cast.length].sprite);
      Feel.play('bubble');
    }
    if (jar.full && !_told) {
      _told = true;
      Feel.thud();
      onOver();
    }
  }

  void _ball(Canvas canvas, int level, double x, double y, double angle, [double k = 1]) {
    final who = cast[level % cast.length], r = Jar.radii[level] * _unit * k;
    canvas
      ..save()
      ..translate(_origin.dx + x * _unit, _origin.dy + y * _unit)
      ..rotate(angle);
    paintBall(canvas, r, who.color);
    final clip = AtlasStore.instance.sprites[who.sprite]?.clips['face'];
    if (clip != null) {
      // Fit the drawn part of the picture, not its empty edges.
      final box = clip.rect, s = 1.56 * r / math.max(box.width, box.height);
      canvas.translate(-box.center.dx * s, -box.center.dy * s);
      paintFrame(canvas, Size.square(s), clip, 0, 1, tint: who.tint);
      canvas.translate(box.center.dx * s, box.center.dy * s);
    }
    canvas.rotate(-angle);
    paintBall(canvas, r, who.color, back: false);
    canvas.restore();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final u = _unit, o = _origin;
    final glass = RRect.fromRectAndCorners(
      Rect.fromLTRB(o.dx - Jar.width / 2 * u - 7, o.dy - .3 * u, o.dx + Jar.width / 2 * u + 7, o.dy + Jar.height * u + 7),
      topLeft: const Radius.circular(8),
      topRight: const Radius.circular(8),
      bottomLeft: const Radius.circular(30),
      bottomRight: const Radius.circular(30),
    );
    canvas
      ..drawRRect(glass.shift(const Offset(8, 14)), Paint()..color = const Color(0x2A48707F)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16))
      ..drawRRect(glass, Paint()..shader = ui.Gradient.linear(glass.outerRect.topLeft, glass.outerRect.bottomRight, const [Color(0xCCF4FCFF), Color(0x99D5EEF6)]));

    if (jar.ready) {
      final x = jar.clampX(_aim, jar.next), top = -Jar.radii[jar.next] - .35;
      for (var i = 0; i < 14; i++) {
        canvas.drawCircle(Offset(o.dx + x * u, o.dy + (i + 1) * Jar.height / 15 * u), 2, Paint()..color = const Color(0x381F2A37));
      }
      _ball(canvas, jar.next, x, top, 0);
    }
    for (final b in jar.balls) {
      final p = b.body.position, age = jar.now - b.born;
      _ball(canvas, b.level, p.x, p.y, b.body.angle, age < .16 && p.y > 0 ? .7 + .3 * age / .16 : 1);
    }
    for (final p in jar.pops) {
      final t = (jar.now - p.at) / .5, r = Jar.radii[p.level] * u * (1 + t * 1.1);
      canvas.drawCircle(
        Offset(o.dx + p.x * u, o.dy + p.y * u),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - t)
          ..color = cast[p.level % cast.length].color.withValues(alpha: 1 - t),
      );
    }
    canvas
      ..drawRRect(glass, Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xFF8FC0D4))
      ..drawLine(Offset(glass.left + 13, o.dy + u), Offset(glass.left + 13, o.dy + (Jar.height - 1.6) * u), Paint()..color = const Color(0x99FFFFFF)..strokeWidth = 7..strokeCap = StrokeCap.round);
    // What comes after, up in the corner.
    canvas.save();
    canvas.translate(size.x - 44, 44);
    canvas.drawCircle(Offset.zero, 30, Paint()..color = Tint.paper);
    canvas.restore();
    final mini = 20 / (Jar.radii[jar.after] * u);
    _ball(canvas, jar.after, (size.x - 44 - o.dx) / u, (44 - o.dy) / u, 0, mini);
  }

  @override
  void onRemove() {
    jar.dispose();
    super.onRemove();
  }
}

class MergePage extends ConsumerStatefulWidget {
  const MergePage({super.key});

  @override
  ConsumerState<MergePage> createState() => _MergePageState();
}

class _MergePageState extends ConsumerState<MergePage> {
  late MergeGame _game = _fresh();
  bool _over = false;
  Treat? _gift;

  MergeGame _fresh() => MergeGame(mergeCast(ref.read(ledgerProvider).requireValue, ref.read(todayProvider)), () async {
    final score = _game.jar.merges;
    // The game calls this in the middle of a frame.
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    final gift = await finishGame(ref, 'merge', score);
    if (mounted) {
      setState(() {
        _over = true;
        _gift = gift;
      });
    }
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SkyBack(
      child: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                  child: Row(
                    children: [
                      Dot(Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.pop(context)),
                      const Spacer(),
                      ValueListenableBuilder(valueListenable: _game.score, builder: (_, n, _) => Semantics(label: '$n merges', excludeSemantics: true, child: Text('$n', style: Type.display(44)))),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: Semantics(
                    label: 'Jar. Slide, then let go to drop.',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanDown: (d) => _game.aim(d.localPosition),
                      onPanUpdate: (d) => _game.aim(d.localPosition),
                      onPanEnd: (_) => _game.release(),
                      onTapUp: (_) => _game.release(),
                      child: GameWidget(key: ObjectKey(_game), game: _game),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_over)
            Positioned.fill(
              child: Finish(
                who: _game.cast[_game.jar.biggest % _game.cast.length],
                big: '${_game.jar.merges}',
                small: 'merges, up to ${_game.cast[_game.jar.biggest % _game.cast.length].name}',
                gift: _gift,
                onAgain: () => setState(() {
                  _game = _fresh();
                  _over = false;
                  _gift = null;
                }),
              ),
            ),
        ],
      ),
    ),
  );
}
