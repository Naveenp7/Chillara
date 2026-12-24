import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/motion.dart';
import '../../app/tokens.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({super.key, required this.onKey, required this.onClear});

  final ValueChanged<String> onKey;
  final VoidCallback onClear;

  static const _rows = ['123', '456', '789', '.0<'];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final row in _rows)
        Expanded(
          child: Row(
            children: [
              for (final k in row.split(''))
                Expanded(
                  child: _Key(k, onKey: onKey, onHold: k == '<' ? onClear : null),
                ),
            ],
          ),
        ),
    ],
  );
}

class _Key extends StatefulWidget {
  const _Key(this.value, {required this.onKey, this.onHold});

  final String value;
  final ValueChanged<String> onKey;
  final VoidCallback? onHold;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 40),
    reverseDuration: const Duration(milliseconds: 260),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _hit() {
    HapticFeedback.selectionClick();
    widget.onKey(widget.value);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: switch (widget.value) {
      '<' => 'Delete',
      '.' => 'Decimal point',
      final v => v,
    },
    excludeSemantics: true,
    onTap: _hit,
    child: Listener(
      // Counts on finger down, so fast typing never waits for a gesture.
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) {
        _hit();
        _c.forward().then((_) {
          if (mounted) _c.reverse();
        });
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: widget.onHold,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) => CustomPaint(
            painter: _Dimple(_c.value),
            child: Transform.scale(scale: 1 - .12 * _c.value, child: child),
          ),
          child: Center(
            child: widget.value == '<'
                ? const CustomPaint(size: Size(30, 22), painter: _Backspace())
                : Text(
                    widget.value,
                    textScaler: TextScaler.noScaling,
                    style: Type.display(31),
                  ),
          ),
        ),
      ),
    ),
  );
}

class _Dimple extends CustomPainter {
  _Dimple(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    canvas.drawCircle(
      size.center(Offset.zero),
      lerp(20, 32, t),
      Paint()..color = Tint.gold.withValues(alpha: .34 * t),
    );
  }

  @override
  bool shouldRepaint(_Dimple old) => old.t != t;
}

class _Backspace extends CustomPainter {
  const _Backspace();

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height, w = size.width;
    final p = Paint()
      ..color = Tint.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        Path()
          ..moveTo(1.5, h / 2)
          ..lineTo(w * .3, 1.5)
          ..lineTo(w - 4, 1.5)
          ..quadraticBezierTo(w - 1.5, 1.5, w - 1.5, 4)
          ..lineTo(w - 1.5, h - 4)
          ..quadraticBezierTo(w - 1.5, h - 1.5, w - 4, h - 1.5)
          ..lineTo(w * .3, h - 1.5)
          ..close(),
        p,
      )
      ..drawLine(Offset(w * .48, h * .33), Offset(w * .74, h * .67), p)
      ..drawLine(Offset(w * .74, h * .33), Offset(w * .48, h * .67), p);
  }

  @override
  bool shouldRepaint(_Backspace old) => false;
}
