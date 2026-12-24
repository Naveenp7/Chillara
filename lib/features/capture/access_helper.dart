import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/capture.dart';
import '../../creatures/critter.dart';

/// Walks past Android's "restricted setting" wall for apps that did not come
/// from a store. [sms] needs the same walk with a different last switch.
class AccessHelper extends ConsumerStatefulWidget {
  const AccessHelper({super.key, this.sms = false});

  final bool sms;

  @override
  ConsumerState<AccessHelper> createState() => _AccessHelperState();
}

class _AccessHelperState extends ConsumerState<AccessHelper> with SingleTickerProviderStateMixin {
  late final _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();
  int _step = 0;
  bool _cheered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calm(context)) {
      _loop.stop();
      _loop.value = .7;
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    switch (_step) {
      case 0:
        widget.sms ? await Capture.ask(const ['RECEIVE_SMS']) : await Capture.open('listener');
      case 1:
        await Capture.open('app');
      default:
        widget.sms ? await Capture.open('app') : await Capture.open('listener');
    }
    await ref.read(captureProvider.notifier).refresh();
    if (mounted) setState(() => _step = math.min(2, _step + 1));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(captureProvider).value;
    final done = s != null && (widget.sms ? s.sms : s.listener);
    if (done) {
      if (!_cheered) {
        _cheered = true;
        Feel.creature('chillu');
      }
      return PaperPage(
        title: 'It works!',
        footer: ToyButton('Done', onTap: () => Navigator.pop(context, true)),
        children: const [SizedBox(height: 90), Center(child: Face(Critter.income, size: 220))],
      );
    }
    const titles = ['Try the switch', 'Allow restricted settings', 'Switch it on'];
    return PaperPage(
      title: titles[_step],
      footer: ToyButton(_step == 1 ? 'Open App info' : 'Open settings', onTap: _go),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 3; i++)
              Press(
                label: 'Step ${i + 1}',
                selected: i == _step,
                onTap: () => setState(() => _step = i),
                child: Container(
                  width: 44,
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: i == _step ? Tint.gold : Tint.paper, shape: BoxShape.circle, boxShadow: softShadow),
                  child: i < _step ? const Icon(Icons.check_rounded, color: Tint.backwater) : Text('${i + 1}', textScaler: TextScaler.noScaling, style: Type.display(22)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Center(
          child: Semantics(
            image: true,
            label: const [
              'A phone settings switch being turned on',
              'App info with the three dots in the top corner, then Allow restricted settings',
              'The same switch, now staying on',
            ][_step],
            child: SizedBox(
              width: 250,
              height: 400,
              child: AnimatedBuilder(animation: _loop, builder: (_, _) => CustomPaint(painter: _Phone(_step, _loop.value, widget.sms))),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          [
            widget.sms ? 'Allow SMS. A refusal is fine.' : 'Tap Chillara. A refusal is fine.',
            'Three dots, then allow. No dots? Skip this.',
            widget.sms ? 'Permissions, SMS, Allow.' : 'Now it stays on.',
          ][_step],
          textAlign: TextAlign.center,
          style: Type.body(16, color: Tint.inkSoft),
        ),
      ],
    );
  }
}

/// A small drawn phone with a finger showing where to tap.
class _Phone extends CustomPainter {
  _Phone(this.step, this.t, this.sms);
  final int step;
  final double t;
  final bool sms;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    final body = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(38));
    canvas.drawRRect(body.shift(const Offset(5, 10)), p..color = const Color(0x2E6B4A2B)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    p.maskFilter = null;
    canvas.drawRRect(body, p..color = const Color(0xFF2B3646));
    canvas.drawRRect(body.deflate(8), p..color = const Color(0xFFF3F6F9));

    void text(String s, Offset at, double fs, {Color color = Tint.ink, double weight = 700}) {
      TextPainter(text: TextSpan(text: s, style: Type.body(fs, color: color, weight: weight)), textDirection: TextDirection.ltr)
        ..layout(maxWidth: 200)
        ..paint(canvas, at);
    }

    void bar(double y, double w) => canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(28, y, w, 10), const Radius.circular(5)), p..color = const Color(0xFFD9E0E8));
    void row(double y, String s, double on) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(20, y, size.width - 40, 56), const Radius.circular(18)), p..color = Tint.paper);
      canvas.drawCircle(Offset(46, y + 28), 14, p..color = Tint.gold);
      text(s, Offset(70, y + 18), 14);
      final track = Rect.fromLTWH(size.width - 72, y + 16, 42, 24);
      canvas.drawRRect(RRect.fromRectAndRadius(track, const Radius.circular(12)), p..color = Color.lerp(const Color(0xFFCBD4DD), Tint.backwater, on)!);
      canvas.drawCircle(Offset(lerp(track.left + 12, track.right - 12, on), track.center.dy), 9, p..color = Tint.paper);
    }

    final press = math.sin(clamp01((t - .35) / .2) * math.pi);
    final after = Curves.easeOut.transform(clamp01((t - .46) / .1));
    Offset finger;
    if (step == 1) {
      text('App info', const Offset(28, 40), 20, weight: 800);
      canvas.drawCircle(Offset(size.width / 2, 128), 34, p..color = Tint.gold);
      text('Chillara', Offset(size.width / 2 - 30, 172), 15);
      for (final (y, w) in const [(226.0, 130.0), (262.0, 170.0), (298.0, 110.0), (334.0, 150.0)]) {
        bar(y, w);
      }
      final dots = Offset(size.width - 34, 52);
      final glow = .5 + .5 * math.sin(t * math.pi * 4);
      canvas.drawCircle(dots, 19 + 4 * glow, p..color = Tint.gold.withValues(alpha: .35));
      for (var i = -1; i < 2; i++) {
        canvas.drawCircle(dots + Offset(0, i * 7), 2.6, p..color = Tint.ink);
      }
      if (after > 0) {
        final m = RRect.fromRectAndRadius(Rect.fromLTWH(size.width - 24 - 196 * after, 78, 196 * after, 50), const Radius.circular(14));
        canvas.drawRRect(m.shift(const Offset(2, 5)), p..color = const Color(0x24000000));
        canvas.drawRRect(m, p..color = Tint.paper);
        if (after > .9) text('Allow restricted settings', Offset(size.width - 208, 94), 13.5);
      }
      finger = t < .62 ? dots : Offset.lerp(dots, Offset(size.width - 110, 104), Curves.easeInOut.transform(clamp01((t - .62) / .2)))!;
    } else {
      text(sms ? 'SMS' : 'Notification access', const Offset(28, 40), 18, weight: 800);
      bar(86, 150);
      // The first try flips back; the last one stays.
      final on = step == 0 ? math.sin(clamp01((t - .46) / .35) * math.pi) : after;
      row(116, 'Chillara', on);
      for (final y in const [196.0, 232.0, 268.0, 304.0]) {
        bar(y, 120 + (y % 50));
      }
      if (step == 0 && t > .62) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(30, 300, size.width - 60, 56), const Radius.circular(18)), p..color = Tint.ink);
        text('Restricted setting', const Offset(60, 318), 14.5, color: Tint.paper);
      }
      finger = Offset(size.width - 48, 146);
    }
    final from = Offset(size.width * .55, size.height - 60);
    final at = t < .3 ? Offset.lerp(from, finger, Curves.easeInOut.transform(t / .3))! : finger;
    canvas.drawCircle(at + const Offset(3, 6), 17, p..color = const Color(0x22000000));
    canvas.drawCircle(at, 17 - press * 4, p..color = Tint.laterite.withValues(alpha: .82));
    canvas.drawCircle(at - const Offset(5, 6), 4, p..color = const Color(0x66FFFFFF));
  }

  @override
  bool shouldRepaint(_Phone old) => old.t != t || old.step != step;
}
