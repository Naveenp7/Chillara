import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/money/money.dart';
import 'feel.dart';
import 'motion.dart';
import 'tokens.dart';

ThemeData toyTheme() => ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,
  fontFamily: 'Manrope',
  fontFamilyFallback: const ['NotoMalayalam'],
  colorScheme: ColorScheme.fromSeed(seedColor: Tint.gold, surface: Tint.paper, primary: Tint.ink, onSurface: Tint.ink),
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  scaffoldBackgroundColor: Tint.skyLow,
  textSelectionTheme: TextSelectionThemeData(cursorColor: Tint.laterite, selectionColor: Tint.gold.withValues(alpha: .4), selectionHandleColor: Tint.gold),
);

/// Shrinks a little under the finger, at once.
class Press extends StatefulWidget {
  const Press({super.key, required this.child, required this.onTap, this.label, this.onHold, this.depth = .06, this.selected});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onHold;
  final String? label;
  final double depth;
  final bool? selected;

  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _down = false;
  void _set(bool v) => mounted && widget.onTap != null ? setState(() => _down = v) : null;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    selected: widget.selected,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    onLongPress: widget.onHold,
    child: GestureDetector(excludeFromSemantics: true, 
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onLongPress: widget.onHold,
      onTap: widget.onTap == null
          ? null
          : () {
              Feel.tick();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _down ? 1 - widget.depth : 1,
        duration: Duration(milliseconds: _down ? 40 : 240),
        curve: _down ? Curves.linear : Curves.easeOutBack,
        child: widget.child,
      ),
    ),
  );
}

/// The main button: a thick gold tile that sinks when pressed.
class ToyButton extends StatefulWidget {
  const ToyButton(this.text, {super.key, required this.onTap, this.color = Tint.gold, this.ink = Tint.ink, this.wide = true, this.busy = false});

  final String text;
  final VoidCallback? onTap;
  final Color color;
  final Color ink;
  final bool wide;
  final bool busy;

  @override
  State<ToyButton> createState() => _ToyButtonState();
}

class _ToyButtonState extends State<ToyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null && !widget.busy;
    final face = on ? widget.color : Color.lerp(widget.color, Tint.skyLow, .65)!;
    final side = Color.lerp(face, const Color(0xFF7A3E00), .28)!;
    return Semantics(
      button: true,
      enabled: on,
      label: widget.text,
      excludeSemantics: true,
      onTap: on ? widget.onTap : null,
      child: GestureDetector(excludeFromSemantics: true, 
        behavior: HitTestBehavior.opaque,
        onTapDown: on ? (_) => setState(() => _down = true) : null,
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: on
            ? () {
                Feel.light();
                Feel.play('wood');
                widget.onTap!();
              }
            : null,
        child: SizedBox(
          width: widget.wide ? double.infinity : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 70),
            margin: EdgeInsets.only(top: _down ? 5 : 0, bottom: _down ? 0 : 5),
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
            alignment: widget.wide ? Alignment.center : null,
            decoration: BoxDecoration(
              color: face,
              borderRadius: BorderRadius.circular(27),
              boxShadow: [
                BoxShadow(color: side, offset: Offset(0, _down ? 0 : 5)),
                if (on && !_down) BoxShadow(color: face.withValues(alpha: .35), blurRadius: 18, offset: const Offset(3, 12)),
              ],
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                widget.busy ? 'One moment' : widget.text,
                textAlign: TextAlign.center,
                style: Type.body(17, weight: 800, color: on ? widget.ink : Tint.inkSoft),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quiet second choice.
class SoftButton extends StatelessWidget {
  const SoftButton(this.text, {super.key, required this.onTap, this.color = Tint.inkSoft});

  final String text;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    label: text,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Text(text, textAlign: TextAlign.center, style: Type.body(16, weight: 700, color: color)),
    ),
  );
}

/// Round white icon button.
class Dot extends StatelessWidget {
  const Dot(this.icon, {super.key, required this.label, required this.onTap, this.size = 48, this.color = Tint.paper, this.ink = Tint.ink});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) => Press(
    label: label,
    onTap: onTap,
    depth: .1,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: softShadow),
      child: Icon(icon, size: size * .48, color: onTap == null ? Tint.inkSoft : ink),
    ),
  );
}

const softShadow = [
  BoxShadow(color: Color(0x1F6B4A2B), blurRadius: 16, offset: Offset(3, 7)),
  BoxShadow(color: Color(0x0F385070), blurRadius: 2, offset: Offset(1, 1)),
];

/// A choice that looks like a pebble.
class Pebble extends StatelessWidget {
  const Pebble(this.text, {super.key, required this.on, required this.onTap, this.color = Tint.gold, this.center = false});

