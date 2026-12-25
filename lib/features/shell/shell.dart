import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/ai.dart';
import '../../app/feel.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/ai/guard.dart';
import '../../core/capture.dart';
import '../../core/frame_log.dart';
import '../../core/money/money.dart';
import '../../core/native.dart';
import '../../core/store.dart';
import '../../creatures/actor.dart';
import '../../creatures/atlas.dart';
import '../../creatures/critter.dart';
import '../../engine/day.dart';
import '../../engine/entry_text.dart';
import '../../engine/episode.dart';
import '../../engine/insights.dart';
import '../../engine/ledger.dart';
import '../../engine/safe.dart';
import '../add/add_overlay.dart';
import '../add/confirm_sheet.dart';
import '../add/more_sheet.dart';
import '../ai/ask_page.dart';
import '../ai/bill_sheet.dart';
import '../ai/speak_sheet.dart';
import '../boats/boats_page.dart';
import '../boats/lend_sheet.dart';
import '../buy/buy_page.dart';
import '../capture/capture_page.dart';
import '../../core/whereabouts.dart';
import '../den/den_scene.dart';
import '../flow/episode_page.dart';
import '../flow/flow_page.dart';
import '../garage/garage_page.dart';
import '../map/map_page.dart';
import '../onboarding/onboarding.dart';
import '../outside/publish.dart';
import '../settings/backup_page.dart';
import '../settings/commitment_page.dart';
import '../settings/settings_page.dart';
import '../timeline/edit.dart';
import '../timeline/eggs.dart';
import '../time/time_layer.dart';
import '../timeline/timeline.dart';
import '../tuck/tuck_page.dart';
import '../world/focus.dart';
import '../world/stage.dart';
import '../world/world.dart';
import 'nav_bar.dart';

