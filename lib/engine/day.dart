/// A calendar day as days since 1970-01-01, with no time zone attached.
extension type const Day(int n) implements int {
  factory Day.of(int y, int m, int d) => Day(DateTime.utc(y, m, d).millisecondsSinceEpoch ~/ _ms);
  factory Day.from(DateTime t) => Day.of(t.year, t.month, t.day);

  /// The wall-clock day of a stored moment.
  factory Day.at(int utcMs, int offsetMinutes) => Day((utcMs + offsetMinutes * 60000) ~/ _ms);

  static const _ms = 86400000;

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(n * _ms, isUtc: true);
  int get year => date.year;
  int get month => date.month;
  int get dayOfMonth => date.day;

  /// Monday 1 to Sunday 7.
  int get weekday => (n + 3) % 7 + 1;
  Day get monday => Day(n - weekday + 1);
  Day plus(int days) => Day(n + days);

  static int daysIn(int y, int m) => DateTime.utc(y, m + 1, 0).day;

  /// The [dom]th of a month; the 31st becomes the last day of short months.
  static Day monthDay(int y, int m, int dom) {
    final t = DateTime.utc(y, m, 1);
    final max = daysIn(t.year, t.month);
    return Day.of(t.year, t.month, dom > max ? max : dom);
  }
}

/// Hour and minute of a stored moment on the wall clock.
int minuteOfDay(int utcMs, int offsetMinutes) => (utcMs ~/ 60000 + offsetMinutes) % 1440;
