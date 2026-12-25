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
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/friends.dart';
import '../../engine/ledger.dart';
import '../timeline/pickers.dart' show dayWord;
import '../timeline/timeline.dart' show critterFor;
import 'boat_view.dart';
import 'lend_sheet.dart';

/// The open water. Every friend who owes something is out there in a boat, and
/// sails home with the coins when it is paid.
class BoatsPage extends ConsumerStatefulWidget {
  const BoatsPage({super.key});

  @override
  ConsumerState<BoatsPage> createState() => _BoatsPageState();
}

/// A boat on its way back.
class _Home {
  _Home(this.friend, this.from, this.start);
  final String friend;
  final Rect from;
  final double start;
  bool landed = false;
}

class _BoatsPageState extends ConsumerState<BoatsPage> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _beat = ValueNotifier(0.0);
  final _lanes = <String, GlobalKey>{};
  final _stack = GlobalKey();
  final _homes = <_Home>[];
  static const _trip = 1.5;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    _beat.value += dt;
    for (final h in _homes) {
      if (!h.landed && _beat.value - h.start > _trip * .8) {
        h.landed = true;
        Feel.thud();
        Feel.play('coin');
      }
    }
    if (_homes.any((h) => _beat.value - h.start > _trip + 1.1)) setState(() => _homes.removeWhere((h) => _beat.value - h.start > _trip + 1.1));
  }

  @override
  void dispose() {
    _ticker.dispose();
    _beat.dispose();
    super.dispose();
  }

  Future<void> _open(Boat b) async {
    final r = await showPaper<_Back>(context, (_) => _BoatSheet(b.friend));
    if (r == null || !mounted) return;
    final store = ref.store, ids = b.ids;
    if (r.letGo) {
      await store.letGo(ids);
      if (mounted) say(context, 'Let go', action: 'Undo', onAction: () => store.letGo(ids, back: true));
      return;
    }
    final all = r.paise == b.left;
    if (all && !calm(context)) {
      final lane = _lanes[b.friend]?.currentContext?.findRenderObject() as RenderBox?, root = _stack.currentContext!.findRenderObject()! as RenderBox;
      if (lane != null) setState(() => _homes.add(_Home(b.friend, lane.localToGlobal(Offset.zero, ancestor: root) & lane.size, _beat.value)));
    } else {
      Feel.play('coin');
    }
    final id = await store.repay(b.friend, ids, r.paise, txId: r.txId);
    // The words wait until the boat has landed and the coins are out.
    if (all && mounted && !calm(context)) await Future<void>.delayed(const Duration(milliseconds: 2100));
    if (mounted) say(context, '${Money.format(r.paise)} came home', action: 'Undo', onAction: () => store.unpay(id, wasHere: r.txId != null));
  }

  Future<void> _new() async {
    final l = ref.read(ledgerProvider).requireValue;
    final id = await showPaper<int>(
      context,
      (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Which bill?', style: Type.display(28)),
          for (final t in l.txs.where((t) => t.type == 'expense' && t.commitmentId == null).take(12))
            Line(
              '${l.merchantName(t).isEmpty ? critterFor(l, t).label : l.merchantName(t)}\n${shortDate(t.day.date)}',
              value: Money.format(t.amountPaise),
              leading: Face(critterFor(l, t), size: 42),
              onTap: () => Navigator.pop(c, t.id),
            ),
        ],
      ),
    );
    if (id != null && mounted) await openLend(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, today = ref.watch(todayProvider), boats = boatsOf(l);
    final size = MediaQuery.sizeOf(context), pad = MediaQuery.paddingOf(context), still = calm(context);
    final total = boats.fold(0, (s, b) => s + b.left);
    final shore = pad.bottom + 128;
    return Scaffold(
      body: Stack(
        key: _stack,
        children: [
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Sea(_beat, still, shore)))),
          // Land on the horizon.
          Positioned(right: -14, top: size.height * .235 - 62, child: const IgnorePointer(child: Opacity(opacity: .55, child: SpriteFrame('isle_palm', width: 96)))),
          Positioned.fill(
            top: pad.top + 172,
            bottom: shore - 24,
            child: boats.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SpriteFrame('isle_palm', width: 210),
                        const SizedBox(height: 8),
                        Text('Everyone is home', style: Type.display(26)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 30),
                    itemCount: boats.length,
                    itemBuilder: (_, i) => _Lane(boats[i], i, _beat, still, gone: _homes.any((h) => h.friend == boats[i].friend), laneKey: _lanes[boats[i].friend] ??= GlobalKey(), when: dayWord(boats[i].since, today, boats[i].since.date), onTap: () => _open(boats[i])),
                  ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: pad.top + 12,
            child: Column(
              children: [
                Row(
                  children: [
                    Dot(Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
                    Expanded(child: Center(child: Semantics(header: true, child: Text("Friends' boats", style: Type.body(17, weight: 800))))),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 4),
                FittedBox(child: RollingAmount(total, style: Type.display(56))),
                Text(boats.isEmpty ? 'at sea' : '${boats.length} at sea', style: Type.body(16, weight: 700)),
              ],
            ),
          ),
          Positioned(left: 0, right: 0, bottom: pad.bottom + 22, child: Center(child: ToyButton('New boat', wide: false, onTap: l.txs.any((t) => t.type == 'expense') ? _new : null))),
          if (_homes.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _beat,
                  builder: (_, _) => Stack(children: [for (final h in _homes) ..._sail(h, size, shore)]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Along a curve to the beach, then the coins hop out.
  List<Widget> _sail(_Home h, Size size, double shore) {
    final age = _beat.value - h.start, t = Curves.easeInOutCubic.transform(clamp01(age / _trip));
    final a = h.from.center, b = Offset(size.width * .5, size.height - shore - 34);
    final bend = Offset(a.dx < size.width / 2 ? size.width * .86 : size.width * .14, lerp(a.dy, b.dy, .55));
    final at = Offset.lerp(Offset.lerp(a, bend, t), Offset.lerp(bend, b, t), t)!;
    final w = h.from.width * lerp(1, 1.12, t), out = clamp01((age - _trip * .8) / .9);
    return [
      Positioned(
        left: at.dx - w / 2,
        top: at.dy - w / 2,
        child: Opacity(
          opacity: 1 - clamp01((age - _trip - .7) / .4),
          child: Transform.rotate(angle: .09 * math.sin(age * 7) * (1 - t) + (bend.dx > a.dx ? .06 : -.06) * math.sin(math.pi * t), child: BoatView(h.friend, width: w)),
        ),
      ),
      if (out > 0 && out < 1)
        for (var i = 0; i < 9; i++)
          () {
            final u = clamp01(out * 1.5 - i * .055), dx = (i - 4) * 26.0;
            if (u <= 0 || u >= 1) return const SizedBox.shrink();
            return Positioned(
              left: b.dx + dx * u - 15,
              top: b.dy + 92 * u - 150 * math.sin(math.pi * u) * (.7 + (i % 3) * .18),
              child: Transform.rotate(angle: u * (i.isEven ? 5 : -4), child: const SpriteFrame('coin', width: 30)),
            );
          }(),
    ];
  }
}

/// One boat on its own strip of water, with a signboard beside it.
class _Lane extends StatelessWidget {
  const _Lane(this.b, this.i, this.beat, this.still, {required this.gone, required this.laneKey, required this.when, required this.onTap});

  final Boat b;
  final int i;
  final ValueNotifier<double> beat;
  final bool still;
  final GlobalKey laneKey;

  /// Already sailing home, so it is drawn there and not here.
  final bool gone;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const w = 138.0;
    final left = i.isEven;
    final boat = AnimatedBuilder(
      animation: beat,
      child: gone ? null : BoatView(b.friend, width: w),
      builder: (_, child) {
        final t = still ? 0.0 : beat.value;
        return Transform.translate(
          offset: Offset(7 * math.sin(t * .4 + i * 1.7), 4 * math.sin(t * 1.3 + i * 2.1)),
          child: Transform.rotate(angle: .045 * math.sin(t * 1.1 + i * 1.3), alignment: const Alignment(0, .6), child: child),
        );
      },
    );
    final board = Flexible(
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 11),
        decoration: BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.circular(22), boxShadow: softShadow),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(b.friend, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(16, weight: 800)),
            FittedBox(fit: BoxFit.scaleDown, child: Text(Money.format(b.left), style: Type.display(26))),
            Text(when, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(13, color: Tint.inkSoft, weight: 700)),
          ],
        ),
      ),
    );
    return Press(
      label: '${b.friend} owes ${Money.format(b.left)}, since $when',
      depth: .03,
      onTap: onTap,
      child: SizedBox(
        height: 142,
        child: Stack(
          children: [
            Positioned.fill(
              child: Row(
                mainAxisAlignment: left ? MainAxisAlignment.start : MainAxisAlignment.end,
                children: left
                    ? [SizedBox(key: laneKey, width: w, height: w, child: boat), const SizedBox(width: 6), board, const SizedBox(width: 20)]
                    : [const SizedBox(width: 20), board, const SizedBox(width: 6), SizedBox(key: laneKey, width: w, height: w, child: boat)],
              ),
            ),
            // The near water hides the bottom of the hull.
            Positioned(left: left ? -4 : null, right: left ? null : -4, bottom: 4, child: IgnorePointer(child: CustomPaint(size: const Size(w + 12, 30), painter: _Foam(beat, still, i)))),
          ],
        ),
      ),
    );
  }
}

