import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

final _began = Stopwatch()..start();

/// Profile builds only: how long after main() something was ready.
void mark(String what) {
  if (kProfileMode) debugPrint('START $what ${_began.elapsedMilliseconds} ms');
}

/// Profile builds only: prints frame times so smoothness is measured, not guessed.
void logFrames() {
  if (!kProfileMode) return;
  final build = <int>[], raster = <int>[];
  WidgetsBinding.instance.addTimingsCallback((List<FrameTiming> all) {
    for (final t in all) {
      build.add(t.buildDuration.inMicroseconds);
      raster.add(t.rasterDuration.inMicroseconds);
    }
    if (build.length < 120) return;
    String line(List<int> v) {
      v.sort();
      String ms(int i) => (v[i] / 1000).toStringAsFixed(1);
      return 'median ${ms(v.length ~/ 2)} p95 ${ms(v.length * 95 ~/ 100)} max ${ms(v.length - 1)}';
    }

    final slow = [for (var i = 0; i < build.length; i++) if (build[i] > 16000 || raster[i] > 16000) i].length;
    debugPrint('FRAMES n=${build.length} over16ms=$slow | build ${line(build)} | raster ${line(raster)}');
    build.clear();
    raster.clear();
  });
}
