import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/ui.dart';
import '../../core/capture.dart';
import '../../core/native.dart';

/// Reminders and widgets, each with its own switch.
class OutsidePage extends ConsumerWidget {
  const OutsidePage({super.key});

  static const _times = [(19 * 60, '7 pm'), (20 * 60, '8 pm'), (21 * 60, '9 pm'), (21 * 60 + 45, '9:45 pm')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger, store = ref.store;
    final allowed = ref.watch(captureProvider).value?.notify ?? true;
    Future<void> turn(String key, bool on) async {
      await store.set(key, on);
      if (on && !allowed) {
        await Capture.ask(const ['POST_NOTIFICATIONS']);
        await ref.read(captureProvider.notifier).refresh();
      }
    }

    final minute = l.intSetting('reminderMinute', 21 * 60);
    final near = _times.reduce((a, b) => (a.$1 - minute).abs() <= (b.$1 - minute).abs() ? a : b).$1;
    return PaperPage(
      title: 'Reminders',
      children: [
        if (!allowed) Paper(child: Line('Notifications', value: 'Off. Fix this', danger: true, onTap: () => Capture.open('notify'))),
        Paper(
          child: Column(
            children: [
              Toggle('Evening tuck-in', on: l.flag('reminder'), onChanged: (v) => turn('reminder', v)),
              if (l.flag('reminder'))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Wrap(spacing: 8, runSpacing: 8, children: [for (final (m, s) in _times) Pebble(s, on: near == m, onTap: () => store.set('reminderMinute', m))]),
                ),
              Toggle('EMIs & bills', hint: '3 days and 1 day before', on: l.flag('remindDue', true), onChanged: (v) => turn('remindDue', v)),
              Toggle('Payday', on: l.flag('remindPayday', true), onChanged: (v) => turn('remindPayday', v)),
              Toggle('Weekly Episode', on: l.flag('remindEpisode', true), onChanged: (v) => turn('remindEpisode', v)),
              Toggle('Payment captured', on: l.flag('captureNotify', true), onChanged: (v) => turn('captureNotify', v)),
            ],
          ),
        ),
        Paper(
          child: Column(
            children: [
              Toggle('Hide amounts when locked', on: l.flag('hideAmounts', true), onChanged: (v) => store.set('hideAmounts', v)),
              for (final (k, s) in const [('chillu', 'Chillu widget'), ('feed', 'Quick feed widget'), ('map', 'Mini map widget'), ('garage', 'Garage widget')])
                Line(s, value: 'Add', onTap: () async {
                  if (!await Native.pinWidget(k) && context.mounted) say(context, 'Add it from your home screen');
                }),
              Toggle('Hide amounts on widgets', on: l.flag('widgetHide'), onChanged: (v) => store.set('widgetHide', v)),
            ],
          ),
        ),
      ],
    );
  }
}
