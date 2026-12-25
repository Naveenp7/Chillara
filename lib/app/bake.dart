import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Keeps still artwork as one picture. The renderer has no cache of its own,
/// so blurs and long outlines would be worked out again sixty times a second.
class Bake {
  ui.Image? _image;
  Object? _key;

  /// Draws [art], painting it anew only when [key], the size or [dpr] changed.
  /// [spill] is the room it may use outside its box.
  void paint(Canvas canvas, Size size, double dpr, Object key, void Function(Canvas) art, {double spill = 0}) {
    final now = (key, size, dpr), box = (Offset.zero & size).inflate(spill);
    if (_image == null || _key != now) {
      _image?.dispose();
      final rec = ui.PictureRecorder();
      final c = Canvas(rec)
        ..scale(dpr)
        ..translate(spill, spill);
      art(c);
      final p = rec.endRecording();
      _image = p.toImageSync((box.width * dpr).ceil(), (box.height * dpr).ceil());
      p.dispose();
      _key = now;
    }
    final i = _image!;
    canvas.drawImageRect(i, Offset.zero & Size(i.width.toDouble(), i.height.toDouble()), box.topLeft & Size(i.width / dpr, i.height / dpr), Paint()..filterQuality = FilterQuality.low);
  }

  void dispose() {
    _image?.dispose();
    _image = null;
  }
}
