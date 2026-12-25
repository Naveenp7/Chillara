import '../core/money/money.dart';
import 'day.dart';
import 'ledger.dart';
import 'safe.dart';

enum Channel { tuck, due, payday, episode }

class Reminder {
  const Reminder(this.day, this.minute, this.channel, this.title, this.text, this.go, {this.name, this.due});
  final Day day;
  final int minute;
  final Channel channel;
  final String title;
  final String text;

  /// The screen a tap opens.
  final String go;

  /// What is due and when. The phone may show the message later than planned,
  /// so it works out "tomorrow" or "today" itself.
  final String? name;
  final Day? due;

  Map<String, Object> toJson() => {'day': day, 'minute': minute, 'channel': channel.name, 'title': title, 'text': text, 'go': go, 'name': ?name, 'due': ?due};
}

const quietFrom = 22 * 60, quietTo = 8 * 60;
const _morning = 9 * 60, _episode = 18 * 60 + 30;

/// Evening reminders end by themselves when the app is not opened for this
/// long. Silence is an answer too.
const patience = 14;

/// Everything to say from now on. Only due dates may add to the one other
/// message a day.
List<Reminder> planReminders(Ledger l, Day today, int minute) {
  final out = <Reminder>[];
  final taken = <Day>{};
  bool ahead(Day d, int m) => d > today || (d == today && m > minute);
  void once(Reminder r) {
    if (ahead(r.day, r.minute) && taken.add(r.day)) out.add(r);
  }

  final plain = l.settings['tone'] == 'plain';

  if (l.flag('remindDue', true)) {
    for (final d in dueItems(l, today, today.plus(38))) {
      if (d.paid) continue;
      for (final (n, soon) in const [(3, 'in 3 days'), (1, 'tomorrow')]) {
        final on = d.day.plus(-n);
        // A bill added late still gets the reminder that is left.
        if (ahead(on, _morning) && on >= d.commitment.startDay - n) {
          out.add(Reminder(on, _morning, Channel.due, '${d.commitment.name} $soon', Money.format(d.commitment.amountPaise), 'bills', name: d.commitment.name, due: d.day));
        }
      }
    }
  }

  if (l.flag('remindPayday', true) && l.salaryPaise > 0) {
    for (var d = today; d <= today + 38; d = d.plus(1)) {
      if (l.cycle(d).start == d) once(Reminder(d, _morning, Channel.payday, 'Payday', plain ? 'Check that it arrived' : 'Rain clouds over the river!', 'flow'));
    }
  }

  // Only a week with something in it has an episode.
  if (l.flag('remindEpisode', true) && l.between(today.monday, today).where((t) => t.effect != 0).length >= 3) {
    once(Reminder(today.monday.plus(6), _episode, Channel.episode, 'Your week is ready', plain ? 'Weekly Episode' : 'A new episode, starring you', 'episode'));
  }

  if (l.flag('reminder') && l.txs.isNotEmpty) {
    final at = l.intSetting('reminderMinute', 21 * 60).clamp(quietTo, quietFrom - 15);
    final names = [for (final c in l.categories) if (c.adopted) c.creatureName];
    for (var d = today; d < today + patience; d = d.plus(1)) {
      if (l.reviews.contains(d)) continue;
      once(Reminder(d, at, Channel.tuck, plain || names.isEmpty ? 'Tuck-in time' : '${names[d % names.length]} is yawning', plain ? 'Check today' : 'Twenty seconds to tuck everyone in', 'tuck'));
    }
  }
  return out..sort((a, b) => a.day != b.day ? a.day.compareTo(b.day) : a.minute.compareTo(b.minute));
}
