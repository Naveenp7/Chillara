import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../core/treats.dart';
import '../../creatures/actor.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/insights.dart';
import '../../engine/keepsakes.dart';
import 'den_scene.dart' show stageName;

/// One creature up close. Drag to turn it all the way round.
class CreaturePage extends ConsumerWidget {
  const CreaturePage(this.id, {super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger, c = l.category(id);
    if (c == null) return const PaperPage(title: '', children: []);
    final who = Critter.of(c), xp = xpOf(l, id), stage = stageOf(xp);
    final nature = personality(l, id), fav = favouriteMerchant(l, id);
    final hats = [for (final t in Treat.values) if (t.hat && l.rewards.any((r) => r.item == t.sprite)) t];
    final hat = hatOf(l, c.creatureId);
    final w = math.min(MediaQuery.sizeOf(context).width * .92, 420.0);
    void wear(String? h) {
      Feel.creature(who.sprite);
      ref.store.set('hat:${c.creatureId}', h ?? '');
    }

    return PaperPage(
      title: c.creatureName,
      children: [
        Center(child: Turntable(who, size: w, hat: hat)),
        if (hats.isNotEmpty)
          Center(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _Peg(label: 'No hat', on: hat == null, onTap: () => wear(null), child: const Icon(Icons.block_rounded, color: Tint.inkSoft)),
                for (final h in hats) _Peg(label: h.label, on: hat == h.sprite, onTap: () => wear(h.sprite), child: SpriteFrame(h.sprite, width: 52)),
              ],
            ),
          ),
        Paper(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(stageName(stage), style: Type.display(24))),
                  if (nature != null) Expanded(child: Text(nature, textAlign: TextAlign.right, style: Type.body(17, color: Tint.inkSoft, weight: 700))),
                ],
              ),
              const SizedBox(height: 10),
              Semantics(
                label: stage == Growth.legendary ? 'Fully grown' : '${(stageProgress(xp) * 100).floor()}% to the next stage',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder(
                    tween: Tween(begin: calm(context) ? stageProgress(xp) : 0.0, end: stageProgress(xp)),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 14, color: who.color, backgroundColor: who.color.withValues(alpha: .18)),
                  ),
                ),
              ),
            ],
          ),
        ),
        Paper(
          child: Column(
            children: [
              Line('Eaten in all', value: Money.format(lifetime(l, id))),
              if (fav != null) Line('Favourite', value: '${fav.merchant.name}, ${fav.visits}×'),
              Line('Feeds on', value: c.name),
            ],
          ),
        ),
      ],
    );
  }
}

class _Peg extends StatelessWidget {
  const _Peg({required this.label, required this.on, required this.onTap, required this.child});
  final String label;
  final bool on;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Press(
    label: label,
    selected: on,
    onTap: onTap,
    child: Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Tint.paper,
        shape: BoxShape.circle,
        boxShadow: softShadow,
        border: on ? Border.all(color: Tint.ink, width: 2.4) : null,
      ),
      child: child,
    ),
  );
}

class Turntable extends StatefulWidget {
  const Turntable(this.who, {super.key, required this.size, this.hat});
  final Critter who;
  final double size;
  final String? hat;

  @override
  State<Turntable> createState() => _TurntableState();
}

class _TurntableState extends State<Turntable> with SingleTickerProviderStateMixin {
  late final _actor = Actor(widget.who.sprite, pause: 1);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  /// In whole turns. Rests on a round number, facing forward.
  final _turn = Spring(0, stiffness: 60, damping: .9, within: .004);
  bool _held = false;

  bool get _front => !_held && _turn.resting;

  @override
  void initState() {
    super.initState();
    AtlasStore.instance.warm(widget.who.sprite, const ['turn', 'idle', 'happy']);
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    if (_held) return;
    setState(() => _turn.tick(dt));
    if (_turn.resting) {
      _ticker.stop();
      _actor.play('happy');
    }
  }

  void _release(double velocity) {
    _held = false;
    final flick = velocity / widget.size;
    _turn
      ..v = flick
      ..target = (_turn.x + flick * .35).roundToDouble();
    if (calm(context)) return setState(() => _turn.jump(0));
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _actor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final who = widget.who, clip = AtlasStore.instance.sprites[who.sprite]?.clips['turn'];
    _actor.hat = widget.hat;
    final view = CreatureView(_actor, size: widget.size, shadow: who.color, tint: who.tint);
    return Semantics(
      label: '${who.name}, turn around',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Feel.creature(who.sprite);
          _actor.play(_actor.clip == 'poke' ? 'happy' : 'poke');
        },
        onHorizontalDragStart: clip == null
            ? null
            : (_) => setState(() {
                _held = true;
                _ticker.stop();
              }),
        onHorizontalDragUpdate: clip == null
            ? null
            : (d) {
                final before = (_turn.x * 24).floor();
                setState(() => _turn.jump(_turn.x + d.delta.dx / widget.size));
                if ((_turn.x * 24).floor() != before) Feel.tick();
              },
        onHorizontalDragEnd: clip == null ? null : (d) => _release(d.velocity.pixelsPerSecond.dx),
        child: SizedBox.square(
          dimension: widget.size,
          child: _front || clip == null ? view : CustomPaint(painter: _TurnPainter(who, clip, _turn.x)),
        ),
      ),
    );
  }
}

class _TurnPainter extends CustomPainter {
  _TurnPainter(this.who, this.clip, this.turn) : super(repaint: AtlasStore.instance);
  final Critter who;
  final ClipInfo clip;
  final double turn;

  @override
  void paint(Canvas canvas, Size size) {
    final info = AtlasStore.instance.sprites[who.sprite]!;
    paintContact(canvas, Offset(size.width / 2, size.height * (info.ground - .012)), info.foot * size.width, who.color, 1);
    // Until the big sheet is ready the front pose stands in.
    if (AtlasStore.instance.image(clip) == null) return paintFrame(canvas, size, info.clips['idle']!, 0, 1, tint: who.tint);
    // One clean picture at a time. Blending two would show four eyes.
    paintFrame(canvas, size, clip, (turn * clip.count).round() % clip.count, 1, tint: who.tint);
  }

  @override
  bool shouldRepaint(_TurnPainter old) => old.turn != turn || old.who != who;
}
