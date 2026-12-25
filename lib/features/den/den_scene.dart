import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../core/treats.dart';
import '../../creatures/atlas.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/diary.dart';
import '../../engine/insights.dart';
import '../../engine/keepsakes.dart';
import '../../engine/ledger.dart';
import '../../engine/quiz.dart';
import '../diary/diary_page.dart';
import '../games/bills.dart';
import '../games/merge_page.dart';
import '../games/slash_page.dart';
import '../map/map_page.dart' show geoProvider;
import '../shell/nav_bar.dart' show NavBar;
import '../timeline/edit.dart' show openEdit;
import 'creature_page.dart';
import 'quiz_page.dart';

/// The toy cupboard: creatures on shelves, today's quiz and two games.
class DenScene extends ConsumerWidget {
  const DenScene({super.key, required this.size});

  final Size size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger, today = ref.watch(todayProvider);
    final pad = MediaQuery.paddingOf(context);
    final week = lastWeek(l, today);
    final nights = streak(l), memory = memoryOf(l, today);
    final quiz = quizLeft(l, today), played = l.quiz.any((q) => q.day == today);
    final cats = [for (final c in l.categories) if (c.adopted) c]
      ..sort((a, b) {
        final x = xpOf(l, b.id).compareTo(xpOf(l, a.id));
        return x != 0 ? x : a.sort.compareTo(b.sort);
      });
    final geo = ref.watch(geoProvider).value;
    final stamps = geo == null ? const <({String name, int day})>[] : stampsOf(l, geo);
    final each = size.width < 350 ? 2 : 3;
    void go(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

    return ListView(
      padding: EdgeInsets.fromLTRB(16, pad.top + 14, 16, pad.bottom + NavBar.height + 70),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: Padding(padding: const EdgeInsets.only(left: 6), child: Text('Den', style: Type.display(38)))),
            if (nights > 0)
              Semantics(
                label: '$nights ${nights == 1 ? 'night' : 'nights'} tucked in',
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
                  decoration: BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.circular(22), boxShadow: softShadow),
                  child: Row(
                    children: [
                      const Icon(Icons.nightlight_round, size: 20, color: Color(0xFF8A7BD1)),
                      const SizedBox(width: 6),
                      Text(nights == 1 ? '1 night' : '$nights nights', style: Type.body(16, weight: 700)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 132,
          child: Row(
            children: [
              _Toy('Quiz', played && quiz.isEmpty ? 'Done today' : null, const Color(0xFFE6DCFB), const Face(Critter.egg, size: 76), quiz.isEmpty ? null : () => go(const QuizPage())),
              _Toy('Merge', _best(l, 'merge'), const Color(0xFFD3F0E4), const CustomPaint(size: Size(64, 72), painter: JarIcon()), () => go(const MergePage())),
              _Toy('Bill Slash', _best(l, 'slash'), const Color(0xFFFFE0CC), const CustomPaint(size: Size(60, 70), painter: BillIcon()), () => go(const SlashPage())),
            ],
          ),
        ),
        if (week != null) ...[const SizedBox(height: 14), DiarySlip(diaryPage(l, week).first.text, onTap: () => go(const DiaryPage()))],
        if (memory != null) ...[const SizedBox(height: 16), _Memory(memory.when, memory.tx, l, () => openEdit(context, memory.tx.id))],
        const SizedBox(height: 6),
        for (var i = 0; i < cats.length; i += each) _Shelf(cats.sublist(i, math.min(i + each, cats.length)), each, l, (c) => go(CreaturePage(c.id))),
        if (stamps.isNotEmpty) ...[
          const SizedBox(height: 22),
          Padding(padding: const EdgeInsets.only(left: 6), child: Text('Stamps', style: Type.display(26))),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 12, children: [for (final (i, s) in stamps.indexed) _Stamp(s.name, i)]),
        ],
      ],
    );
  }

  static String? _best(Ledger l, String game) => switch (l.intSetting('best:$game', 0)) { 0 => null, final n => 'Best $n' };
}

class _Toy extends StatelessWidget {
  const _Toy(this.name, this.note, this.color, this.picture, this.onTap);