class _Foam extends CustomPainter {
  _Foam(this.beat, this.still, this.seed) : super(repaint: beat);

  final ValueNotifier<double> beat;
  final bool still;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : beat.value;
    for (final (k, a) in const [(0.0, .85), (9.0, .5)]) {
      final p = Path();
      for (var x = 0.0; x <= size.width; x += 5) {
        final y = 5 + k + 2.4 * math.sin(x * .10 + t * 1.6 + seed + k);
        x == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3 - k * .12
          ..shader = ui.Gradient.linear(Offset.zero, Offset(size.width, 0), [const Color(0x00FFFFFF), Color.fromRGBO(255, 255, 255, a), Color.fromRGBO(255, 255, 255, a), const Color(0x00FFFFFF)], const [0, .25, .75, 1]),
      );
    }
  }

  @override
  bool shouldRepaint(_Foam old) => false;
}

/// Morning light, water that deepens towards you, and a beach.
class _Sea extends CustomPainter {
  _Sea(this.beat, this.still, this.shore) : super(repaint: beat);

  final ValueNotifier<double> beat;
  final bool still;
  final double shore;

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : beat.value, all = Offset.zero & size, line = size.height * .235;
    canvas
      ..drawRect(all, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, line), const [Color(0xFFCDE9FF), Color(0xFFFFF1DC)]))
      ..drawRect(Rect.fromLTRB(0, line, size.width, size.height), Paint()..shader = ui.Gradient.linear(Offset(0, line), Offset(0, size.height), const [Color(0xFFC9F0EA), Color(0xFF7FDACF), Color(0xFF35B9AF)], const [0, .35, 1]))
      // The sun's path on the water.
      ..drawRect(Rect.fromLTRB(0, line, size.width, size.height * .7), Paint()..shader = ui.Gradient.radial(Offset(size.width * .28, line), size.width * .6, const [Color(0x99FFF6D8), Color(0x00FFF6D8)]));
    final glint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;
    for (var i = 0; i < 26; i++) {
      final v = (i * .618) % 1, y = line + 14 + (size.height - line - shore) * v;
      final x = ((i * .377 + t * .006 * (1 + v)) % 1.1 - .05) * size.width, w = lerp(10, 34, v);
      canvas.drawLine(Offset(x, y), Offset(x + w, y), glint..color = Color.fromRGBO(255, 255, 255, .20 + .22 * (.5 + .5 * math.sin(t * 1.4 + i * 2.3))));
    }
    // Foam running up the sand and back.
    final top = size.height - shore, run = 7 * math.sin(t * .8);
    Path beach(double lift) {
      final p = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + 8; x += 8) {
        p.lineTo(x, top + lift + 24 * math.pow((x / size.width - .5) * 1.5, 2) + 3 * math.sin(x * .03 + t * .6));
      }
      return p
        ..lineTo(size.width, size.height)
        ..close();
    }

    canvas
      ..drawPath(beach(-12 + run), Paint()..color = const Color(0x80FFFFFF))
      ..drawPath(beach(-4 + run * .5), Paint()..color = const Color(0xFFEBD3A2))
      ..drawPath(beach(8), Paint()..shader = ui.Gradient.linear(Offset(0, top), Offset(0, size.height), const [Color(0xFFFBE8BF), Color(0xFFF3D79C)]));
  }

  @override
  bool shouldRepaint(_Sea old) => old.shore != shore;
}

