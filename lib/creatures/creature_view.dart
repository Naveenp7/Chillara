import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../app/motion.dart';
import 'actor.dart';
import 'atlas.dart';
import 'hats.dart';

/// Draws an [Actor] in a square box of [size].
class CreatureView extends StatefulWidget {
  const CreatureView(this.actor, {super.key, required this.size, required this.shadow, this.tint});

  final Actor actor;

  /// Colours the white spare bodies.
  final Color? tint;
  final double size;

  /// Contact shadow, tinted by the character's own colour.
  final Color shadow;

  @override
  State<CreatureView> createState() => _CreatureViewState();
}

class _CreatureViewState extends State<CreatureView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  void _tick(Duration now) {
    // After a pause the ticker reports the whole gap; ignore it.
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    widget.actor.tick(dt);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.actor.still = calm(context);
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _CreaturePainter(widget.actor, widget.shadow, widget.tint),
      ),
    );
  }
}

class _CreaturePainter extends CustomPainter {
  _CreaturePainter(this.actor, this.shadow, this.tint)
    : super(repaint: Listenable.merge([actor, AtlasStore.instance]));

  final Actor actor;
  final Color shadow;
  final Color? tint;

  @override
  void paint(Canvas canvas, Size size) {
    final info = actor.info;
    if (info == null) return;
    final clip = actor.clipInfo(actor.clip)!;
    final ground = info.ground * size.height;
    final lift = actor.frame < clip.height.length ? clip.height[actor.frame] : 0.0;
    paintContact(
      canvas,
      Offset(size.width / 2, ground - size.height * .012),
      info.foot * size.width * (1 - lift * .35),
      shadow,
      1 - lift * .8,
    );

    final s = actor.squash.x.clamp(-.4, .5);
    canvas
      ..save()
      ..translate(size.width / 2, ground)
      ..scale((1 + s * .6) * (1 + actor.girth), (1 - s) * (1 - actor.girth * .2))
      ..translate(-size.width / 2, -ground);
    final last = actor.clipInfo(actor.lastClip);
    final ready = AtlasStore.instance.image(clip) != null;
    if (last != null && (actor.blend < 1 || !ready)) {
      paintFrame(canvas, size, last, actor.lastFrame, 1, tint: tint);
    }
    paintFrame(canvas, size, clip, actor.frame, last == null ? 1 : actor.blend, tint: tint);
    if (actor.blend >= 1 && actor.between > .02) paintFrame(canvas, size, clip, (actor.frame + 1) % clip.count, actor.between, tint: tint);
    if (actor.hat case final hat?) paintHat(canvas, size, actor.sprite, hat, actor.frame < clip.sway.length ? clip.sway[actor.frame] : Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CreaturePainter old) => old.actor != actor || old.shadow != shadow || old.tint != tint;
}

void paintContact(Canvas canvas, Offset at, double halfWidth, Color color, double strength) {
  if (strength <= 0 || halfWidth <= 0) return;
  final dark = Color.lerp(color, const Color(0xFF3A2418), .55)!;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(1, .24);
  final r = halfWidth * 1.25;
  canvas.drawCircle(
    Offset.zero,
    r,
    Paint()
      ..shader = ui.Gradient.radial(Offset.zero, r, [
        dark.withValues(alpha: .46 * strength),
        dark.withValues(alpha: .30 * strength),
        dark.withValues(alpha: 0),
      ], const [0, .55, 1]),
  );
  canvas.restore();
}

void paintHat(Canvas canvas, Size size, String sprite, String hat, [Offset sway = Offset.zero]) {
  final head = heads[sprite], clip = AtlasStore.instance.sprites[hat]?.clips['loop'];
  if (head == null || clip == null) return;
  final (x, y, w) = head;
  final r = clip.rect, k = w / r.width * size.width;
  canvas
    ..save()
    ..translate((x + sway.dx) * size.width - r.center.dx * k, (y + sway.dy) * size.height - r.bottom * k);
  paintFrame(canvas, Size.square(k), clip, 0, 1);
  canvas.restore();
}

void paintFrame(Canvas canvas, Size size, ClipInfo clip, int frame, double opacity, {Color? tint}) {
  final image = AtlasStore.instance.image(clip);
  if (image == null || opacity <= 0) return;
  final r = clip.rect;
  canvas.drawImageRect(
    image,
    clip.source(frame.clamp(0, clip.count - 1)),
    Rect.fromLTWH(r.left * size.width, r.top * size.height, r.width * size.width, r.height * size.height),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, opacity)
      ..colorFilter = tint == null ? null : ColorFilter.mode(tint, BlendMode.modulate),
  );
}

/// A single frame of a non-character sprite: icons, clouds, the island.
class SpriteFrame extends StatelessWidget {
  const SpriteFrame(this.sprite, {super.key, this.clip = 'loop', this.frame = 0, required this.width, this.tint});

  final Color? tint;

  final String sprite;
  final String clip;
  final int frame;
  final double width;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AtlasStore.instance,
    builder: (_, _) {
      final info = AtlasStore.instance.sprites[sprite];
      final c = info?.clips[clip];
      if (info == null || c == null) return SizedBox(width: width);
      return CustomPaint(
        size: Size(width, width / info.aspect),
        painter: _FramePainter(c, frame, tint),
      );
    },
  );
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.clip, this.frame, this.tint) : super(repaint: AtlasStore.instance);

  final ClipInfo clip;
  final int frame;
  final Color? tint;

  @override
  void paint(Canvas canvas, Size size) => paintFrame(canvas, size, clip, frame, 1, tint: tint);

  @override
  bool shouldRepaint(_FramePainter old) => old.frame != frame || old.clip != clip || old.tint != tint;
}
