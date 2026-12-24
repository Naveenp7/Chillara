import 'dart:math' as math;

import 'package:drift/drift.dart';

import 'db/db.dart';

/// Hexagons about 700 m across on a local flat grid, good enough for one state.
abstract final class Hex {
  static const radiusKm = .4;
  static const _lat0 = 10.5, _kmLat = 110.6;
  static final _kmLng = 111.32 * math.cos(_lat0 * math.pi / 180);

  static (double, double) toKm(double lat, double lng) => ((lng - 76.3) * _kmLng, (lat - _lat0) * _kmLat);
  static (double, double) fromKm(double x, double y) => (y / _kmLat + _lat0, x / _kmLng + 76.3);

  static String of(double lat, double lng) {
    final (x, y) = toKm(lat, lng);
    final q = (math.sqrt(3) / 3 * x - y / 3) / radiusKm, r = (2 / 3 * y) / radiusKm;
    // Cube rounding.
    var rq = q.round(), rr = r.round();
    final s = -q - r, rs = s.round();
    final dq = (rq - q).abs(), dr = (rr - r).abs(), ds = (rs - s).abs();
    if (dq > dr && dq > ds) {
      rq = -rr - rs;
    } else if (dr > ds) {
      rr = -rq - rs;
    }
    return '$rq:$rr';
  }

  /// Centre in kilometres on the flat grid.
  static (double, double) centre(String id) {
    final p = id.split(':');
    final q = int.parse(p[0]), r = int.parse(p[1]);
    return (radiusKm * math.sqrt(3) * (q + r / 2), radiusKm * 1.5 * r);
  }
}

PlacesCompanion placeRow(double lat, double lng, {String label = '', double accuracy = 0}) =>
    PlacesCompanion.insert(lat: lat, lng: lng, label: Value(label), accuracy: Value(accuracy), hexId: Hex.of(lat, lng));

/// Straight-line metres between two points.
double metres(double lat1, double lng1, double lat2, double lng2) {
  double rad(double d) => d * math.pi / 180;
  final a = math.pow(math.sin(rad(lat2 - lat1) / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
  return 12742000 * math.asin(math.min(1, math.sqrt(a)));
}
