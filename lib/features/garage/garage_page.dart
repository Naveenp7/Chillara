import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../creatures/creature_view.dart';
import '../../engine/garage.dart';
import '../settings/commitment_page.dart';

/// Where the EMI money goes, one garage per loan.
class GaragePage extends ConsumerStatefulWidget {
  const GaragePage({super.key});

  @override
  ConsumerState<GaragePage> createState() => _GaragePageState();
}

class _GaragePageState extends ConsumerState<GaragePage> {
  int _at = 0;

  void _edit([Commitment? c]) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CommitmentPage(c)));

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final loans = [for (final c in l.commitments) if (c.kind == 'emi' && c.active) c];
    if (loans.isEmpty) {
      return PaperPage(
        title: 'Garage',
        footer: ToyButton('Add an EMI', onTap: _edit),
        children: [
          const SizedBox(height: 30),
          Center(child: SpriteFrame('scooter', width: MediaQuery.sizeOf(context).width * .8)),
          Text('Each EMI paints a part', textAlign: TextAlign.center, style: Type.display(24)),
        ],
      );
    }
    final c = loans[math.min(_at, loans.length - 1)];
    return PaperPage(
      title: 'Garage',
      trailing: Dot(Icons.add_rounded, label: 'Add an EMI', onTap: _edit),
      children: [
        if (loans.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [for (final (i, x) in loans.indexed) Padding(padding: const EdgeInsets.only(right: 8, bottom: 8), child: Pebble(x.name, on: x.id == c.id, onTap: () => setState(() => _at = i)))]),
          ),
        LoanCard(c, key: ValueKey(c.id), onEdit: () => _edit(c)),
      ],
    );
  }
}

class LoanCard extends ConsumerStatefulWidget {
  const LoanCard(this.c, {super.key, required this.onEdit});

  final Commitment c;
  final VoidCallback onEdit;

  @override
  ConsumerState<LoanCard> createState() => _LoanCardState();
}

