import 'dart:convert';

import 'day.dart';

/// One festival from assets/festivals.json.
class Festival {
  const Festival(this.id, this.name, this.art, this.before, this.after, this._every, this._dates);

  final String id, name, art;

  /// Days the scene stays up around the date itself.
  final int before, after;
  final String? _every;
  final Map<String, String> _dates;

  bool get moves => _every == null;

  /// The date in [year], or null when nobody has written it down.
  /// It is never worked out, because these dates follow the moon and stars.
  Day? on(int year, [Map<String, Object?> settings = const {}]) {
    final own = settings[key(year)];
    return _day(year, own is String && own.isNotEmpty ? own : _every ?? _dates['$year']);
  }

  String key(int year) => 'festival:$id:$year';
}

Day? _day(int year, String? mmdd) {
  final m = RegExp(r'^(\d\d)-(\d\d)$').firstMatch(mmdd ?? '');
  if (m == null) return null;
  final month = int.parse(m[1]!), day = int.parse(m[2]!);
  // The 29th of February is kept on the 28th in other years.
  return month < 1 || month > 12 || day < 1 ? null : Day.monthDay(year, month, day);
}

String monthDay(DateTime d) => '${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

class Seasons {
  const Seasons(this.festivals, this._from, this._to);

  factory Seasons.parse(String json) {
    final j = jsonDecode(json) as Map<String, Object?>, m = j['monsoon'] as Map<String, Object?>;
    return Seasons([
      for (final f in (j['festivals']! as List).cast<Map<String, Object?>>())
        Festival(
          f['id']! as String,
          f['name']! as String,
          f['art']! as String,
          f['before'] as int? ?? 0,
          f['after'] as int? ?? 0,
          f['every'] as String?,
          (f['dates'] as Map?)?.cast<String, String>() ?? const {},
        ),
    ], m['from']! as String, m['to']! as String);
  }

  final List<Festival> festivals;
  final String _from, _to;

  bool monsoon(Day d) => d >= _day(d.year, _from)! && d <= _day(d.year, _to)!;

  Festival? festival(Day d, [Map<String, Object?> settings = const {}]) {
    for (final f in festivals) {
      // A scene can cross the new year.
      for (final y in [d.year, d.year + 1, d.year - 1]) {
        final at = f.on(y, settings);
        if (at != null && d >= at - f.before && d <= at + f.after) return f;
      }
    }
    return null;
  }

  /// This year's date while it is still to come, else next year's.
  (int, Day?) next(Festival f, Day today, [Map<String, Object?> settings = const {}]) {
    final now = f.on(today.year, settings);
    if (now == null ? !_past(f, today, settings) : now >= today) return (today.year, now);
    return (today.year + 1, f.on(today.year + 1, settings));
  }

  /// The date to show: the next one, or the first later year somebody has filled in.
  Day? shown(Festival f, Day today, [Map<String, Object?> settings = const {}]) {
    final (year, near) = next(f, today, settings);
    if (near != null) return near;
    for (var y = year + 1; y <= year + yearsAhead; y++) {
      if (f.on(y, settings) case final d?) return d;
    }
    return null;
  }

  static const yearsAhead = 5;

  /// With no date for this year, one for next year means this year is over.
  bool _past(Festival f, Day today, Map<String, Object?> settings) => today.month == 12 || f.on(today.year + 1, settings) != null;
}

/// A saved birthday as `yyyy-mm-dd`. Older versions saved only `mm-dd`, so the year can be missing.
({int? year, int month, int day})? birthdayOf(Object? saved) {
  final m = saved is String ? RegExp(r'^(?:(\d{4})-)?(\d\d)-(\d\d)$').firstMatch(saved) : null;
  if (m == null) return null;
  final year = m[1] == null ? null : int.parse(m[1]!), month = int.parse(m[2]!), day = int.parse(m[3]!);
  // 2000 was a leap year, so every birthday exists in it.
  final real = DateTime(year ?? 2000, month, day);
  return real.month == month && real.day == day ? (year: year, month: month, day: day) : null;
}

String birthdayText(DateTime d) => '${'${d.year}'.padLeft(4, '0')}-${monthDay(d)}';

bool isBirthday(Object? saved, Day d) {
  final b = birthdayOf(saved);
  return b != null && Day.monthDay(d.year, b.month, b.day) == d;
}