  final String text;

  /// Fills the space it is given, text in the middle.
  final bool center;
  final bool on;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    label: text,
    selected: on,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      alignment: center ? Alignment.center : null,
      constraints: center ? null : const BoxConstraints(minHeight: 48),
      padding: EdgeInsets.symmetric(horizontal: center ? 8 : 18, vertical: center ? 4 : 13),
      decoration: BoxDecoration(
        color: on ? Color.lerp(color, Tint.paper, .25) : Tint.paper,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: on ? Tint.ink : const Color(0x141F2A37), width: on ? 2 : 1),
      ),
      child: Text(text, textAlign: center ? TextAlign.center : null, style: Type.body(15, weight: on ? 800 : 600)),
    ),
  );
}

class Toggle extends StatelessWidget {
  const Toggle(this.title, {super.key, required this.on, required this.onChanged, this.hint});

  final String title;
  final String? hint;
  final bool on;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null
            ? null
            : () {
                Feel.tick();
                onChanged!(!on);
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Type.body(16, weight: 700)),
                    if (hint != null) Text(hint!, style: Type.body(13, color: Tint.inkSoft)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 58,
                height: 34,
                padding: const EdgeInsets.all(4),
                alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(color: on ? Tint.backwater : const Color(0xFFD5DCE3), borderRadius: BorderRadius.circular(17)),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(color: Tint.paper, shape: BoxShape.circle, boxShadow: softShadow),
                  child: on ? const Icon(Icons.check_rounded, size: 18, color: Tint.backwater) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Label, value, chevron.
class Line extends StatelessWidget {
  const Line(this.title, {super.key, this.value, this.onTap, this.leading, this.danger = false});

  final String title;
  final String? value;
  final VoidCallback? onTap;
  final Widget? leading;
  final bool danger;

  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    depth: .02,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(flex: 3, child: Text(title, style: Type.body(16, weight: 700, color: danger ? Tint.laterite : Tint.ink))),
                const SizedBox(width: 12),
                Flexible(
                  flex: 2,
                  child: Text(value ?? '', textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(15, color: Tint.inkSoft)),
                ),
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded, color: Tint.inkSoft),
        ],
      ),
    ),
  );
}

class Field extends StatelessWidget {
  const Field(
    this.label, {
    super.key,
    required this.controller,
    this.number = false,
    this.prefix,
    this.suffix,
    this.hidden = false,
    this.autofocus = false,
    this.onChanged,
    this.onDone,
    this.lines = 1,
    this.error,
  });

  final String label;
  final TextEditingController controller;
  final bool number;
  final String? prefix;
  final String? suffix;
  final bool hidden;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onDone;
  final int lines;
  final String? error;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: TextField(
      controller: controller,
      autofocus: autofocus,
      obscureText: hidden,
      enableSuggestions: !hidden,
      autocorrect: !hidden,
      maxLines: hidden ? 1 : lines,
      keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
      inputFormatters: number ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))] : null,
      onChanged: onChanged,
      onSubmitted: onDone,
      style: Type.body(17, weight: 700),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: Type.body(15, color: Tint.inkSoft),
        floatingLabelStyle: Type.body(14, color: Tint.inkSoft, weight: 700),
        prefixText: prefix,
        suffixText: suffix,
        errorText: error,
        errorStyle: Type.body(13, color: Tint.laterite, weight: 700),
        filled: true,
        fillColor: Tint.paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Color(0x291F2A37))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Tint.ink, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Tint.laterite, width: 2)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Tint.laterite, width: 2)),
      ),
    ),
  );
}

/// "1,234.50" or "1234.5" to paise; null when it is not an amount.
int? parsePaise(String s) {
  final m = RegExp(r'^\s*(\d{1,9})(?:\.(\d{0,2}))?\s*$').firstMatch(s.replaceAll(',', ''));
  if (m == null) return null;
  return int.parse(m[1]!) * 100 + int.parse((m[2] ?? '').padRight(2, '0'));
}

/// "9.75" to 975.
int? parseRate(String s) {
  final p = parsePaise(s);
  return p == null || p > 6000 ? null : p;
}

String plainRupees(int paise) => paise % 100 == 0 ? '${paise ~/ 100}' : '${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';

class SkyBack extends StatelessWidget {
  const SkyBack({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Tint.skyTop, Tint.skyLow]),
    ),
    child: child,
  );
}

/// A full page with a back button and one big title.
class PaperPage extends StatelessWidget {
  const PaperPage({super.key, required this.title, required this.children, this.trailing, this.footer});

