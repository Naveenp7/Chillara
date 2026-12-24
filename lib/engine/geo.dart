import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import '../core/db/db.dart';
import '../core/geo_ids.dart';
import 'ledger.dart';

/// Mercator position in radians; y grows to the south like the screen.
({double x, double y}) project(double lat, double lng) =>
    (x: lng * math.pi / 180, y: -math.log(math.tan(math.pi / 4 + lat * math.pi / 360)));

/// One state or district.
class Region {
  Region(this.name, this.cx, this.cy, this.rings) {
    for (final r in rings) {
      for (var i = 0; i < r.length; i += 2) {
        left = math.min(left, r[i]);
        right = math.max(right, r[i]);
        top = math.min(top, r[i + 1]);
        bottom = math.max(bottom, r[i + 1]);
      }
    }
  }

  final String name;
  final double cx, cy;

  /// Flat x, y lists. Outer rings and holes turn opposite ways.
  final List<Float64List> rings;
  double left = double.infinity, right = -double.infinity, top = double.infinity, bottom = -double.infinity;

  bool contains(double x, double y) {
    if (x < left || x > right || y < top || y > bottom) return false;
    var inside = false;
    for (final r in rings) {
      for (var i = 0, j = r.length - 2; i < r.length; j = i, i += 2) {
        if ((r[i + 1] > y) != (r[j + 1] > y) && x < (r[j] - r[i]) * (y - r[i + 1]) / (r[j + 1] - r[i + 1]) + r[i]) inside = !inside;
      }
    }
    return inside;
  }

  /// Squared distance to the nearest corner.
  double _near(double x, double y) {
    var best = double.infinity;
    for (final r in rings) {
      for (var i = 0; i < r.length; i += 2) {
        final dx = r[i] - x, dy = r[i + 1] - y;
        best = math.min(best, dx * dx + dy * dy);
      }
    }
    return best;
  }
}

class GeoMap {
  GeoMap(this.states, this.districts) : kerala = states.firstWhere((s) => s.name == 'Kerala');

  factory GeoMap.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    final u = (j['unit'] as num).toDouble();
    List<Region> list(String k) => [
      for (final s in j[k] as List)
        Region(s['n'] as String, (s['c'][0] as num) * u, (s['c'][1] as num) * u, [
          for (final r in s['r'] as List) Float64List.fromList([for (final v in r as List) (v as num) * u]),
        ]),
    ];
    return GeoMap(list('states'), list('districts'));
  }

  final List<Region> states;
  final List<Region> districts;
  final Region kerala;
  final _known = <(double, double), (Region?, Region?)>{};

  /// State and, in Kerala, district. Beaches cut off by the simplified
  /// outline still belong to the nearest coast, up to about 25 km away.
  (Region? state, Region? district) at(double lat, double lng) => _known[(lat, lng)] ??= () {
    final p = project(lat, lng);
    // Districts first: their border is the finer one.
    final d = _find(districts, p.x, p.y, 0);
    if (d != null) return (kerala, d);
    final s = _find(states, p.x, p.y, .004);
    return (s, s == kerala ? _find(districts, p.x, p.y, .01) : null);
  }();

  static Region? _find(List<Region> all, double x, double y, double reach) {
    for (final r in all) {
      if (r.contains(x, y)) return r;
    }
    if (reach == 0) return null;
    Region? best;
    var near = reach * reach;
    for (final r in all) {
      if (x < r.left - reach || x > r.right + reach || y < r.top - reach || y > r.bottom + reach) continue;
      final d = r._near(x, y);
      if (d < near) {
        near = d;
        best = r;
      }
    }
    return best;
  }
}

/// Where a payment belongs on the map.
enum Whither { place, cloud, road, lost }

Whither whither(Ledger l, Tx t) {
  final c = t.commitmentId == null ? null : l.commitments.where((c) => c.id == t.commitmentId).firstOrNull;
  if (c?.kind == 'emi') return Whither.road;
  // Bills and subscriptions are paid from a sofa, wherever it stands.
  if (c != null || (l.merchants[t.merchantId]?.isOnline ?? false)) return Whither.cloud;
  return l.places.containsKey(t.placeId) ? Whither.place : Whither.lost;
}

/// Spending split by place. [total] always equals what the timeline shows.
class MapTotals {
  final Map<int, int> places = {};
  final Map<int, List<Tx>> visits = {};
  final List<Tx> cloudTxs = [], roadTxs = [], lostTxs = [];
  int cloud = 0, road = 0, lost = 0;
  int get placed => places.values.fold(0, (a, b) => a + b);
  int get total => placed + cloud + road + lost;
}

MapTotals mapTotals(Ledger l, Iterable<Tx> txs, {int? category}) {
  final out = MapTotals();
  for (final t in txs) {
    final parts = l.shares(t);
    if (parts.isEmpty || (category != null && !parts.containsKey(category))) continue;
    final v = category == null ? t.effect * t.amountPaise : parts[category]!;
    switch (whither(l, t)) {
      case Whither.cloud:
        out.cloud += v;
        out.cloudTxs.add(t);
      case Whither.road:
        out.road += v;
        out.roadTxs.add(t);
      case Whither.lost:
        out.lost += v;
        out.lostTxs.add(t);
      case Whither.place:
        out.places[t.placeId!] = (out.places[t.placeId!] ?? 0) + v;
        (out.visits[t.placeId!] ??= []).add(t);
    }
  }
  return out;
}

/// Groups place totals under a name, a district for example.
Map<K, int> gather<K>(Ledger l, Map<int, int> places, K? Function(Place p) key) {
  final out = <K, int>{};
  places.forEach((id, v) {
    final k = key(l.places[id]!);
    if (k != null) out[k] = (out[k] ?? 0) + v;
  });
  return out;
}

/// A place chosen only by district is too vague for a hexagon.
String? hexOf(Place p) => p.accuracy > 2000 ? null : p.hexId;

({double x, double y}) hexCentre(String id) {
  final (x, y) = Hex.centre(id);
  final (lat, lng) = Hex.fromKm(x, y);
  return project(lat, lng);
}

/// First visit per state or district, oldest first: the stamps.
List<({String name, Tx first})> stamps(Ledger l, GeoMap g) {
  final seen = <String>{};
  final out = <({String name, Tx first})>[];
  for (final t in l.txs.reversed) {
    if (t.effect <= 0 || whither(l, t) != Whither.place) continue;
    final p = l.places[t.placeId]!;
    final (s, d) = g.at(p.lat, p.lng);
    for (final r in [d, if (s != g.kerala) s]) {
      if (r != null && seen.add(r.name)) out.add((name: r.name, first: t));
    }
  }
  return out;
}