class _Back {
  const _Back(this.paise, {this.txId, this.letGo = false});
  final int paise;
  final int? txId;
  final bool letGo;
}

/// What is on one boat, and the ways it can come home.
class _BoatSheet extends ConsumerStatefulWidget {
  const _BoatSheet(this.friend);

  final String friend;

  @override
  ConsumerState<_BoatSheet> createState() => _BoatSheetState();
}

class _BoatSheetState extends ConsumerState<_BoatSheet> {
  final _part = TextEditingController();
  bool _some = false;

  @override
  void dispose() {
    _part.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, today = ref.watch(todayProvider);
    final b = boatsOf(l).where((b) => b.friend == widget.friend).firstOrNull;
    if (b == null) return const SizedBox(height: 40);
    final came = arrivedFor(l, b, today), typed = parsePaise(_part.text) ?? 0, over = typed > b.left;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            BoatView(b.friend, width: 84),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.friend, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(17, weight: 800)),
                  FittedBox(child: Text(Money.format(b.left), style: Type.display(40))),
                ],
              ),
            ),
          ],
        ),
        for (final s in b.shares)
          Line(
            '${l.merchantName(s.tx).isEmpty ? critterFor(l, s.tx).label : l.merchantName(s.tx)}\n${shortDate(s.tx.day.date)}',
            value: Money.format(s.left),
            leading: Face(critterFor(l, s.tx), size: 42),
          ),
        if (came != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
            decoration: BoxDecoration(color: const Color(0xFFE3F6F3), borderRadius: BorderRadius.circular(22)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.merchantName(came).isEmpty ? 'Money came in' : l.merchantName(came), maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(15, weight: 800)),
                      Text('${Money.format(came.amountPaise)}, ${dayWord(came.day, today, came.day.date)}', style: Type.body(13, weight: 600)),
                    ],
                  ),
                ),
                Pebble('This is it', on: true, onTap: () => Navigator.pop(context, _Back(b.left, txId: came.id))),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        if (_some) ...[
          Field('Amount', controller: _part, number: true, prefix: '₹ ', error: over ? 'More than is owed' : null, onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          ToyButton('Came back', onTap: typed == 0 || over ? null : () => Navigator.pop(context, _Back(typed))),
        ] else ...[
          ToyButton('All came back', onTap: () => Navigator.pop(context, _Back(b.left))),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: SoftButton('Only a part', onTap: () => setState(() => _some = true))),
              Expanded(child: SoftButton('Let it go', onTap: () => Navigator.pop(context, const _Back(0, letGo: true)))),
            ],
          ),
        ],
      ],
    );
  }
}
