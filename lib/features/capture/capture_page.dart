import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/capture.dart';
import '../../creatures/critter.dart';
import 'access_helper.dart';

/// Everything about payments that log themselves.
class CapturePage extends ConsumerStatefulWidget {
  const CapturePage({super.key});

  @override
  ConsumerState<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends ConsumerState<CapturePage> {
  List<({String package, String name})>? _apps;
  int _unknown = 0;
  bool _reading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final apps = await Capture.sources(), unknown = await Capture.unknown();
    if (mounted) {
      setState(() {
        _apps = apps;
        _unknown = unknown.length;
      });
    }
  }

  void _go(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page)).then((_) => _load());

  Future<void> _set(String k, Object? v) => ref.store.set(k, v);

  Future<void> _capture(bool on) async {
    await _set('capture', on);
    if (!on) return;
    await _set('captureSince', DateTime.now().millisecondsSinceEpoch);
    final l = await ref.store.read();
    // Start with every payment app found here; each can be switched off.
    if (l.captureApps.isEmpty && _apps != null) await _set('captureApps', _apps!.map((a) => a.package).join('|'));
    await Capture.ask(const ['POST_NOTIFICATIONS']);
    await ref.read(captureProvider.notifier).refresh();
    if (mounted && (_apps?.isNotEmpty ?? false) && !(ref.read(captureProvider).value?.listener ?? false)) _go(const AccessHelper());
  }

  Future<void> _sms(bool on) async {
    await _set('captureSms', on);
    if (!on) return;
    final ok = await Capture.ask(const ['RECEIVE_SMS']);
    await ref.read(captureProvider.notifier).refresh();
    if (!ok && mounted) _go(const AccessHelper(sms: true));
  }

  Future<void> _place(bool on) async {
    if (on && !await Capture.ask(const ['ACCESS_COARSE_LOCATION', 'ACCESS_FINE_LOCATION'])) {
      if (mounted) say(context, 'Location is off for Chillara', action: 'Settings', onAction: () => Capture.open('app'));
      return;
    }
    await _set('capturePlace', on);
    await ref.read(captureProvider.notifier).refresh();
  }

  Future<void> _import() async {
    if (!await confirm(context, 'Read 90 days of bank SMS?', body: 'On this phone only. Other messages are skipped.', yes: 'Read them')) return;
    if (!await Capture.ask(const ['READ_SMS'])) {
      if (mounted) say(context, 'SMS is off for Chillara', action: 'Settings', onAction: () => Capture.open('app'));
      return;
    }
    setState(() => _reading = true);
    try {
      final n = await Capture.importSms(90);
      await drainInbox(ref.store);
      if (mounted) say(context, n == 0 ? 'Nothing new found' : '$n payments found');
    } on PlatformException {
      if (mounted) say(context, 'The messages could not be read');
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final s = ref.watch(captureProvider).value ?? const CaptureStatus({});
    final on = l.flag('capture');
    final demo = ref.watch(demoProvider);
    if (demo) {
      return const PaperPage(
        title: 'UPI capture',
        children: [SizedBox(height: 90), Center(child: Face(Critter.egg, size: 180)), SizedBox(height: 20), Center(child: Text('Leave demo mode first'))],
      );
    }
    return PaperPage(
      title: 'UPI capture',
      children: [
        Paper(child: Toggle('Capture payments', on: on, onChanged: _capture)),
        if (on) ...[
          Paper(
            child: Column(
              children: [
                if (_apps != null && _apps!.isEmpty) const Line('No payment app found'),
                for (final a in _apps ?? const <({String package, String name})>[])
                  Toggle(a.name, on: l.captureApps.contains(a.package), onChanged: (v) {
                    final set = {...l.captureApps};
                    v ? set.add(a.package) : set.remove(a.package);
                    _set('captureApps', set.join('|'));
                  }),
                if (l.captureApps.isNotEmpty)
                  Line('Notification access', value: s.listener ? 'On' : 'Fix this', danger: !s.listener, onTap: () => s.listener ? Capture.open('listener') : _go(const AccessHelper())),
                Toggle('Bank SMS', on: l.flag('captureSms'), onChanged: _sms),
                if (l.flag('captureSms') && !s.sms) Line('SMS access', value: 'Fix this', danger: true, onTap: () => _go(const AccessHelper(sms: true))),
              ],
            ),
          ),
          Paper(
            child: Column(
              children: [
                Toggle('Ask by notification', on: l.flag('captureNotify', true), onChanged: (v) => _set('captureNotify', v)),
                if (l.flag('captureNotify', true) && !s.notify) Line('Notifications', value: 'Fix this', danger: true, onTap: () => Capture.open('notify')),
                Toggle('Hide amounts when locked', on: l.flag('hideAmounts', true), onChanged: (v) => _set('hideAmounts', v)),
                Toggle('Remember the place', on: l.flag('capturePlace') && s.location, onChanged: _place),
                if (l.flag('capturePlace') && s.location)
                  Line('Location', value: s.always ? 'Always' : 'While open', onTap: () async {
                    // Android opens its own page for this one.
                    if (!s.always) await Capture.ask(const ['ACCESS_BACKGROUND_LOCATION']);
                    await ref.read(captureProvider.notifier).refresh();
                  }),
                Line('Battery', value: s.battery ? 'Free' : 'May sleep', onTap: () => Capture.open('battery')),
              ],
            ),
          ),
          Paper(
            child: Column(
              children: [
                Line('Read old bank SMS', value: _reading ? 'Reading…' : '', onTap: _reading ? null : _import),
                Line('Improve parser', value: '$_unknown', onTap: () => _go(const UnknownPage())),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Messages from chosen senders that were not understood, already masked.
class UnknownPage extends StatefulWidget {
  const UnknownPage({super.key});

  @override
  State<UnknownPage> createState() => _UnknownPageState();
}

class _UnknownPageState extends State<UnknownPage> {
  List<({String sender, String text})>? _all;

  @override
  void initState() {
    super.initState();
    Capture.unknown().then((v) => mounted ? setState(() => _all = v) : null);
  }

  @override
  Widget build(BuildContext context) => PaperPage(
    title: 'Improve parser',
    children: [
      if (_all?.isEmpty ?? false) ...const [SizedBox(height: 90), Center(child: Face(Critter.income, size: 180))],
      if (_all?.isEmpty ?? false) Center(child: Text('Everything was understood', style: Type.body(16, color: Tint.inkSoft))),
      for (final m in _all ?? const <({String sender, String text})>[])
        Paper(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(m.sender, style: Type.body(15, weight: 800))),
                  Dot(Icons.copy_rounded, label: 'Copy', size: 44, onTap: () {
                    Clipboard.setData(ClipboardData(text: '${m.sender}\n${m.text}'));
                    say(context, 'Copied');
                  }),
                ],
              ),
              const SizedBox(height: 6),
              Text(m.text, style: Type.body(14, color: Tint.inkSoft)),
            ],
          ),
        ),
      if (_all?.isNotEmpty ?? false)
        SoftButton('Clear', onTap: () async {
          await Capture.clearUnknown();
          if (mounted) setState(() => _all = const []);
        }),
    ],
  );
}
