import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/native.dart';
import '../../engine/keepsakes.dart';
import '../map/map_page.dart' show geoProvider;
import 'film.dart';

/// Thirty seconds of the last cycle. Tap to skip on, hold to pause.
class MoviePage extends ConsumerStatefulWidget {
  const MoviePage(this.m, {super.key});
  final Movie m;

  @override
  ConsumerState<MoviePage> createState() => _MoviePageState();
}

class _MoviePageState extends ConsumerState<MoviePage> with SingleTickerProviderStateMixin {
  late final Film _film = Film(widget.m, ref.read(ledgerProvider).requireValue, ref.read(geoProvider).value);
  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier(0.0);
  Duration _last = Duration.zero;
  bool _held = false, _ended = false, _still = false, _started = false;

  /// How far the video is, 0..1. Null when none is being made.
  double? _made;
  bool _stop = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.store.set('film:${widget.m.cycle.start}', true));
    unawaited(_film.prepare().then((_) {
      if (!mounted) return;
      setState(() => _started = true);
      _still ? _jump(0) : _ticker.start();
    }));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = calm(context);
  }

  void _tick(Duration now) {
    final dt = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    if (_held || _ended || _made != null) return;
    _time.value = math.min(Film.length - .01, _time.value + dt);
    if (_time.value >= Film.length - .02) setState(() => _ended = true);
  }

  void _jump(int scene) {
    if (scene < 0) scene = 0;
    final end = scene >= _film.count;
    _time.value = end ? Film.length - .01 : (_still ? _film.restOf(scene) : _film.startOf(scene));
    setState(() => _ended = end || (_still && scene == _film.count - 1));
  }

  @override
  void dispose() {
    _stop = true;
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  String get _name => 'Chillara ${widget.m.cycle.start.date.toIso8601String().substring(0, 10)}';

  Future<ui.Image> _frame(Size size, double t) async {
    final rec = ui.PictureRecorder();
    _film.paint(Canvas(rec), size, t);
    final p = rec.endRecording();
    final image = await p.toImage(size.width.toInt(), size.height.toInt());
    p.dispose();
    return image;
  }

  Future<void> _picture() async {
    try {
      final image = await _frame(const Size(1080, 1920), Film.length - .01);
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      image.dispose();
      await Native.savePicture(_name, png);
      if (mounted) say(context, 'In your gallery');
    } on PlatformException {
      if (mounted) say(context, 'It could not be saved');
    }
  }

  Future<void> _video() async {
    const size = Size(720, 1280), fps = 24;
    final frames = (Film.length * fps).round();
    setState(() => _made = 0);
    _stop = false;
    Future<void> sending = Future.value();
    try {
      await _film.prepare();
      await Native.filmStart(size.width.toInt(), size.height.toInt(), fps);
      for (var i = 0; i < frames && !_stop; i++) {
        final image = await _frame(size, i / fps);
        final raw = (await image.toByteData())!.buffer.asUint8List();
        image.dispose();
        // Draw one frame while the phone encodes the one before it.
        await sending;
        sending = Native.filmFrame(raw)..ignore();
        if (mounted && i % 6 == 0) setState(() => _made = i / frames);
      }
      await sending;
      await Native.filmEnd(_name, keep: !_stop);
      if (mounted) say(context, _stop ? 'Stopped' : 'In your gallery');
    } on PlatformException {
      await Native.filmEnd(_name, keep: false).catchError((_) {});
      if (mounted) say(context, 'The video could not be made');
    }
    if (mounted) setState(() => _made = null);
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context), made = _made;
    return Scaffold(
      backgroundColor: Tint.skyLow,
      body: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, box) => Semantics(
                label: _film.hidden ? 'Your month, amounts hidden' : 'Your month in 30 seconds',
                onIncrease: () => _jump(_film.sceneAt(_time.value) + 1),
                onDecrease: () => _jump(_film.sceneAt(_time.value) - 1),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: made != null || _ended
                      ? null
                      : (d) {
                          final at = _film.sceneAt(_time.value);
                          _jump(d.localPosition.dx < box.maxWidth * .33 ? at - 1 : at + 1);
                        },
                  onLongPressStart: (_) => _held = true,
                  onLongPressEnd: (_) => _held = false,
                  child: !_started ? const SizedBox.expand() : RepaintBoundary(child: CustomPaint(painter: FilmPainter(_film, _time, _film.hidden), size: Size.infinite)),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: pad.top + 8,
            child: ValueListenableBuilder(
              valueListenable: _time,
              builder: (_, t, _) => ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(value: t / Film.length, minHeight: 5, color: Tint.ink, backgroundColor: const Color(0x331F2A37), semanticsLabel: 'Movie'),
              ),
            ),
          ),
          if (made == null)
            Positioned(
              right: 12,
              top: pad.top + 22,
              child: Row(
                children: [
                  Dot(_film.hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded, label: _film.hidden ? 'Show amounts' : 'Hide amounts', onTap: () => setState(() => _film.hidden = !_film.hidden)),
                  const SizedBox(width: 8),
                  Dot(Icons.close_rounded, label: 'Close', onTap: () => Navigator.pop(context)),
                ],
              ),
            ),
          if (_ended && made == null)
            Positioned(
              left: 20,
              right: 20,
              bottom: pad.bottom + 14,
              child: Row(
                children: [
                  Dot(Icons.replay_rounded, label: 'Watch again', size: 56, onTap: () => _jump(0)),
                  const SizedBox(width: 10),
                  Expanded(child: ToyButton('Video', onTap: _video)),
                  const SizedBox(width: 10),
                  Expanded(child: ToyButton('Picture', color: Tint.paper, onTap: _picture)),
                ],
              ),
            ),
          if (made != null)
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xCCFFF8EC),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(dimension: 92, child: CircularProgressIndicator(value: made, strokeWidth: 11, color: Tint.gold, backgroundColor: Tint.paper, strokeCap: StrokeCap.round)),
                      const SizedBox(height: 18),
                      Text('${(made * 100).floor()}%', style: Type.display(30)),
                      SoftButton('Stop', color: Tint.ink, onTap: () => _stop = true),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
