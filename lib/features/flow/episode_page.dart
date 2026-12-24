import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/ai.dart';
import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/ai/gemini.dart';
import '../../core/ai/guard.dart';
import '../../core/money/money.dart';
import '../../creatures/actor.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/episode.dart';
import '../../engine/ledger.dart';

typedef _Scene = ({Color colour, String over, String big, String under, Critter? who, String? sprite, String clip});

/// The week as five or six cards. Tap right to go on, left to go back.
class EpisodePage extends ConsumerStatefulWidget {
  const EpisodePage(this.e, {super.key});
  final Episode e;

  @override
  ConsumerState<EpisodePage> createState() => _EpisodePageState();
}

class _EpisodePageState extends ConsumerState<EpisodePage> {
  final _pages = PageController();
  int _at = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final store = ref.store;
      await store.set('seen:${widget.e.monday}', true);
      unawaited(_playful());
      if (widget.e.lastQuest?.done ?? false) await store.xp('quest:${widget.e.monday}', null, 20);
    });
  }

  List<String?> _lines = const [];

  /// AI may add one playful line per card. The cards are complete without it.
  Future<void> _playful() async {
    final l = ref.read(ledgerProvider).requireValue, jobs = ref.read(jobsProvider), key = 'lines:${widget.e.monday}';
    final cards = [for (final s in _scenes(l)) [s.over, s.big, s.under].where((x) => x.isNotEmpty).join(': ')];
    if (l.settings[key] case final old?) {
      final kept = (jsonDecode(old) as List).cast<String?>();
      // Figures may have changed since, so old lines are checked again.
      if (kept.length == cards.length && mounted) setState(() => _lines = [for (final (i, x) in kept.indexed) x != null && honest(x, cards[i], longest: 90) ? x : null]);
      return;
    }
    if (jobs == null || !l.flag('aiLines', true)) return;
    try {
      final lines = await jobs.lines(cards);
      if (!mounted) return;
      await ref.store.set(key, jsonEncode(lines));
      if (mounted) setState(() => _lines = lines);
    } on AiTrouble {
      // Nothing is missing without them.
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<_Scene> _scenes(Ledger l) {
    final e = widget.e;
    final up = e.normal != null && e.total > e.normal!;
    return [
      (colour: const Color(0xFFBFE4FF), over: '${shortDate(e.monday.date)} – ${shortDate(e.monday.plus(6).date)}', big: Money.format(e.total), under: compared(e), who: Critter.income, sprite: null, clip: up ? 'idle' : 'happy'),
      if (e.hungriest case final h?) (colour: const Color(0xFFFFE0B0), over: 'Hungriest', big: Money.format(h.paise), under: '${h.category.creatureName} loved this week', who: Critter.of(h.category), sprite: null, clip: 'eat'),
      if (e.biggest case final t?)
        (
          colour: const Color(0xFFFFD0C7),
          over: 'Biggest moment',
          big: Money.format(t.amountPaise),
          under: [if (l.merchantName(t).isNotEmpty) l.merchantName(t), weekdayOf(t.day.weekday)].join(', '),
          who: l.category(t.categoryId) == null ? Critter.egg : Critter.of(l.category(t.categoryId)!),
          sprite: null,
          clip: 'poke',
        ),
      if (e.hottest case final h?)
        (colour: const Color(0xFFCDEFC4), over: 'Hottest place', big: h.place.label.isEmpty ? 'Around home' : h.place.label, under: '${h.visits == 1 ? 'One stop' : '${h.visits} stops'}, ${Money.format(h.paise)}', who: null, sprite: 'map', clip: ''),
      if (e.pattern case final p?) (colour: const Color(0xFFE2D6FA), over: 'Did you know?', big: '', under: p, who: Critter.egg, sprite: null, clip: 'happy'),
      (colour: const Color(0xFFFFF0B8), over: 'A small dare', big: '', under: e.quest.text, who: Critter.income, sprite: null, clip: 'happy'),
    ];
  }

  void _go(int by, int n) {
    final to = _at + by;
    if (to < 0) return;
    if (to >= n) return Navigator.pop(context);
    calm(context) ? _pages.jumpToPage(to) : _pages.animateToPage(to, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final scenes = _scenes(l);
    final pad = MediaQuery.paddingOf(context);
    final next = widget.e.monday.plus(7);
    final taken = l.settings['quest:$next'] == widget.e.quest.code;
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(scenes[_at].colour, Tint.paper, .55)!, scenes[_at].colour])),
        child: Stack(
          children: [
            Positioned.fill(
              child: Row(
                children: [
                  Expanded(child: Semantics(button: true, label: 'Back', child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _go(-1, scenes.length)))),
                  Expanded(flex: 2, child: Semantics(button: true, label: 'Next', child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _go(1, scenes.length)))),
                ],
              ),
            ),
            Positioned.fill(
              child: PageView(
                controller: _pages,
                hitTestBehavior: HitTestBehavior.translucent,
                onPageChanged: (i) => setState(() {
                  _at = i;
                  Feel.light();
                }),
                children: [
                  for (final (i, s) in scenes.indexed)
                    _Card(
                      s,
                      on: i == _at,
                      line: i < _lines.length ? _lines[i] : null,
                      extra: i < scenes.length - 1
                          ? null
                          : Column(
                              children: [
                                if (widget.e.lastQuest case final q?) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(q.done ? 'Last dare: done!' : 'Last dare: next time', style: Type.body(16, color: Tint.inkSoft, weight: 700))),
                                ToyButton(taken ? 'Taken' : 'I will try', onTap: taken ? null : () => ref.store.set('quest:$next', widget.e.quest.code)),
                                SoftButton('Not this week', color: Tint.ink, onTap: () => Navigator.pop(context)),
                              ],
                            ),
                    ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: pad.top + 10,
              child: Row(
                children: [
                  for (var i = 0; i < scenes.length; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(color: i <= _at ? Tint.ink : const Color(0x331F2A37), borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(right: 14, top: pad.top + 26, child: Dot(Icons.close_rounded, label: 'Close', onTap: () => Navigator.pop(context))),
          ],
        ),
      ),
    );
  }
}

String weekdayOf(int d) => const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][d - 1];

class _Card extends StatefulWidget {
  const _Card(this.s, {required this.on, this.extra, this.line});
  final _Scene s;
  final String? line;
  final bool on;
  final Widget? extra;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  late final _actor = widget.s.who == null ? null : Actor(widget.s.who!.sprite, pause: .4);

  @override
  void initState() {
    super.initState();
    if (widget.on) _enter();
  }

  @override
  void didUpdateWidget(_Card old) {
    super.didUpdateWidget(old);
    if (widget.on && !old.on) _enter();
  }

  void _enter() => Future<void>.delayed(const Duration(milliseconds: 260), () => mounted && widget.s.clip != 'idle' ? _actor?.play(widget.s.clip) : null);

  @override
  void dispose() {
    _actor?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s, w = MediaQuery.sizeOf(context).width;
    return IgnorePointer(
      ignoring: widget.extra == null,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 90, 26, 30),
          child: AnimatedSlide(
            duration: Duration(milliseconds: calm(context) ? 0 : 460),
            curve: Curves.easeOutBack,
            offset: Offset(0, widget.on ? 0 : .10),
            child: Column(
              children: [
                Text(s.over, style: Type.body(18, color: Tint.inkSoft, weight: 700)),
                if (s.big.isNotEmpty) FittedBox(child: Text(s.big, style: Type.display(58))),
                SizedBox(
                  height: w * .68,
                  child: Center(child: _actor != null ? CreatureView(_actor, size: w * .72, shadow: s.who!.color, tint: s.who!.tint) : SpriteFrame(s.sprite!, width: w * .6)),
                ),
                Text(s.under, textAlign: TextAlign.center, style: Type.display(28)),
                if (widget.line != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(widget.line!, textAlign: TextAlign.center, style: Type.body(17, color: Tint.inkSoft, weight: 600))),
                if (widget.extra != null) ...[const SizedBox(height: 22), widget.extra!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
