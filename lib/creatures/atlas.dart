import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Where the frames of one clip sit inside its WebP sheet.
class ClipInfo {
  ClipInfo(this.file, Map<String, dynamic> j)
    : count = j['n'] as int,
      cols = j['cols'] as int,
      rect = _rect(j['rect'] as List),
      cell = Size((j['cell'][0] as num).toDouble(), (j['cell'][1] as num).toDouble()),
      height = [for (final h in (j['height'] as List? ?? const [])) (h as num).toDouble()],
      sway = [for (final s in (j['sway'] as List? ?? const [])) Offset((s[0] as num).toDouble(), (s[1] as num).toDouble())];

  final String file;
  final int count;
  final int cols;

  /// Trimmed area inside the full frame, 0..1.
  final Rect rect;
  final Size cell;

  /// How far off the ground the character is, per frame.
  final List<double> height;

  /// How far the body has moved from its first pose, so a hat can follow.
  final List<Offset> sway;

  static Rect _rect(List r) => Rect.fromLTWH(
    (r[0] as num).toDouble(),
    (r[1] as num).toDouble(),
    (r[2] as num).toDouble(),
    (r[3] as num).toDouble(),
  );

  Rect source(int frame) => Rect.fromLTWH(
    (frame % cols) * cell.width,
    (frame ~/ cols) * cell.height,
    cell.width,
    cell.height,
  );
}

class SpriteInfo {
  SpriteInfo(String name, Map<String, dynamic> j)
    : aspect = (j['aspect'] as num? ?? 1).toDouble(),
      mouth = Offset(
        (j['mouth']?[0] as num? ?? .5).toDouble(),
        (j['mouth']?[1] as num? ?? .5).toDouble(),
      ),
      ground = (j['ground'] as num? ?? 1).toDouble(),
      foot = (j['foot'] as num? ?? 0).toDouble(),
      clips = {
        for (final e in (j['clips'] as Map<String, dynamic>).entries)
          e.key: ClipInfo('${name}_${e.key}', e.value as Map<String, dynamic>),
      };

  /// Frame width divided by height.
  final double aspect;
  final Offset mouth;
  final double ground;
  final double foot;
  final Map<String, ClipInfo> clips;
}

/// Loads sprite sheets on demand and lets go of the least recently used ones.
class AtlasStore extends ChangeNotifier {
  AtlasStore._();
  static final instance = AtlasStore._();

  static const _budget = 140 << 20;

  final Map<String, SpriteInfo> sprites = {};
  final Map<String, ui.Image> _images = {};
  final Set<String> _loading = {};
  Future<void>? _index;

  int get bytes => _images.values.fold(0, (s, i) => s + i.width * i.height * 4);

  Future<void> init() => _index ??= () async {
    final text = await rootBundle.loadString('assets/atlases/atlases.json');
    final json = jsonDecode(text) as Map<String, dynamic>;
    for (final e in json.entries) {
      sprites[e.key] = SpriteInfo(e.key, e.value as Map<String, dynamic>);
    }
    notifyListeners();
  }();

  /// Returns the sheet if ready; otherwise starts loading it.
  ui.Image? image(ClipInfo clip) {
    final hit = _images.remove(clip.file);
    if (hit != null) return _images[clip.file] = hit;
    if (_loading.add(clip.file)) _load(clip.file);
    return null;
  }

  Future<void> warm(String sprite, List<String> clips) async {
    await init();
    await Future.wait([
      for (final c in clips)
        if (sprites[sprite]?.clips[c] case final info?)
          if (!_images.containsKey(info.file) && _loading.add(info.file))
            _load(info.file),
    ]);
  }

  Future<void> _load(String file) async {
    try {
      final data = await rootBundle.load('assets/atlases/$file.webp');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      _images[file] = (await codec.getNextFrame()).image;
      codec.dispose();
      while (bytes > _budget && _images.length > 1) {
        _images.remove(_images.keys.first)!.dispose();
      }
      notifyListeners();
    } finally {
      _loading.remove(file);
    }
  }
}
