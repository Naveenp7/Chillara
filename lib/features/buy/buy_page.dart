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
import '../../creatures/actor.dart';
import '../../creatures/creature_view.dart';
import '../../engine/buy.dart';
import '../add/number_pad.dart';
import '../settings/settings_page.dart';

/// Type a price and see the days until payday change. It shows; it never says no.
/// Returns the price when it was bought.
class BuyPage extends ConsumerStatefulWidget {
  const BuyPage({super.key, this.price = 0});

  final int price;

  @override
  ConsumerState<BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends ConsumerState<BuyPage> with SingleTickerProviderStateMixin {
  late var _amount = AmountEntry.of(widget.price);
  final _chillu = Actor('chillu', pause: 1.6);
  late final Ticker _ticker = createTicker(_tick)..start();
  final _beat = ValueNotifier(0.0);
  Duration _last = Duration.zero;

  /// One spring for each day, so the change runs along the row.
  var _stacks = <Spring>[];
  final _far = Spring(0, stiffness: 60, damping: .8);
  double _want = 1, _changed = 0;

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    final still = calm(context), age = _beat.value + dt;
    for (final (i, s) in _stacks.indexed) {
      if (age - _changed >= i * .012) s.target = _want;
      still ? s.jump(_want) : s.tick(dt);
    }
    still ? _far.jump(_far.target) : _far.tick(dt);
    _beat.value = age;
  }

  @override
  void initState() {
    super.initState();
    _ticker;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _beat.dispose();
    _chillu.dispose();
    super.dispose();
  }