  final String name;
  final String? note;
  final Color color;
  final Widget picture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Press(
        label: [name, ?note].join(', '),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(color, Tint.paper, .6)!, color]),
            borderRadius: BorderRadius.circular(28),
            boxShadow: softShadow,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                Opacity(opacity: onTap == null ? .55 : 1, child: SizedBox(height: 76, child: Center(child: picture))),
                Text(name, style: Type.display(18)),
                Text(note ?? ' ', style: Type.body(12.5, color: Tint.inkSoft, weight: 700)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A wooden plank with its creatures standing on it.
class _Shelf extends StatelessWidget {
  const _Shelf(this.cats, this.each, this.l, this.onTap);

  final List<Category> cats;
  final int each;
  final Ledger l;
  final ValueChanged<Category> onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth / each, box = math.min(w * 1.18, 190.0);
      final lines = MediaQuery.textScalerOf(context).scale(17) * 1.5;
      return SizedBox(
        height: box * .84 + 30 + lines,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(left: 0, right: 0, top: box * .80, height: 22, child: const CustomPaint(painter: _Plank())),
            for (final (i, cat) in cats.indexed)
              Positioned(
                left: w * i,
                width: w,
                top: 0,
                bottom: 0,
                child: Press(
                  label: '${cat.creatureName}, ${cat.name}, ${stageName(stageOf(xpOf(l, cat.id)))}',
                  onTap: () => onTap(cat),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(left: (w - box) / 2, top: 0, width: box, height: box, child: CustomPaint(painter: _Still(Critter.of(cat), hatOf(l, cat.creatureId), stageOf(xpOf(l, cat.id))))),
                      Positioned(
                        left: 2,
                        right: 2,
                        top: box * .80 + 26,
                        child: FittedBox(fit: BoxFit.scaleDown, child: Text(cat.creatureName, style: Type.body(17, weight: 700))),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

String stageName(Growth g) => switch (g) { Growth.baby => 'Baby', Growth.grown => 'Grown', Growth.legendary => 'Legendary' };

/// One quiet pose, so a full cupboard costs nothing.
class _Still extends CustomPainter {
  _Still(this.who, this.hat, this.stage) : super(repaint: AtlasStore.instance);

  final Critter who;
  final String? hat;
  final Growth stage;

  @override
  void paint(Canvas canvas, Size size) {
    final info = AtlasStore.instance.sprites[who.sprite], clip = info?.clips['idle'];
    if (info == null || clip == null) return;
    final k = switch (stage) { Growth.baby => .86, Growth.grown => 1.0, Growth.legendary => 1.06 };
    final ground = size.height * info.ground;
    paintContact(canvas, Offset(size.width / 2, ground), info.foot * size.width * k, who.color, 1);
    canvas
      ..translate(size.width / 2, ground)
      ..scale(k)
      ..translate(-size.width / 2, -ground);
    paintFrame(canvas, size, clip, 0, 1, tint: who.tint);
    if (hat != null) paintHat(canvas, size, who.sprite, hat!);
  }

  @override
  bool shouldRepaint(_Still old) => old.who != who || old.hat != hat || old.stage != stage;
}

class _Plank extends CustomPainter {
  const _Plank();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(5, 10)), const Radius.circular(10)), Paint()..color = const Color(0x33704A26)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
    canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(9)), Paint()..color = const Color(0xFFB9824C));
    final top = Rect.fromLTWH(0, 0, size.width, size.height * .58);
    canvas.drawRRect(RRect.fromRectAndRadius(top, const Radius.circular(9)), Paint()..shader = const LinearGradient(colors: [Color(0xFFF3CF9C), Color(0xFFDDAA6C)]).createShader(top));
    final grain = Paint()..color = const Color(0x22704A26)..strokeWidth = 1.4..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final x = size.width * (.07 + i * .19);
      canvas.drawLine(Offset(x, 4 + (i % 3) * 2.4), Offset(x + size.width * .10, 4.6 + (i % 3) * 2.4), grain);
    }
  }

  @override
  bool shouldRepaint(_Plank old) => false;
}

/// A photo from this date, pinned at a slight angle.
class _Memory extends StatelessWidget {
  const _Memory(this.when, this.tx, this.l, this.onTap);

  final String when;
  final Tx tx;
  final Ledger l;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = l.category(tx.categoryId);
    return Center(
      child: Transform.rotate(
        angle: -.018,
        child: Press(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 20, 12),
            decoration: BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.circular(14), boxShadow: softShadow),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFCFE9FF), Color(0xFFFFEFD2)])),
                  child: Face(c == null ? Critter.egg : Critter.of(c), size: 70),
                ),
                const SizedBox(width: 14),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(when, style: Type.body(14, color: Tint.inkSoft, weight: 700)),
                      Text(l.merchantName(tx), maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.display(21)),
                      Text(Money.format(tx.amountPaise), style: Type.body(16, weight: 700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A postmark for a place, never for an amount.
class _Stamp extends StatelessWidget {
  const _Stamp(this.name, this.i);

  final String name;
  final int i;

  static const _inks = [Color(0xFFB5472F), Color(0xFF0F7F79), Color(0xFF5E4FB0), Color(0xFF96650A), Color(0xFF2F6FA8)];

  @override
  Widget build(BuildContext context) {
    final ink = _inks[i % _inks.length];
    return Semantics(
      label: '$name stamp',
      excludeSemantics: true,
      child: Transform.rotate(
        angle: const [-.06, .04, -.02, .07][i % 4],
        child: CustomPaint(
          painter: _Perforated(ink),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.place_rounded, color: ink, size: 26),
                Text(name, style: Type.display(16, color: ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Perforated extends CustomPainter {
  const _Perforated(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    var p = Path()..addRect(Offset.zero & size);
    final holes = Path();
    void row(Offset a, Offset b) {
      final n = ((b - a).distance / 9).round();
      for (var i = 0; i <= n; i++) {
        holes.addOval(Rect.fromCircle(center: Offset.lerp(a, b, i / n)!, radius: 2.7));
      }
    }

    row(Offset.zero, Offset(size.width, 0));
    row(Offset(0, size.height), Offset(size.width, size.height));
    row(Offset.zero, Offset(0, size.height));
    row(Offset(size.width, 0), Offset(size.width, size.height));
    p = Path.combine(PathOperation.difference, p, holes);
    canvas
      ..drawRect((Offset.zero & size).shift(const Offset(3, 5)), Paint()..color = const Color(0x26705030)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
      ..drawPath(p, Paint()..color = const Color(0xFFFFFCF3))
      ..drawRRect(
        RRect.fromRectAndRadius((Offset.zero & size).deflate(6.5), const Radius.circular(3)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = ink.withValues(alpha: .55),
      );
  }

  @override
  bool shouldRepaint(_Perforated old) => old.ink != ink;
}
