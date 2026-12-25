import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/db/seed.dart';
import '../../core/money/money.dart';
import '../../creatures/actor.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/diary.dart';
import '../../engine/insights.dart';
import '../../engine/ledger.dart';
import '../den/den_scene.dart' show stageName;
import '../diary/diary_page.dart';
import '../timeline/edit.dart' show openEdit;
import '../timeline/pickers.dart' show dayWord;
import 'bubble.dart';

/// Blurs the scene once. A live blur would cost most of every frame.
ui.Image? softCopy(RenderRepaintBoundary? scene) {
  if (scene == null || !scene.hasSize || scene.size.isEmpty) return null;
  const small = .25;
  final full = scene.toImageSync(pixelRatio: small);
  final rec = ui.PictureRecorder();
  final all = Offset.zero & Size(full.width.toDouble(), full.height.toDouble());
  Canvas(rec)
    ..clipRect(all)
    ..saveLayer(all, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 4.5, sigmaY: 4.5, tileMode: TileMode.clamp))
    ..drawImage(full, Offset.zero, Paint())
    ..restore();
  final p = rec.endRecording(), out = p.toImageSync(full.width, full.height);
  p.dispose();
  full.dispose();
  return out;
}

/// One creature steps forward, the World goes soft, and what it knows floats
/// around it. It grows from the exact place where it stood.
class FocusLayer extends ConsumerStatefulWidget {
  const FocusLayer({super.key, required this.id, required this.actor, required this.from, required this.scene, required this.onClosed, required this.onFeed});

  final int id;
  final Actor actor;

  /// Its box in the World.
  final Rect from;
  final RenderRepaintBoundary? Function() scene;
  final VoidCallback onClosed;
  final VoidCallback onFeed;

  @override
  ConsumerState<FocusLayer> createState() => FocusLayerState();
}