class _LoanCardState extends ConsumerState<LoanCard> with SingleTickerProviderStateMixin {
  late final _split = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  double _extra = 5;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_split.value == 0) calm(context) ? _split.value = 1 : Future<void>.delayed(const Duration(milliseconds: 450), () => mounted ? _split.forward() : null);
  }

  @override
  void dispose() {
    _split.dispose();
    super.dispose();
  }

  Future<void> _km() async {
    final text = TextEditingController();
    final km = await showPaper<int>(
      context,
      (x) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Field('Odometer now', controller: text, number: true, suffix: 'km', autofocus: true, onDone: (s) => Navigator.pop(x, int.tryParse(s))),
          ToyButton('Save', onTap: () => Navigator.pop(x, int.tryParse(text.text))),
        ],
      ),
    );
    if (km == null || !mounted) return;
    final ok = await ref.store.addOdometer(widget.c.id, km);
    if (!ok && mounted) say(context, 'Less than last time?');
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, today = ref.watch(todayProvider), c = widget.c;
    final v = loanView(l, c, today);
    final w = MediaQuery.sizeOf(context).width;
    final paid = [for (final p in l.payments) if (p.commitmentId == c.id) p]..sort((a, b) => b.dueDay.compareTo(a.dueDay));
    final last = paid.where((p) => p.principalPaise != null).firstOrNull;
    final most = math.max(c.amountPaise, 500000) ~/ 10000;
    final saved = whatIf(v, extraMonthly: _extra.round() * 10000);
    final cost = vehicleCost(l, c, today);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The floor is tinted so unpaid parts show as glass.
        SizedBox(
          height: w * .74,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: CustomPaint(painter: _Floor())),
              Positioned(
                bottom: -w * .026,
                child: Semantics(
                  label: '${c.name}, ${(v.owned * 100).floor()} percent yours',
                  child: AnimatedBuilder(
                    animation: _split,
                    builder: (_, _) => BuildUp(c.model, owned: v.owned * Curves.easeInOut.transform(clamp01(_split.value * 1.2)), width: w * .82),
                  ),
                ),
              ),
              if (last != null) Positioned.fill(child: IgnorePointer(child: AnimatedBuilder(animation: _split, builder: (_, _) => CustomPaint(painter: _Coins(_split.value, last.principalPaise! / math.max(1, last.principalPaise! + (last.interestPaise ?? 0))))))),
              Positioned(
                bottom: 10,
                child: Text('${(v.owned * 100).floor()}% yours', style: Type.display(26)),
              ),
            ],
          ),
        ),
        if (last != null)
          Press(
            label: 'Last EMI: ${Money.format(last.principalPaise!)} into it, ${Money.format(last.interestPaise ?? 0)} interest',
            onTap: () {
              Feel.play('coin');
              _split.forward(from: 0);
            },
            child: Paper(
              child: Row(
                children: [
                  Expanded(child: _Half(c.model == 'item' ? 'Into it' : 'Into the ${c.model}', last.principalPaise!, Tint.backwater)),
                  Expanded(child: _Half('Interest', last.interestPaise ?? 0, Tint.laterite)),
                ],
              ),
            ),
          ),
        Paper(
          child: Column(
            children: [
              if (v.outstanding != null) Line('Balance', value: Money.format(v.outstanding!)),
              if (v.monthsLeft > 0) Line('Months left', value: '${v.monthsLeft}'),
              if (v.hasSplit && v.schedule == null) const Line('Months left', value: 'EMI is below the interest') else if (v.finalDay != null) Line('Last EMI', value: '${shortDate(v.finalDay!.date)} ${v.finalDay!.year}'),
              if (v.interestPaid != null) Line('Interest paid here', value: Money.format(v.interestPaid!)),
              if (v.interestToCome != null) Line('Interest to come', value: Money.format(v.interestToCome!)),
              Line('EMI', value: Money.format(c.amountPaise), onTap: widget.onEdit),
            ],
          ),
        ),
        if (v.schedule != null && v.schedule!.length > 1)
          Paper(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('What if I pay extra?', style: Type.display(22)),
                Slider(
                  value: _extra,
                  max: most.toDouble(),
                  divisions: most,
                  activeColor: Tint.gold,
                  inactiveColor: const Color(0x221F2A37),
                  semanticFormatterCallback: (x) => '${Money.format(x.round() * 10000)} extra a month',
                  onChanged: (x) {
                    if (x != _extra) Feel.tick();
                    setState(() => _extra = x);
                  },
                ),
                Text('+${Money.format(_extra.round() * 10000)} a month', textAlign: TextAlign.center, style: Type.body(16, weight: 800)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _Fact('${saved?.months ?? 0}', 'months sooner')),
                    Expanded(child: _Fact(Money.format(saved?.interest ?? 0), 'interest saved')),
                  ],
                ),
                const SizedBox(height: 6),
                Text('An estimate. Ask your lender about charges.', textAlign: TextAlign.center, style: Type.body(13, color: Tint.inkSoft)),
              ],
            ),
          ),
        if (c.model != 'item') ...[
          Paper(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('True cost', style: Type.display(22)),
                Row(
                  children: [
                    Expanded(child: _Fact(Money.format(cost.perMonth), 'a month')),
                    Expanded(
                      child: Press(
                        label: 'Add odometer reading',
                        onTap: _km,
                        child: cost.perKm == null ? const _Fact('+ km', 'read the meter') : _Fact(Money.format(cost.perKm!), 'per km · update'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                CustomPaint(size: const Size(double.infinity, 26), painter: _Road(cost.parts)),
                for (final (i, e) in cost.parts.entries.indexed)
                  if (e.value > 0) Line(e.key, value: Money.format(e.value), leading: Container(width: 14, height: 14, decoration: BoxDecoration(color: costColours[i], shape: BoxShape.circle))),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

const costColours = [Color(0xFF2F6BE0), Color(0xFFF07A2E), Color(0xFF8A5CD6), Color(0xFF14A8A0), Color(0xFF8B97A6)];

/// A vehicle painted as far as it is owned. Between two parts, the next one fades in.
class BuildUp extends StatelessWidget {
  const BuildUp(this.model, {super.key, required this.owned, required this.width});

  final String model;
  final double owned;
  final double width;

  @override
  Widget build(BuildContext context) {
    final f = clamp01(owned) * 10, k = f.floor();
    return Stack(
      children: [
        SpriteFrame(model, frame: k, width: width),
        if (k < 10 && f > k) Opacity(opacity: f - k, child: SpriteFrame(model, frame: k + 1, width: width)),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.big, this.small);
  final String big, small;

  @override
  Widget build(BuildContext context) => Column(
    children: [FittedBox(child: Text(big, maxLines: 1, style: Type.display(28))), Text(small, textAlign: TextAlign.center, style: Type.body(13, color: Tint.inkSoft))],
  );
}

class _Half extends StatelessWidget {
  const _Half(this.label, this.paise, this.color);
  final String label;
  final int paise;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(14, weight: 700))),
          ],
        ),
        FittedBox(child: Text(Money.format(paise), maxLines: 1, style: Type.display(26))),
      ],
    ),
  );
}

class _Floor extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(0, 6, size.width, size.height - 6), const Radius.circular(34));
    canvas
      ..drawRRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), const [Color(0xFF9DC7DA), Color(0xFFC3DDE6), Color(0xFFA7B9C6)], const [0, .66, .67]))
      ..save()
      ..clipRRect(r);
    // Pegboard wall.
    final dot = Paint()..color = const Color(0x2A2A5468);
    for (var y = 24.0; y < size.height * .62; y += 20) {
      for (var x = 16.0; x < size.width; x += 20) {
        canvas.drawCircle(Offset(x, y), 1.8, dot);
      }
    }
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width / 2, size.height * .83), width: size.width * .84, height: size.height * .16), Paint()..color = const Color(0x26203040));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Floor old) => false;
}