/// Waits for the data, then shows the four places.
class Home extends ConsumerWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.watch(ledgerProvider);
    if (l.hasValue) return l.requireValue.flag('onboarded') ? const Shell() : const Onboarding();
    return Material(
      child: SkyBack(
        child: l.hasError
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Your data could not be opened', textAlign: TextAlign.center, style: Type.display(28)),
                      const SizedBox(height: 10),
                      Text('Nothing was deleted.', style: Type.body(16, color: Tint.inkSoft)),
                      const SizedBox(height: 24),
                      ToyButton('Try again', onTap: () => ref.invalidate(storeProvider)),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _Fed {
  const _Fed(this.id, this.who, this.paise);
  final int id;
  final Critter who;
  final int paise;
}

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => ShellState();
}

class ShellState extends ConsumerState<Shell> with WidgetsBindingObserver {
  final _troupe = Troupe();
  final _mascot = Actor('chillu', pause: 2.6);
  final _sheet = GlobalKey<AddOverlayState>();
  Place _place = Place.world;
  bool _adding = false;
  _Fed? _undo;
  Timer? _undoTimer;

  // What the add sheet already knows besides the amount.
  Draft _draft = const Draft(paise: 0);
  bool _split = false;
  bool _lend = false;
  int? _focus;

  // The creature that stepped forward, and where from.
  final _scenery = GlobalKey(), _near = GlobalKey<FocusLayerState>();
  ({int id, Rect from})? _held;

  // Past days. The World sleeps while they cover it.
  final _time = GlobalKey<TimeLayerState>();
  bool _away = false, _covered = false;

  // Two fingers anywhere on the World. They are followed outside the usual
  // gestures, so nothing on the island can take them.
  final _fingers = <int, Offset>{};
  double? _span;
  bool _pinched = false;

  double _apart() {
    final p = _fingers.values.toList();
    return (p[0] - p[1]).distance;
  }

  void _down(PointerDownEvent e) {
    if (_fingers.isEmpty) _pinched = false;
    _fingers[e.pointer] = e.localPosition;
    if (_fingers.length != 2 || _place != Place.world || _adding || _held != null) return;
    _span = math.max(40, _apart());
    if (_away) _begin();
  }

  void _begin() {
    _pinched = true;
    final p = _fingers.values.toList();
    _time.currentState?.pinchStart((p[0] + p[1]) / 2);
  }

  void _move(PointerMoveEvent e) {
    if (!_fingers.containsKey(e.pointer)) return;
    _fingers[e.pointer] = e.localPosition;
    final span = _span;
    if (span == null || _fingers.length < 2) return;
    final scale = math.max(20, _apart()) / span;
    if (!_away) {
      // The World itself only shrinks.
      if (scale > .94) return;
      _span = _apart();
      for (final b in _troupe.bodies.values) {
        b.held = false;
      }
      setState(() => _away = true);
      WidgetsBinding.instance.addPostFrameCallback((_) => _span == null ? _time.currentState?.go(1) : _begin());
      return;
    }
    _time.currentState?.pinch(scale);
  }

  void _up(PointerEvent e) {
    _fingers.remove(e.pointer);
    if (_fingers.length < 2 && _span != null) {
      _span = null;
      if (_away) _time.currentState?.pinchEnd();
    }
  }

  void _travel(int level) {
    setState(() => _away = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _time.currentState?.go(level));
  }

  void _return() => setState(() => _away = _covered = false);
  List<Critter> _critters = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final l = ref.read(ledgerProvider).requireValue;
    _teach(l);
    unawaited(_drain());
    Feel.haptics = l.flag('haptics', true);
    Feel.sound = l.flag('sound');
    _order(l);
    final store = AtlasStore.instance;
    // The add sheet must be ready first; the rest can follow.
    unawaited(() async {
      await Future.wait([
        store.warm('chillu', ['idle']),
        store.warm('coin', ['loop']),
        for (final c in _critters.take(4)) store.warm(c.sprite, ['idle', 'eat']),
        store.warm('island', ['loop']),
      ]);
    }());
    _daily();
    Capture.onArrived(_drain);
    Native.onWish(_wish);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mark('usable');
      _wish();
    });
  }

  Future<void> _wish() async {
    final w = await Native.wish();
    if (w == null || !mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
    if (_adding) _sheet.currentState?.close();
    final l = ref.read(ledgerProvider).requireValue;
    switch (w['go']) {
      case 'add':
        final id = int.tryParse(w['cat'] ?? '');
        openAdd(Draft(paise: 0, categoryId: l.category(id) == null ? null : id));
      case 'speak':
        await speak();
      case 'scan':
        await scan();
      case 'image':
        await scan(w['path']);
      case 'unread':
        say(context, 'That photo would not open');
      case 'text':
        await takeText(w['text'] ?? '', source: 'share');
      case 'map':
        setState(() => _place = Place.map);
      case 'flow':
        setState(() => _place = Place.flow);
      case 'garage':
        _push(const GaragePage());
      case 'bills':
        _push(const CommitmentsPage());
      case 'capture':
        _push(const CapturePage());
      case 'episode':
        final now = DateTime.now(), e = episodeOf(l, episodeWeek(Day.from(now), now.hour * 60 + now.minute));
        e == null ? setState(() => _place = Place.flow) : _push(EpisodePage(e));
      case 'tuck':
        _push(const TuckPage());
      case 'eggs':
        await _drain();
        if (mounted && ref.read(ledgerProvider).requireValue.asking.isNotEmpty) _push(const EggsPage());
    }
  }

  /// Brings in what was captured and lets those creatures eat.
  Future<void> _drain() async {
    if (_draining || ref.read(demoProvider)) return;
    _draining = true;
    try {
      final l = ref.read(ledgerProvider).requireValue;
      final fed = await drainInbox(ref.read(storeProvider).requireValue);
      if (!mounted || _adding) return;
      for (final id in fed.toSet().take(3)) {
        final c = l.category(id);
        if (c == null) continue;
        _troupe.of(Critter.of(c)).play('eat');
        Feel.creature(c.creatureId);
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }
    } on PlatformException {
      // The inbox keeps everything until it can be read.
    } finally {
      _draining = false;
    }
    if (!mounted) return;
    final added = await ref.read(storeProvider).requireValue.catchUp();
    if (added.isNotEmpty && mounted) {
      say(context, added.length == 1 ? '${added.single.name} ${Money.format(added.single.paise)} added' : '${added.length} added: ${added.map((a) => a.name).toSet().join(', ')}');
    }
    await guessShops(ref);
  }

  bool _draining = false;
  Timer? _hintTimer;

  /// Capture works while the app is closed, so it needs a copy of what was learned.
  void _teach(Ledger l) {
    _hintTimer?.cancel();
    if (ref.read(demoProvider)) return;
    _hintTimer = Timer(const Duration(milliseconds: 900), () {
      Capture.hints(captureHints(l, Day.from(DateTime.now()))).ignore();
      publishOutside(ref, l).ignore();
    });
  }

  Future<void> _daily() async {
    final store = ref.read(storeProvider).requireValue;
    await store.closeCycles();
    if (mounted) await autoBackup(store, ref.read(deviceProvider.notifier), await ref.read(deviceProvider.future));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s != AppLifecycleState.resumed) return;
    _daily();
    _drain();
    // Widgets may have been added, or a new day begun.
    _teach(ref.read(ledgerProvider).requireValue);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _undoTimer?.cancel();
    _hintTimer?.cancel();
    Capture.onArrived(null);
    Native.onWish(null);
    _troupe.dispose();
    _mascot.dispose();
    super.dispose();
  }

  void _order(Ledger l) {
    final now = DateTime.now();
    final m = l.merchants.values.where((m) => m.name == _draft.merchant).firstOrNull;
    _critters = _draft.type == 'income'
        ? const [Critter.income]
        : [for (final c in likely(l, Day.from(now), now.hour * 60 + now.minute, merchantId: m?.id)) Critter.of(c)];
  }

  // --------------------------------------------------------------- adding

  /// Opens the pad, optionally filled in by paste, share, a widget or voice.
  void openAdd([Draft? draft]) {
    _undoTimer?.cancel();
    setState(() {
      _draft = draft ?? const Draft(paise: 0);
      _split = _lend = false;
      _focus = _draft.categoryId;
      _order(ref.read(ledgerProvider).requireValue);
      _adding = true;
      _undo = null;
    });
  }

  Future<void> _fed(Critter who, int paise) async {
    _undoTimer?.cancel();
    final split = _split, lend = _lend;
    final id = await ref.store.add(_draft.copyWith(paise: paise, categoryId: who.categoryId));
    if (id != null) unawaited(_locate(id, _draft));
    if (!mounted || id == null) return;
    setState(() => _undo = split || lend ? null : _Fed(id, who, paise));
    if (lend) {
      _sheet.currentState?.close();
      await openLend(context, id);
      if (split && mounted) await openEdit(context, id, split: true);
    } else if (split) {
      _sheet.currentState?.close();
      await openEdit(context, id, split: true);
    } else if (!_adding) {
      _startUndo();
    }
  }

  /// Notes where a payment made just now happened, after it is saved.
  Future<void> _locate(int id, Draft d) async {
    final store = ref.store;
    if (ref.read(demoProvider) || !ref.read(ledgerProvider).requireValue.flag('capturePlace')) return;
    if (d.at != null || d.online || d.commitmentId != null || d.type != 'expense') return;
    final f = await whereNow();
    final t = f == null ? null : await store.tx(id);
    if (t == null || t.placeId != null || t.deletedAt != null) return;
    await store.setPlace(id, await store.placeAt(f!.lat, f.lng, accuracy: f.accuracy, label: d.merchant));
  }

  void _closed() {
    setState(() => _adding = false);
    if (_undo != null) _startUndo();
  }

  void _startUndo() {
    final f = _undo!;
    if (f.who.categoryId != null) _troupe.of(f.who).play('happy');
    _undoTimer?.cancel();
    _undoTimer = Timer(const Duration(seconds: 6), () => mounted ? setState(() => _undo = null) : null);
  }

  void _takeBack() {
    Feel.light();
    _undoTimer?.cancel();
    ref.store.undo(_undo!.id);
    setState(() => _undo = null);
  }

  Future<void> _more() async {
    final r = await showPaper<MoreResult>(context, (_) => MoreSheet(_draft, split: _split, lend: _lend));
    if (r == null || !mounted) return;
    setState(() {
      _draft = r.draft;
      _split = r.split;
      _lend = r.lend;
      _focus = r.draft.categoryId;
      _order(ref.read(ledgerProvider).requireValue);
    });
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    if (!mounted) return;
    await takeText(text, source: 'paste');
  }

  /// One amount fills the pad; several ask for one confirmation.
  Future<void> takeText(String text, {required String source}) async {
    // A bank message is full of other numbers; only its first amount counts.
    final bank = looksPrivate(text) ? bankAmount(text) : null;
    final found = bank == null ? draftsOf(text, source) : [Draft(paise: bank, source: source)];
    if (found.isEmpty) return say(context, 'No amount found');
    if (found.length == 1) {
      if (!_adding) return openAdd(found.single);
      setState(() {
        _draft = found.single;
        _focus = _draft.categoryId;
        _order(ref.read(ledgerProvider).requireValue);
      });
      return;
    }
    await confirmAll(found, heard: text);
  }

  /// Spoken or typed payments. Always confirmed, even a single one.
  Future<void> speak() async {
    final r = await showPaper<Said>(context, (_) => const SpeakSheet());
    if (r != null && mounted) await confirmAll(r.found, heard: r.heard);
  }

  /// A bill fills the pad; throwing the coins is the confirmation.
  Future<void> scan([String? shared]) async {
    final b = await scanBill(context, shared);
    if (b == null || !mounted) return;
    final now = DateTime.now(), d = b.day?.date;
    final draft = Draft(
      paise: b.paise ?? 0,
      merchant: b.shop,
      categoryId: b.categoryId,
      at: d == null || b.day == Day.from(now) ? null : DateTime(d.year, d.month, d.day, now.hour, now.minute),
      source: 'bill',
    );
    if (!_adding) {
      openAdd(draft);
    } else {
      setState(() {
        _draft = draft;
        _focus = draft.categoryId;
        _order(ref.read(ledgerProvider).requireValue);
      });
    }
    if (b.paise == null) {
      say(context, 'No total found. Type it');
    } else if (!b.sure) {
      say(context, 'Please check the amount');
    }
  }

  Future<void> confirmAll(List<Draft> found, {String? heard}) async {
    final n = await showPaper<int>(context, (_) => ConfirmSheet(found, heard: heard));
    if (n == null || !mounted) return;
    _sheet.currentState?.close();
    say(context, n == 1 ? 'One added' : '$n added');
  }

  String? get _badge {
    final at = _draft.at;
    final words = [
      if (_draft.type == 'refund') 'Returned',
      if (_draft.merchant.isNotEmpty) _draft.merchant else if (_draft.note.isNotEmpty) _draft.note,
      if (at != null) shortDate(at),
      if (_split) 'Split',
      if (_lend) 'With friends',
    ];
    return words.isEmpty ? null : words.join(' · ');
  }

  // -------------------------------------------------------------- building

  Future<void> _buy([int price = 0]) async {
    final paid = await Navigator.push(context, MaterialPageRoute<int>(builder: (_) => BuyPage(price: price)));
    if (paid != null && mounted) openAdd(Draft(paise: paid));
  }

  void _push(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  Widget _scene(BuildContext context, Place p, Size size, StageClock clock) => switch (p) {
    Place.world => WorldScene(
      size: size,
      clock: clock,
      troupe: _troupe,
      onPull: () => openTimeline(context),
      onSettings: () => _push(const SettingsPage()),
      onEggs: () => _push(const EggsPage()),
      onTuck: () => _push(const TuckPage()),
      onAsk: () => _push(const AskPage()),
      onOpen: (t) => openEdit(context, t.id),
      onBoats: () => _push(const BoatsPage()),
      onBuy: _buy,
      onPast: () => _travel(1),
      focused: _held?.id,
      onFocus: (id, from) => setState(() => _held = id == null ? null : (id: id, from: from)),
      badge: ref.watch(captureProvider).value?.paused(ref.read(ledgerProvider).requireValue, DateTime.now()) ?? false
          ? Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Press(
                label: 'Capture paused. Fix it',
                onTap: () => _push(const CapturePage()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.circular(18), boxShadow: softShadow),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.pause_circle_rounded, size: 18, color: Tint.laterite),
                      const SizedBox(width: 6),
                      Text('Capture paused', style: Type.body(14, weight: 700)),
                    ],
                  ),
                ),
              ),
            )
          : null,
    ),
    Place.map => MapScene(size: size, clock: clock),
    Place.flow => FlowScene(size: size, clock: clock),
    Place.den => DenScene(size: size),
  };

  @override
  Widget build(BuildContext context) {
    ref.listen(ledgerProvider, (_, now) => now.hasValue ? _teach(now.requireValue) : null);
    final l = ref.ledger;
    // Salary, EMIs and bills of a day that starts while the app is open.
    ref.listen(todayProvider, (_, _) => _drain());
    final today = ref.watch(todayProvider);
    final safe = safeToSpend(l, today);
    final hour = DateTime.now().hour;
    final pad = MediaQuery.paddingOf(context);
    final bottom = pad.bottom + 14;
    final quiet = hour >= 17 && l.spent(l.between(today, today)) == 0 && l.txs.isNotEmpty;
    return PopScope(
      canPop: !_adding && _held == null && !_away && _place == Place.world,
      onPopInvokedWithResult: (done, _) {
        if (!done && _held != null) return _near.currentState?.close();
        if (!done && !_adding && _away) return _time.currentState?.back();
        if (done || (!_adding && _place == Place.flow && FlowScene.deep)) return;
        _adding ? _sheet.currentState?.close() : setState(() => _place = Place.world);
      },
      child: Material(
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              // The world rests while the sheet is in front.
              Positioned.fill(
                child: TickerMode(
                  enabled: !_adding && _held == null,
                  child: ExcludeSemantics(
                    excluding: _adding || _held != null,
                    child: RepaintBoundary(
                      key: _scenery,
                      child: Stack(
                      children: [
                        Positioned.fill(
                          child: Listener(
                            behavior: HitTestBehavior.translucent,
                            onPointerDown: _down,
                            onPointerMove: _move,
                            onPointerUp: _up,
                            onPointerCancel: _up,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Offstage(
                                    offstage: _covered,
                                    child: TickerMode(
                                      enabled: !_covered,
                                      child: ExcludeSemantics(
                                        excluding: _away,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.translucent,
                                          onVerticalDragEnd: _place != Place.world
                                              ? null
                                              : (d) => !_pinched && (d.primaryVelocity ?? 0) < -500 ? openTimeline(context) : null,
                                          child: Stage(place: _place, sky: SkyMood(hour, weatherOf(l, safe, today), glow: quiet), builder: _scene),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (_away)
                                  Positioned.fill(
                                    child: TimeLayer(
                                      key: _time,
                                      island: WorldScene.islandIn(box.biggest),
                                      onClosed: _return,
                                      onCovered: (v) => setState(() => _covered = v),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: bottom,
                          child: NavBar(place: _place, mascot: _mascot, onPlace: (p) {
                            if (_away && p == Place.world) return _time.currentState?.home();
                            setState(() {
                              _place = p;
                              _away = _covered = false;
                            });
                          }, onAdd: openAdd),
                        ),
                      ],
                    ),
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
                    child: _undo == null || _adding ? const SizedBox.shrink() : _UndoPill(key: ValueKey(_undo!.id), fed: _undo!, onUndo: _takeBack),
                  ),
                ),
              ),
              if (_held case final h?)
                Positioned.fill(
                  child: FocusLayer(
                    key: _near,
                    id: h.id,
                    actor: _troupe.of(Critter.of(l.category(h.id)!)),
                    from: h.from,
                    scene: () => _scenery.currentContext?.findRenderObject() as RenderRepaintBoundary?,
                    onClosed: () => setState(() => _held = null),
                    onFeed: () {
                      setState(() => _held = null);
                      openAdd(Draft(paise: 0, categoryId: h.id));
                    },
                  ),
                ),
              if (_adding)
                Positioned.fill(
                  child: AddOverlay(
                    key: _sheet,
                    origin: Offset(box.maxWidth / 2, box.maxHeight - bottom - NavBar.coin * .56),
                    critters: _critters,
                    startPaise: _draft.paise,
                    focus: _focus,
                    badge: _badge,
                    tools: [
                      AddTool(Icons.mic_rounded, 'Speak', speak),
                      AddTool(Icons.photo_camera_rounded, 'Bill photo', scan),
                      AddTool(Icons.content_paste_rounded, 'Paste', _paste),
                      AddTool(Icons.more_horiz_rounded, 'More', _more),
                    ],
                    onFed: _fed,
                    onClosed: _closed,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UndoPill extends StatelessWidget {
  const _UndoPill({super.key, required this.fed, required this.onUndo});

  final _Fed fed;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Undo ${Money.format(fed.paise)} ${fed.who.label}',
    excludeSemantics: true,
    onTap: onUndo,
    child: GestureDetector(excludeFromSemantics: true, 
      onTap: onUndo,
      child: Container(
        height: 52,
        padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
        decoration: BoxDecoration(
          color: Tint.paper,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [BoxShadow(color: fed.who.color.withValues(alpha: .30), blurRadius: 20, offset: const Offset(4, 8))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Face(fed.who, size: 34),
            const SizedBox(width: 8),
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