  final String title;
  final List<Widget> children;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      body: SkyBack(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, pad.top + 12, 16, 8),
              child: Row(
                children: [
                  Dot(Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(title, style: Type.display(30)),
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(20, 8, 20, 28 + (footer == null ? pad.bottom : 0)),
                children: children,
              ),
            ),
            if (footer != null) Padding(padding: EdgeInsets.fromLTRB(20, 8, 20, pad.bottom + 14), child: footer),
          ],
        ),
      ),
    );
  }
}

/// White sheet of paper holding related things.
class Paper extends StatelessWidget {
  const Paper({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 8), this.color = Tint.paper});

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 8),
    padding: padding,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(26), boxShadow: softShadow),
    child: child,
  );
}

Future<T?> showPaper<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  barrierColor: const Color(0x59203040),
  sheetAnimationStyle: calm(context) ? AnimationStyle.noAnimation : const AnimationStyle(duration: Duration(milliseconds: 320), reverseDuration: Duration(milliseconds: 220)),
  builder: (c) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
    child: Container(
      width: double.infinity,
      decoration: const BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.vertical(top: Radius.circular(36))),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(22, 12, 22, 20 + MediaQuery.paddingOf(c).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 44, height: 5, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: const Color(0x331F2A37), borderRadius: BorderRadius.circular(3)))),
            builder(c),
          ],
        ),
      ),
    ),
  ),
);

/// Asks before something that cannot be undone.
Future<bool> confirm(BuildContext context, String title, {String? body, required String yes, bool danger = false}) async =>
    await showPaper<bool>(
      context,
      (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Type.display(26)),
          if (body != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(body, style: Type.body(15, color: Tint.inkSoft))),
          const SizedBox(height: 18),
          ToyButton(yes, color: danger ? Tint.laterite : Tint.gold, ink: danger ? Tint.paper : Tint.ink, onTap: () => Navigator.pop(c, true)),
          SoftButton('Not now', onTap: () => Navigator.pop(c, false)),
        ],
      ),
    ) ??
    false;

/// One short message from the bottom.
void say(BuildContext context, String text, {String? action, VoidCallback? onAction}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry e;
  e = OverlayEntry(builder: (c) => _Say(text, () => e.remove(), action, onAction));
  overlay.insert(e);
}

class _Say extends StatefulWidget {
  const _Say(this.text, this.onDone, this.action, this.onAction);
  final String? action;
  final VoidCallback? onAction;
  final String text;
  final VoidCallback onDone;

  @override
  State<_Say> createState() => _SayState();
}

class _SayState extends State<_Say> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.action == null ? 3000 : 6000))
    ..addStatusListener((s) => s == AnimationStatus.completed ? widget.onDone() : null)
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: 28,
    right: 28,
    bottom: MediaQuery.paddingOf(context).bottom + 118,
    child: IgnorePointer(
      ignoring: widget.action == null,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final t = math.min(clamp01(_c.value / .08), clamp01((1 - _c.value) / .08));
          return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 16 * (1 - Curves.easeOut.transform(t))), child: child));
        },
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              decoration: BoxDecoration(color: Tint.ink, borderRadius: BorderRadius.circular(24), boxShadow: softShadow),
              child: DefaultTextStyle(
                style: Type.body(15, color: Tint.paper, weight: 700),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text(widget.text, textAlign: TextAlign.center)),
                    if (widget.action != null)
                      Press(
                        label: widget.action,
                        onTap: () {
                          widget.onAction!();
                          _c.animateTo(1, duration: const Duration(milliseconds: 160));
                        },
                        child: Padding(padding: const EdgeInsets.only(left: 18), child: Text(widget.action!, style: Type.body(15, color: Tint.gold, weight: 800))),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// An amount whose digits roll when it changes.
class RollingAmount extends StatelessWidget {
  const RollingAmount(this.paise, {super.key, required this.style});

  final int paise;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: paise / 100),
    duration: Duration(milliseconds: calm(context) ? 0 : 520),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) {
      // While rolling show whole rupees; the resting value is exact.
      final now = (v * 100 - paise).abs() < 1 ? paise : v.round() * 100;
      return Text(Money.format(now), maxLines: 1, style: style, semanticsLabel: Money.format(paise));
    },
  );
}

/// Loads a shader once and rebuilds when it is ready.
class Shaders {
  static final Map<String, Future<ui.FragmentProgram>> _all = {};
  static Future<ui.FragmentShader> load(String name) async =>
      (await (_all[name] ??= ui.FragmentProgram.fromAsset('assets/shaders/$name.frag'))).fragmentShader();
}

String shortDate(DateTime d) => '${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]}';
String clock(int minute) {
  final h = minute ~/ 60, m = minute % 60;
  return '${h % 12 == 0 ? 12 : h % 12}:${m.toString().padLeft(2, '0')} ${h < 12 ? 'am' : 'pm'}';
}
