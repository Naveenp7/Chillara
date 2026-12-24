import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/money/money.dart';
import '../../creatures/actor.dart';
import '../../creatures/atlas.dart';
import '../../creatures/cast.dart';
import '../add/add_overlay.dart';
import '../stage/day_log.dart';
import '../stage/stage.dart';
import 'nav_bar.dart';

class Shell extends StatefulWidget {
  const Shell({super.key, this.log});

  final DayLog? log;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late final _log = widget.log ?? DayLog();
  final _actors = {for (final c in Cast.values) c: Actor(c.name)};
  final _mascot = Actor('chillu', pause: 2.6);
  final _sheet = GlobalKey<AddOverlayState>();
  Place _place = Place.world;
  bool _adding = false;
  Fed? _undo;
  Timer? _undoTimer;

  @override
  void initState() {
    super.initState();
    final store = AtlasStore.instance;
    // The add sheet must be ready first; the rest can follow.
    unawaited(() async {
      await Future.wait([
        store.warm('coin', ['loop']),
        for (final c in Cast.values) store.warm(c.name, ['idle']),
        for (final c in Cast.feedable) store.warm(c.name, ['eat']),
        store.warm('island', ['loop']),
      ]);
      for (final c in Cast.values) {
        await store.warm(c.name, ['poke']);
      }
    }());
  }

  @override
  void dispose() {
    _undoTimer?.cancel();
    for (final a in _actors.values) {
      a.dispose();
    }
    _mascot.dispose();
    super.dispose();
  }

  void _fed(Cast who, int paise) {
    _undoTimer?.cancel();
    setState(() => _undo = _log.add(who, paise));
  }

  void _closed() {
    setState(() => _adding = false);
    if (_undo case final f?) {
      _actors[f.who]!.play('happy');
      _undoTimer = Timer(const Duration(seconds: 6), () => setState(() => _undo = null));
    }
  }

  void _takeBack() {
    HapticFeedback.lightImpact();
    _undoTimer?.cancel();
    _log.undo(_undo!.id);
    setState(() => _undo = null);
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final bottom = pad.bottom + 14;
    return PopScope(
      canPop: !_adding && _place == Place.world,
      onPopInvokedWithResult: (done, _) {
        if (done) return;
        _adding ? _sheet.currentState?.close() : setState(() => _place = Place.world);
      },
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            // The world rests while the sheet is in front.
            Positioned.fill(
              child: TickerMode(
                enabled: !_adding,
                child: ExcludeSemantics(
                  excluding: _adding,
                  child: Stack(
                    children: [
                      Positioned.fill(child: Stage(place: _place, log: _log, actors: _actors)),
                      if (_place == Place.world)
                        Positioned(
                          top: pad.top + 14,
                          left: 0,
                          right: 0,
                          child: Text(
                            'Look test. Nothing is saved.',
                            textAlign: TextAlign.center,
                            style: Type.body(13, color: Tint.inkSoft),
                          ),
                        ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: bottom,
                        child: NavBar(
                          place: _place,
                          mascot: _mascot,
                          onPlace: (p) => setState(() => _place = p),
                          onAdd: () {
                            _undoTimer?.cancel();
                            setState(() {
                              _adding = true;
                              _undo = null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: bottom + NavBar.height + 44,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  transitionBuilder: (child, a) => ScaleTransition(
                    scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn),
                    child: FadeTransition(opacity: a, child: child),
                  ),
                  child: _undo == null || _adding
                      ? const SizedBox.shrink()
                      : _UndoPill(key: ValueKey(_undo!.id), fed: _undo!, onUndo: _takeBack),
                ),
              ),
            ),
            if (_adding)
              Positioned.fill(
                child: AddOverlay(
                  key: _sheet,
                  origin: Offset(box.maxWidth / 2, box.maxHeight - bottom - NavBar.coin * .56),
                  onFed: _fed,
                  onClosed: _closed,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UndoPill extends StatelessWidget {
  const _UndoPill({super.key, required this.fed, required this.onUndo});

  final Fed fed;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Undo ${Money.format(fed.paise)} ${fed.who.category}',
    excludeSemantics: true,
    onTap: onUndo,
    child: GestureDetector(
      onTap: onUndo,
      child: Container(
        height: 52,
        padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
        decoration: BoxDecoration(
          color: Tint.paper,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: fed.who.color.withValues(alpha: .30), blurRadius: 20, offset: const Offset(4, 8)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(Money.format(fed.paise), textScaler: TextScaler.noScaling, style: Type.display(20)),
            const SizedBox(width: 14),
            Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Tint.gold, borderRadius: BorderRadius.circular(18)),
              child: Text('Undo', textScaler: TextScaler.noScaling, style: Type.body(15, weight: 800)),
            ),
          ],
        ),
      ),
    ),
  );
}