class FocusLayerState extends ConsumerState<FocusLayer> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _in = Spring(0, stiffness: 190, damping: .74);
  final _beat = ValueNotifier(0.0);
  double _age = 0;
  bool _leaving = false;
  ui.Image? _soft;

  @override
  void initState() {
    super.initState();
    _in.target = 1;
    _ticker.start();
    // One frame later the original has stepped out of the picture.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final soft = softCopy(widget.scene());
        setState(() => _soft = soft);
      });
      WidgetsBinding.instance.scheduleFrame();
    });
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    _age += dt;
    calm(context) ? _in.jump(_in.target) : _in.tick(dt);
    if (_leaving && _in.x < .02) {
      _ticker.stop();
      return widget.onClosed();
    }
    _beat.value = _age;
  }

  void close() {
    if (_leaving) return;
    setState(() => _leaving = true);
    _in
      ..target = 0
      ..stiffness = 300
      ..damping = 1;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _beat.dispose();
    _soft?.dispose();
    super.dispose();
  }

  /// How far a part has arrived; later parts start later.
  double _part(int i) => _leaving ? clamp01(_in.x * 1.6 - .6) : (calm(context) ? 1 : Curves.easeOutBack.transform(clamp01((_age - .10 - i * .055) / .34)));

  Widget _arrive(int i, Widget child) => AnimatedBuilder(
    animation: _beat,
    child: child,
    builder: (_, child) {
      final t = _part(i);
      return Opacity(
        opacity: clamp01(t),
        child: Transform.translate(offset: Offset(0, 26 * (1 - t)), child: Transform.scale(scale: .86 + .14 * t, child: child)),
      );
    },
  );

  void _open(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, today = ref.watch(todayProvider), c = l.category(widget.id);
    if (c == null) return const SizedBox.shrink();
    final who = Critter.of(c), size = MediaQuery.sizeOf(context), pad = MediaQuery.paddingOf(context);
    final spent = spentOn(l, c.id, l.cycle(today)), plan = c.planPaise;
    final last = l.txs.where((t) => t.effect != 0 && l.shares(t).containsKey(c.id)).take(3).toList();
    final week = lastWeek(l, today), line = week == null ? null : diaryLine(l, c, week);
    final nature = personality(l, c.id);

    // Smaller on short phones, so nothing has to scroll on a usual one.
    final ring = math.min(size.width * .74, size.height * .33), body = ring * 1.10;
    final top = pad.top + 96, home = Rect.fromLTWH((size.width - body) / 2, top + ring * .5 - body * .52, body, body);

    Widget creature() => AnimatedBuilder(
      animation: _beat,
      builder: (_, child) {
        final t = _in.x, r = Rect.lerp(widget.from, home, t)!;
        // A small hop on the way.
        final hop = calm(context) ? 0.0 : -46 * math.sin(math.pi * clamp01(t)) * (_leaving ? .4 : 1);
        return Transform.translate(
          offset: r.topLeft - home.topLeft + Offset(0, hop),
          child: Transform.scale(scale: r.width / home.width, alignment: Alignment.topLeft, child: child),
        );
      },
      child: Semantics(
        button: true,
        label: who.name,
        onTap: _poke,
        child: GestureDetector(
          excludeFromSemantics: true,
          onTapDown: (_) => widget.actor.press(),
          onTapUp: (_) => widget.actor.release(),
          onTapCancel: widget.actor.release,
          onTap: _poke,
          child: CreatureView(widget.actor, size: body, shadow: who.color, tint: who.tint),
        ),
      ),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: 'Close',
            button: true,
            onTap: close,
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onTap: close,
              child: AnimatedBuilder(
                animation: _beat,
                builder: (_, _) => CustomPaint(painter: _Veil(_soft, who.color, clamp01(_in.x))),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: SingleChildScrollView(
            hitTestBehavior: HitTestBehavior.deferToChild,
            physics: const ClampingScrollPhysics(),
            child: SizedBox(
              width: size.width,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    children: [
                      SizedBox(height: pad.top + 14),
                      SizedBox(
                        height: 82,
                        child: IgnorePointer(
                          child: _arrive(
                            0,
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: FittedBox(
                                child: Column(
                                  children: [
                                    Text(who.name, style: Type.display(40)),
                                    Text([stageName(stageOf(xpOf(l, c.id))), ?nature].join(' · '), style: Type.body(16, weight: 700)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IgnorePointer(
                        child: SizedBox.square(
                          dimension: ring,
                          child: AnimatedBuilder(
                            animation: _beat,
                            builder: (_, _) => CustomPaint(
                              painter: _PlanRing(who.color, plan <= 0 ? null : spent / plan, _leaving ? clamp01(_in.x * 1.6 - .6) : clamp01(calm(context) ? 1 : (_age - .08) / .3), calm(context) ? 1 : Curves.easeOutCubic.transform(clamp01((_age - .25) / .8))),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      IgnorePointer(child: _arrive(1, _Meal(c, spent))),
                      const SizedBox(height: 12),
                      for (final (i, t) in last.indexed)
                        _arrive(
                          2 + i,
                          Align(
                            alignment: Alignment(const [-.55, .62, -.18][i], 0),
                            child: AnimatedBuilder(
                              animation: _beat,
                              builder: (_, child) => Transform.translate(offset: calm(context) ? Offset.zero : Offset(3 * math.sin(_age * .8 + i * 2), 3 * math.sin(_age * 1.1 + i * 1.9)), child: child),
                              child: _Morsel(l, t, who.color, l.shares(t)[c.id]!, dayWord(t.day, today, t.day.date), () => openEdit(context, t.id)),
                            ),
                          ),
                        ),
                      const SizedBox(height: 14),
                      if (line != null)
                        _arrive(5, Padding(padding: const EdgeInsets.symmetric(horizontal: 22), child: DiarySlip(line.text, onTap: () => _open(const DiaryPage())))),
                      const SizedBox(height: 14),
                      _arrive(6, ToyButton(c.id == Cat.savings ? 'Save' : 'Feed', wide: false, onTap: widget.onFeed)),
                      SizedBox(height: pad.bottom + 18),
                    ],
                  ),
                  Positioned.fromRect(rect: home, child: creature()),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _poke() {
    Feel.creature(widget.actor.sprite);
    Feel.play('bubble');
    widget.actor.play(widget.actor.clip == 'poke' ? 'happy' : 'poke');
  }
}

/// The soft World with a glow of the creature's colour behind it.
class _Veil extends CustomPainter {
  _Veil(this.soft, this.color, this.t);

  final ui.Image? soft;
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size, k = Curves.easeOut.transform(t);
    if (soft case final i?) {
      canvas.drawImageRect(
        i,
        Offset.zero & Size(i.width.toDouble(), i.height.toDouble()),
        // Leans back a little as the creature comes forward.
        Rect.fromCenter(center: all.center, width: size.width * (1 + .06 * k), height: size.height * (1 + .06 * k)),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, k),
      );
    }
    final at = Offset(size.width / 2, size.height * .30);
    canvas
      ..drawRect(all, Paint()..color = Color.fromRGBO(255, 252, 246, .56 * k))
      ..drawRect(
        all,
        Paint()
          ..shader = ui.Gradient.radial(at, size.width * .85, [
            Color.lerp(color, Tint.paper, .35)!.withValues(alpha: .62 * k),
            Color.lerp(color, Tint.paper, .6)!.withValues(alpha: .26 * k),
            Tint.paper.withValues(alpha: 0),
          ], const [0, .5, 1]),
      );
  }

  @override
  bool shouldRepaint(_Veil old) => old.t != t || old.soft != soft || old.color != color;
}

/// A clay ring that fills with what was eaten from the plan.
class _PlanRing extends CustomPainter {
  _PlanRing(this.color, this.share, this.t, this.sweep);

  final Color color;

  /// Null without a plan.
  final double? share;
  final double t, sweep;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final w = size.width * .075, r = size.width / 2 - w, c = size.center(Offset.zero);
    final box = Rect.fromCircle(center: c, radius: r);
    final over = (share ?? 0) > 1, ink = over ? Tint.laterite : color;
    Paint line(double width, Color col) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = col.withValues(alpha: col.a * t);
    // The groove, darker on the side away from the light.
    canvas
      ..drawCircle(c, r, line(w, const Color(0xE6FFFFFF)))
      ..drawArc(box.shift(const Offset(-1.5, -1.5)), math.pi * .85, math.pi * .8, false, line(w * .22, const Color(0x1F6B4A2B)))
      ..drawArc(box.shift(const Offset(1, 1)), -math.pi * .15, math.pi * .8, false, line(w * .18, const Color(0xB3FFFFFF)));
    final part = math.min(1.0, share ?? 0) * sweep;
    if (part <= .004) return;
    final a = part * math.pi * 2;
    canvas
      ..drawArc(box.shift(const Offset(2, 5)), -math.pi / 2, a, false, line(w * .92, Color.lerp(ink, const Color(0xFF3A2418), .4)!.withValues(alpha: .18)))
      ..drawArc(box, -math.pi / 2, a, false, line(w * .92, Color.lerp(ink, const Color(0xFF3A2418), .20)!))
      ..drawArc(box.shift(Offset(-w * .06, -w * .09)), -math.pi / 2, a, false, line(w * .70, ink))
      ..drawArc(box.shift(Offset(-w * .13, -w * .20)), -math.pi / 2, a, false, line(w * .16, Color.lerp(ink, Tint.paper, .62)!));
  }

  @override
  bool shouldRepaint(_PlanRing old) => old.t != t || old.sweep != sweep || old.share != share || old.color != color;
}

/// The amount, and what is left of the plan in words.
class _Meal extends StatelessWidget {
  const _Meal(this.c, this.spent);

  final Category c;
  final int spent;

  @override
  Widget build(BuildContext context) {
    final left = c.planPaise - spent;
    final (word, color) = c.planPaise <= 0
        ? ('this month', Tint.inkSoft)
        : left >= 0
        ? ('${Money.format(left)} left of ${Money.format(c.planPaise)}', Tint.ink)
        : ('${Money.format(-left)} over ${Money.format(c.planPaise)}', const Color(0xFFA63F2A));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(Money.format(spent), style: Type.display(42)),
            Text(word, style: Type.body(16, weight: 700, color: color)),
          ],
        ),
      ),
    );
  }
}

/// One of the last three payments.
class _Morsel extends StatelessWidget {
  const _Morsel(this.l, this.t, this.color, this.share, this.when, this.onTap);

  final Ledger l;
  final Tx t;
  final Color color;
  final int share;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = l.merchantName(t), title = name.isEmpty ? (t.note.isEmpty ? when : t.note) : name;
    final amount = '${share < 0 ? '+' : ''}${Money.format(share.abs())}';
    return Press(
      label: '$title, $amount, $when',
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: CustomPaint(
          painter: BubblePainter(color),
          child: Container(
            constraints: BoxConstraints(minHeight: 46, maxWidth: MediaQuery.sizeOf(context).width * .78),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(14, weight: 800)),
                      if (title != when) Text(when, maxLines: 1, style: Type.body(12, weight: 600)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(amount, maxLines: 1, style: Type.display(19)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
