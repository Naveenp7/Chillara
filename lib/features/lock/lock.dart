import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/state.dart';
import '../../app/ui.dart';
import '../../core/native.dart';
import '../../creatures/critter.dart';

Future<bool> unlock() async {
  final auth = LocalAuthentication();
  try {
    if (!await auth.isDeviceSupported()) return false;
    return await auth.authenticate(localizedReason: 'Open Chillara');
  } on LocalAuthException {
    return false;
  }
}

/// Covers the app until the phone's own lock is passed. Asked on start and
/// after a minute away.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> with WidgetsBindingObserver {
  bool _open = false, _asking = false;
  DateTime? _left;

  bool get _wanted => ref.read(deviceProvider).value?.on('lock') ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(deviceProvider, (old, now) {
      final on = now.value?.on('lock') ?? false;
      if (now.hasValue && old?.value?.on('lock') != on) Native.secure(on).ignore();
      if (!now.hasValue || old?.hasValue == true) return;
      on ? _ask() : setState(() => _open = true);
    }, fireImmediately: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) {
      _left = DateTime.now();
    } else if (s == AppLifecycleState.resumed) {
      final away = _left == null ? Duration.zero : DateTime.now().difference(_left!);
      _left = null;
      if (_wanted && !_asking && away.inSeconds >= 60) {
        setState(() => _open = false);
        _ask();
      }
    }
  }

  Future<void> _ask() async {
    if (_asking) return;
    _asking = true;
    final ok = await unlock();
    _asking = false;
    if (mounted && ok) setState(() => _open = true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = ref.watch(deviceProvider).hasValue;
    return Stack(
      children: [
        // Kept alive behind the cover, but unreadable and untouchable.
        Offstage(offstage: !_open, child: TickerMode(enabled: _open, child: widget.child)),
        if (!_open)
          Positioned.fill(
            child: Material(
              child: SkyBack(
                child: !ready
                    ? null
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Face(Critter.income, size: 190),
                              const SizedBox(height: 40),
                              ToyButton('Unlock', onTap: _ask),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