  void _type(AmountEntry a) {
    setState(() => _amount = a);
    if (!calm(context)) _chillu.play(a.paise == 0 ? 'happy' : 'poke');
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, today = ref.watch(todayProvider), pad = MediaQuery.paddingOf(context);
    final price = _amount.paise, b = buyCheck(l, today, price);
    final known = b.now.known, last = b.days == 0;
    final before = last ? math.max(0, b.freeBefore) : b.before, after = last ? math.max(0, b.freeAfter) : b.after;
    final want = before == 0 ? 0.0 : after / before;
    final n = math.max(1, b.days);
    if (_stacks.length != n) _stacks = [for (var i = 0; i < n; i++) Spring(want, stiffness: 150, damping: .62)];
    if (want != _want) {
      _want = want;
      _changed = _beat.value;
    }
    _far.target = b.goal == null || b.goal!.targetPaise <= 0 ? 0 : math.min(1.0, math.sqrt(price / b.goal!.targetPaise));
    final about = b.now.estimated ? 'About ' : '';

    // Whole rupees, rounded down, like the number in the World.
    String whole(int v) => Money.format(v - v % 100);
    final (big, small) = b.short > 0
        ? (Money.format(b.short), 'more than is free before payday')
        : last
        ? ('$about${whole(after)}', 'left until payday tomorrow')
        : ('$about${whole(after)}', price == 0 ? 'a day, ${b.days} ${b.days == 1 ? 'day' : 'days'} to payday' : 'a day, was ${whole(before)}');
    final dream = b.goal == null || price == 0
        ? null
        : b.savingDays != null
        ? '${b.savingDays} ${b.savingDays == 1 ? 'day' : 'days'} of saving'
        : '${(price * 100 / math.max(1, b.goal!.targetPaise)).ceil()}% of it';

    return Scaffold(
      body: SkyBack(
        child: Padding(
          padding: EdgeInsets.only(top: pad.top + 12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Dot(Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
                    const SizedBox(width: 14),
                    Expanded(child: Semantics(header: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Can I buy this?', style: Type.display(28))))),
                  ],
                ),
              ),
              if (!known)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CreatureView(_chillu, size: 200, shadow: Tint.gold),
                        const SizedBox(height: 12),
                        ToyButton('Set your salary', wide: false, onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsPage()))),
                      ],
                    ),
                  ),
                )
              else ...[
                Expanded(
                  flex: 12,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final w = box.maxWidth, h = box.maxHeight;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (b.goal case final g?)
                            AnimatedBuilder(
                              animation: _beat,
                              // Farther away is smaller, higher and paler.
                              builder: (_, child) => Positioned(
                                right: 8 - 10 * _far.x,
                                top: -h * .04 - h * .03 * _far.x + (calm(context) ? 0 : 3 * math.sin(_beat.value * .9)),
                                child: Transform.scale(scale: 1 - .34 * _far.x, alignment: Alignment.topRight, child: child),
                              ),
                              child: Semantics(
                                label: '${g.name}${dream == null ? '' : ', $dream'}',
                                excludeSemantics: true,
                                child: SizedBox(
                                  width: w * .34,
                                  child: Column(
                                    children: [
                                      SpriteFrame('isle_hut', width: math.min(w * .30, h * .40)),
                                      Transform.translate(
                                        offset: const Offset(0, -10),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                          decoration: BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.circular(16), boxShadow: softShadow),
                                          child: Column(
                                            children: [
                                              Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(12, color: Tint.inkSoft, weight: 700)),
                                              if (dream != null) FittedBox(child: Text(dream, style: Type.body(14, weight: 800))),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            left: 22,
                            top: h * .06,
                            width: w * (b.goal == null ? .85 : .54),
                            height: h * .34,
                            child: Semantics(
                              liveRegion: true,
                              child: MergeSemantics(
                                child: FittedBox(
                                  alignment: Alignment.topLeft,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: w * .56),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(big, maxLines: 1, style: Type.display(b.now.estimated && b.short == 0 ? 34 : 44, color: b.short > 0 ? const Color(0xFFA63F2A) : Tint.ink)),
                                        Text(small, style: Type.body(16, weight: 700)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            top: h * .47,
                            child: Semantics(
                              label: last ? 'Today is the last day' : '$n days to payday',
                              child: RepaintBoundary(child: CustomPaint(painter: _Row(_stacks, _beat, calm(context)))),
                            ),
                          ),
                          Positioned(
                            left: 6,
                            bottom: h * .02,
                            child: ExcludeSemantics(child: CreatureView(_chillu, size: math.min(104, h * .34), shadow: Tint.gold)),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Expanded(
                  flex: 14,
                  child: Container(
                    padding: EdgeInsets.only(bottom: pad.bottom + 14),
                    decoration: const BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.vertical(top: Radius.circular(34)), boxShadow: softShadow),
                    child: Column(
                      children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                  child: Row(
                    children: [
                      const SpriteFrame('tag', width: 58),
                      const SizedBox(width: 6),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(_amount.shown, semanticsLabel: 'Price ${Money.format(price)}', style: Type.display(52, color: price == 0 ? Tint.inkSoft : Tint.ink)),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: NumberPad(onKey: (k) => _type(_amount.press(k)), onClear: () => _type(const AmountEntry())))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: ToyButton(
                    'I bought it',
                    onTap: price == 0
                        ? null
                        : () {
                            Feel.light();
                            Navigator.pop(context, price);
                          },
                  ),
                ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A stack of coins for every day until payday, standing in shallow water.
/// The pale outline is the height before this price.
class _Row extends CustomPainter {
  _Row(this.stacks, this.beat, this.still) : super(repaint: beat);

  final List<Spring> stacks;
  final ValueNotifier<double> beat;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final n = stacks.length, time = still ? 0.0 : beat.value;
    final sea = size.height * .80, high = size.height * .70;
    // Chillu stands on the left; the row uses the rest.
    final x0 = math.min(112.0, size.width * .27), room = size.width - x0 - 18, step = room / n;
    final w = math.min(46.0, step * .74), dip = w * .16;
    // The sea goes on behind the round corners of the sheet.
    final deep = size.height + 40;
    Path wave(double y, double a, double p) {
      final path = Path()..moveTo(0, deep);
      for (var x = 0.0; x <= size.width + 8; x += 8) {
        path.lineTo(x, y + a * math.sin(x * .022 + time * p) + a * .5 * math.sin(x * .05 - time * p * .7));
      }
      return path
        ..lineTo(size.width, deep)
        ..close();
    }

    canvas.drawPath(wave(sea - 5, 3, .8), Paint()..color = const Color(0xFF9FE3DB));
    final side = Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(w, 0), const [Color(0xFFFFD873), Color(0xFFFFB81C), Color(0xFFD98C0B)], const [0, .42, 1]);
    final rim = Paint()..color = const Color(0x40915500)..style = PaintingStyle.stroke..strokeWidth = math.max(.8, w * .045);
    final ghost = Paint()..color = const Color(0x7AFFFFFF);
    for (var i = 0; i < n; i++) {
      final cx = x0 + step * (i + .5), foot = sea + 10 + 2.5 * math.sin(time * 1.1 + i * .5);
      final h = high * stacks[i].x.clamp(0.0, 1.2);
      final full = RRect.fromLTRBR(cx - w / 2, foot - high, cx + w / 2, foot, Radius.circular(w * .3));
      if (stacks[i].x < .985) {
        canvas
          ..drawRRect(full, ghost)
          ..drawRRect(full, Paint()..color = const Color(0x4D5B6776)..style = PaintingStyle.stroke..strokeWidth = 1);
      }
      if (h < 2) continue;
      canvas
        ..save()
        ..translate(cx - w / 2, foot - h)
        ..drawRRect(RRect.fromLTRBAndCorners(0, dip, w, h + 6, bottomLeft: Radius.circular(w * .3), bottomRight: Radius.circular(w * .3)), side);
      for (var y = h - math.max(5.0, w * .22); y > dip * 2; y -= math.max(5.0, w * .22)) {
        canvas.drawArc(Rect.fromLTWH(0, y - dip, w, dip * 2), 0, math.pi, false, rim);
      }
      canvas
        ..drawOval(Rect.fromLTWH(0, 0, w, dip * 2), Paint()..color = const Color(0xFFFFE08A))
        ..drawOval(Rect.fromLTWH(w * .16, dip * .34, w * .68, dip * 1.3), Paint()..color = const Color(0xFFFFC53D))
        ..restore();
    }
    canvas
      ..drawPath(wave(sea + 3, 3.5, 1.1), Paint()..color = const Color(0xB35FCFC4))
      ..drawPath(wave(sea + 16, 4, -.9), Paint()..color = const Color(0x8014A8A0));
  }

  @override
  bool shouldRepaint(_Row old) => true;
}