/// One coin splits into two: one drops into the vehicle, one rolls away.
class _Coins extends CustomPainter {
  _Coins(this.t, this.share);
  final double t, share;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final from = Offset(size.width / 2, 34), split = clamp01((t - .15) / .2), fall = clamp01((t - .35) / .5);
    void coin(Offset at, double r, Color c, double a) {
      if (a <= 0) return;
      canvas
        ..drawCircle(at + const Offset(1.5, 3), r, Paint()..color = Color.lerp(c, Tint.ink, .35)!.withValues(alpha: a))
        ..drawCircle(at, r, Paint()..color = c.withValues(alpha: a))
        ..drawCircle(at - Offset(r * .3, r * .3), r * .35, Paint()..color = Tint.paper.withValues(alpha: .5 * a));
    }

    if (split < 1) coin(from, 26, Tint.gold, 1 - split);
    if (split <= 0) return;
    final e = Curves.easeIn.transform(fall), fade = 1 - clamp01((t - .82) / .15);
    // Areas match the amounts.
    coin(Offset.lerp(from + Offset(-30 * split, 0), Offset(size.width * .5, size.height * .58), e)!, 26 * math.sqrt(share), Tint.backwater, split * fade);
    coin(Offset.lerp(from + Offset(30 * split, 0), Offset(size.width + 40, size.height * .75), e)!, 26 * math.sqrt(1 - share), Tint.laterite, split);
  }

  @override
  bool shouldRepaint(_Coins old) => old.t != t || old.share != share;
}

/// Shares of the true cost along one road.
class _Road extends CustomPainter {
  _Road(this.parts);
  final Map<String, int> parts;

  @override
  void paint(Canvas canvas, Size size) {
    final total = parts.values.fold(0, (a, b) => a + math.max(0, b));
    if (total == 0) return;
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(9));
    canvas
      ..save()
      ..clipRRect(r);
    var x = 0.0;
    for (final (i, v) in parts.values.indexed) {
      if (v <= 0) continue;
      final w = size.width * v / total;
      canvas.drawRect(Rect.fromLTWH(x, 0, w - 2, size.height), Paint()..color = costColours[i]);
      x += w;
    }
    for (var d = 10.0; d < size.width; d += 26) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(d, size.height / 2 - 1.5, 13, 3), const Radius.circular(2)), Paint()..color = const Color(0xB3FFFFFF));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Road old) => old.parts != parts;
}
