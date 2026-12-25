import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/day.dart';
import '../../engine/diary.dart';
import '../../engine/ledger.dart';

const _page = Color(0xFFFFFAEE), _cover = Color(0xFF7C5CC4);

/// A torn strip of the diary with one line on it.
class DiarySlip extends StatelessWidget {
  const DiarySlip(this.text, {super.key, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Press(
    label: 'Diary. $text',
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.fromLTRB(8, 6, 18, 6),
      decoration: BoxDecoration(color: _page, borderRadius: BorderRadius.circular(20), boxShadow: softShadow),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SpriteFrame('diary', width: 56),
          const SizedBox(width: 8),
          Flexible(child: Text(text, style: Type.display(17).copyWith(height: 1.2))),
        ],
      ),
    ),
  );
}

/// The diary: one page a week, written by the creatures from real payments.
class DiaryPage extends ConsumerStatefulWidget {
  const DiaryPage({super.key});

  @override
  ConsumerState<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends ConsumerState<DiaryPage> {
  // The newest week is the last page, like in a real book.
  PageController? _pages;
  int _at = 0;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  void _turn(int by) => calm(context)
      ? _pages!.jumpToPage(_at + by)
      : _pages!.animateToPage(_at + by, duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, weeks = diaryWeeks(l, ref.watch(todayProvider)).reversed.toList();
    final pad = MediaQuery.paddingOf(context);
    if (weeks.isNotEmpty && _pages == null) _pages = PageController(initialPage: _at = weeks.length - 1);
    return Scaffold(
      body: SkyBack(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, pad.top + 12, 16, pad.bottom + 16),
          child: Column(
            children: [
              Row(
                children: [
                  Dot(Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
                  const SizedBox(width: 14),
                  Expanded(child: Semantics(header: true, child: Text('Diary', style: Type.display(30)))),
                  if (weeks.length > 1) ...[
                    Dot(Icons.chevron_left_rounded, label: 'Earlier week', onTap: _at > 0 ? () => _turn(-1) : null),
                    const SizedBox(width: 10),
                    Dot(Icons.chevron_right_rounded, label: 'Later week', onTap: _at < weeks.length - 1 ? () => _turn(1) : null),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: weeks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SpriteFrame('diary', width: 190),
                            const SizedBox(height: 16),
                            Text('The first page comes on Monday', textAlign: TextAlign.center, style: Type.display(24)),
                          ],
                        ),
                      )
                    : _Book(
                        child: PageView.builder(
                          controller: _pages,
                          itemCount: weeks.length,
                          onPageChanged: (i) {
                            Feel.tick();
                            setState(() => _at = i);
                          },
                          itemBuilder: (_, i) => AnimatedBuilder(
                            animation: _pages!,
                            child: _Week(l, weeks[i]),
                            builder: (context, child) {
                              final now = _pages!.position.hasContentDimensions ? _pages!.page! : _at.toDouble();
                              final d = clamp01(now - i), under = clamp01(i - now);
                              if (calm(context) || (d == 0 && under == 0)) return child!;
                              // The leaving page lifts and turns around the spine on the left.
                              final w = MediaQuery.sizeOf(context).width - 44;
                              return Transform.translate(
                                offset: Offset((now - i) * w, 0),
                                child: d > 0
                                    ? Transform(
                                        alignment: Alignment.centerLeft,
                                        transform: Matrix4.identity()
                                          ..setEntry(3, 2, .0011)
                                          ..rotateY(d * math.pi * .52),
                                        child: Stack(
                                          fit: StackFit.passthrough,
                                          children: [
                                            child!,
                                            Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color.fromRGBO(90, 60, 30, .05 * d), Color.fromRGBO(90, 60, 30, .42 * d)]))))),
                                          ],
                                        ),
                                      )
                                    : Opacity(opacity: 1 - under * .15, child: child),
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cover, page block and stitched spine around the turning pages.
class _Book extends StatelessWidget {
  const _Book({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(6, 9, 10, 12),
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF9478D6), _cover]),
      borderRadius: BorderRadius.circular(26),
      boxShadow: const [BoxShadow(color: Color(0x477C5CC4), blurRadius: 26, offset: Offset(6, 14)), BoxShadow(color: Color(0xFF5E43A2), offset: Offset(0, 5))],
    ),
    child: Container(
      padding: const EdgeInsets.only(right: 5, bottom: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE7DCC2),
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, stops: [0, .985, .99, 1], colors: [Color(0xFFEFE5CD), Color(0xFFEFE5CD), Color(0xFFD9CCAC), Color(0xFFF3EAD6)]),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(15), child: ColoredBox(color: _page, child: child)),
    ),
  );
}

class _Week extends StatelessWidget {
  const _Week(this.l, this.monday);

  final Ledger l;
  final Day monday;

  @override
  Widget build(BuildContext context) {
    final page = diaryPage(l, monday), fed = [for (final x in page) if (x.fed) x], rest = [for (final x in page) if (!x.fed) x];
    return CustomPaint(
      painter: const _Paper(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(26, 18, 18, 24),
        children: [
          Text('${shortDate(monday.date)} – ${shortDate(monday.plus(6).date)}', style: Type.body(15, color: const Color(0xFF6A5A46), weight: 800)),
          const SizedBox(height: 6),
          for (final (i, x) in fed.indexed)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    // Stuck in like a photo, never quite straight.
                    Transform.rotate(
                      angle: const [-.06, .05, -.02, .07][i % 4],
                      child: Container(
                        width: 62,
                        height: 62,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: Color.lerp(Color(x.category.colour), Tint.paper, .78), borderRadius: BorderRadius.circular(14), border: Border.all(color: Tint.paper, width: 3), boxShadow: softShadow),
                        child: Face(Critter.of(x.category), size: 48),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(x.category.creatureName, style: Type.body(13, color: const Color(0xFF6A5A46), weight: 800)),
                          Text(x.text, style: Type.display(18).copyWith(height: 1.2)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (rest.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Resting', style: Type.body(13, color: const Color(0xFF6A5A46), weight: 800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in rest)
                  Tooltip(
                    message: '${x.category.creatureName}: ${x.text}',
                    triggerMode: TooltipTriggerMode.tap,
                    decoration: BoxDecoration(color: Tint.ink, borderRadius: BorderRadius.circular(16)),
                    textStyle: Type.body(14, color: Tint.paper, weight: 700),
                    child: Opacity(opacity: .75, child: SizedBox.square(dimension: 48, child: Face(Critter.of(x.category), size: 46))),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Ruled paper with a red margin and a shadow by the spine.
class _Paper extends CustomPainter {
  const _Paper();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _page);
    final rule = Paint()..color = const Color(0x1F6FA8C8)..strokeWidth = 1.2;
    for (var y = 48.0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    canvas
      ..drawLine(const Offset(16, 0), Offset(16, size.height), Paint()..color = const Color(0x40E8574A)..strokeWidth = 1.4)
      ..drawRect(Rect.fromLTWH(0, 0, 26, size.height), Paint()..shader = const LinearGradient(colors: [Color(0x336B4A2B), Color(0x006B4A2B)]).createShader(Rect.fromLTWH(0, 0, 26, size.height)));
  }

  @override
  bool shouldRepaint(_Paper old) => false;
}
