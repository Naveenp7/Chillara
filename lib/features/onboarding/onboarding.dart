import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/capture.dart';
import '../../core/db/db.dart';
import '../../core/db/seed.dart';
import '../../creatures/actor.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/cycle.dart';
import '../../engine/emi.dart';
import '../../engine/safe.dart';
import '../capture/access_helper.dart';
import '../settings/backup_page.dart' show restoreFirst;
import '../world/stage.dart';
import 'objects.dart';

enum _Step { name, salary, payday, adopt, emi, picks, dream, upi, place, time, hatch }

/// Meeting Chillu. One question at a time; the island grows with every answer.
class Onboarding extends ConsumerStatefulWidget {
  const Onboarding({super.key});

  @override
  ConsumerState<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<Onboarding> with SingleTickerProviderStateMixin {
  late final _drop = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  final _chillu = Actor('chillu', pause: 1.6);
  _Step _step = _Step.name;

  final _name = TextEditingController();
  int _salary = 0;
  int _payday = 1;
  final _adopted = <int>{};
  String? _model;
  final _emi = TextEditingController(), _months = TextEditingController(), _rate = TextEditingController(), _dom = TextEditingController(text: '5');
  final _picks = <int, int>{};
  final _dream = TextEditingController(), _cost = TextEditingController();
  int _minute = 21 * 60;
  bool _opening = false;
  bool _hatched = false, _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _drop.addStatusListener((s) {
      if (s != AnimationStatus.completed) return;
      Feel.thud();
      _chillu.bump(5);
      _chillu.play('happy');
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted && !calm(context) ? _drop.forward() : _drop.value = 1);
  }

  @override
  void dispose() {
    _drop.dispose();
    _chillu.dispose();
    for (final c in [_name, _emi, _months, _rate, _dom, _dream, _cost]) {
      c.dispose();
    }
    super.dispose();
  }

  void _go(_Step s) {
    FocusScope.of(context).unfocus();
    Feel.light();
    _chillu.play('happy');
    setState(() {
      _error = null;
      _step = s;
    });
  }

  void _next() => _go(_Step.values[_step.index + 1]);

  /// Saves the answer of this step, then moves on.
  Future<void> _done() async {
    if (_busy) return;
    final store = ref.store;
    String? wrong;
    _busy = true;
    try {
      switch (_step) {
        case _Step.name:
          if (_name.text.trim().isEmpty) {
            wrong = 'Any name will do';
          } else {
            await store.set('name', _name.text.trim());
          }
        case _Step.salary:
          await store.set('salaryPaise', _salary);
        case _Step.payday:
          await store.set('payday', _payday);
        case _Step.adopt:
          if (_adopted.isNotEmpty) {
            await store.db.transaction(() async {
              for (final c in ref.read(ledgerProvider).requireValue.categories) {
                await (store.db.update(store.db.categories)..where((x) => x.id.equals(c.id))).write(CategoriesCompanion(adopted: Value(_adopted.contains(c.id))));
              }
            });
          }
        case _Step.emi:
          if (_model != null) wrong = await _saveEmi();
        case _Step.picks:
          // Tone of messages, reminder style and the first quest.
          await store.set('quest', _picks[0] == 1 ? 'treat' : 'save');
          await store.set('tone', _picks[1] == 1 ? 'plain' : 'playful');
          await store.set('nudge', _picks[2] != 1);
        case _Step.dream:
          final cost = parsePaise(_cost.text);
          if (_dream.text.trim().isEmpty || cost == null || cost == 0) {
            wrong = 'Needs a name and cost';
          } else {
            final open = ref.read(ledgerProvider).requireValue.goals.where((g) => !g.done).firstOrNull;
            final row = GoalsCompanion(name: Value(_dream.text.trim()), targetPaise: Value(cost), createdDay: Value(ref.read(todayProvider)));
            open == null
                ? await store.db.into(store.db.goals).insert(row)
                : await (store.db.update(store.db.goals)..where((g) => g.id.equals(open.id))).write(row);
          }
        case _Step.upi:
          await _turnOnCapture();
        case _Step.place:
          if (await Capture.ask(const ['ACCESS_COARSE_LOCATION', 'ACCESS_FINE_LOCATION'])) await store.set('capturePlace', true);
        case _Step.time:
          await store.set('reminderMinute', _minute);
          await store.set('reminder', _picks[2] != 1);
        case _Step.hatch:
          await store.set('onboarded', true);
          return;
      }
    } finally {
      _busy = false;
    }
    if (!mounted) return;
    wrong == null ? _next() : setState(() => _error = wrong);
  }

  Future<String?> _saveEmi() async {
    final amount = parsePaise(_emi.text), months = int.tryParse(_months.text), dom = int.tryParse(_dom.text), rate = parseRate(_rate.text);
    if (amount == null || amount == 0) return 'Enter the EMI';
    if (months == null || months < 1 || months > 480) return 'How many months are left?';
    if (dom == null || dom < 1 || dom > 31) return 'Day must be 1 to 31';
    final today = ref.read(todayProvider);
    final rule = 'monthly:$dom';
    final owed = rate == null ? null : balanceFrom(amount, rate, months);
    final l = ref.read(ledgerProvider).requireValue;
    // Coming back to this step edits the same EMI.
    final old = l.commitments.where((c) => c.kind == 'emi').firstOrNull;
    await ref.store.saveCommitment(CommitmentsCompanion(
      id: old == null ? const Value.absent() : Value(old.id),
      kind: const Value('emi'),
      name: Value(switch (_model) { 'scooter' => 'My two-wheeler', 'car' => 'My car', _ => 'My EMI' }),
      amountPaise: Value(amount),
      dueRule: Value(rule),
      startDay: Value(today),
      endDay: Value(owed == null ? dueDays(rule, today, today.plus(31 * (months + 2)))[months - 1] : null),
      outstandingPaise: Value(owed),
      principalPaise: Value(owed),
      rateBp: Value(rate),
      outstandingDay: Value(owed == null ? null : today - 1),
      categoryId: Value(_model == 'item' ? Cat.bills : Cat.vehicle),
      model: Value(_model!),
    ));
    return null;
  }

  Future<void> _turnOnCapture() async {
    final store = ref.store;
    final apps = await Capture.sources();
    await store.set('capture', true);
    await store.set('captureSince', DateTime.now().millisecondsSinceEpoch);
    await store.set('captureApps', apps.map((a) => a.package).join('|'));
    if (apps.isEmpty) await store.set('captureSms', true);
    await Capture.ask(const ['POST_NOTIFICATIONS']);
    final s = await Capture.status();
    if (!mounted || (apps.isEmpty ? s.sms : s.listener)) return;
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => AccessHelper(sms: apps.isEmpty)));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final (title, yes) = switch (_step) {
      _Step.name => ('Hi! I am Chillu. You?', 'That\'s me'),
      _Step.salary => ('Your salary?', 'Next'),
      _Step.payday => ('When is payday?', 'Next'),
      _Step.adopt => ('What do you spend on?', 'Adopt'),
      _Step.emi => ('Any EMIs?', 'Next'),
      _Step.picks => ('Which is more you?', 'Next'),
      _Step.dream => ('What is your dream?', 'Dream it'),
      _Step.upi => ('UPI can feed them', 'Turn on'),
      _Step.place => ('See where money goes', 'Allow location'),
      _Step.time => ('Good night at?', 'Set'),
      _Step.hatch => (_hatched ? 'Hello, ${ref.ledger.settings['name'] ?? 'you'}!' : 'Tap the egg', 'Enter my World'),
    };
    final canSkip = _step != _Step.name && _step != _Step.hatch;
    return PopScope(
      canPop: _step == _Step.name,
      onPopInvokedWithResult: (did, _) => did ? null : _go(_Step.values[_step.index - 1]),
      child: Scaffold(
        body: CustomPaint(
          painter: const SkyPainter(SkyMood(10, Weather.sunny)),
          child: SafeArea(
            child: Column(
              children: [
                _Dots(_step.index),
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  child: SizedBox(height: typing ? 90 : size.height * .25, child: _scene(size, typing)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                  child: Semantics(header: true, liveRegion: true, child: FittedBox(child: Text(title, style: Type.display(32)))),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    transitionBuilder: (c, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(position: Tween(begin: const Offset(.12, 0), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: c),
                    ),
                    child: KeyedSubtree(key: ValueKey(_step), child: _body(size)),
                  ),
                ),
                if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(_error!, style: Type.body(15, color: Tint.laterite, weight: 700))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_step != _Step.hatch || _hatched) ToyButton(yes, onTap: _done),
                      if (canSkip)
                        SoftButton('Later', color: Tint.ink, onTap: _next)
                      else if (!typing && _step == _Step.name)
                        SoftButton(
                          _opening ? 'Opening…' : 'I have a backup',
                          color: Tint.ink,
                          onTap: _opening ? () {} : () => restoreFirst(context, ref.store, (v) => setState(() => _opening = v)),
                        )
                      else if (!typing)
                        const SizedBox(height: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Chillu on a small island that gains land, friends and a dream.
  Widget _scene(Size size, bool typing) {
    final l = ref.ledger;
    final grow = .42 + .58 * _step.index / (_Step.values.length - 1);
    final friends = [for (final c in l.categories) if (_adopted.contains(c.id)) Critter.of(c)].take(4).toList();
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        final w = math.min(size.width * .82, h * 1.28) * grow;
        final chillu = h * .56;
        final floor = h * .56;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (_step.index > _Step.dream.index && l.goals.isNotEmpty)
              Positioned(right: 8, top: 0, child: Opacity(opacity: .7, child: SpriteFrame('island', width: size.width * .22, tint: const Color(0xFFDDEBFA)))),
            if (!typing)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutBack,
                left: (size.width - w) / 2,
                top: floor - w * .44,
                width: w,
                height: w / (1440 / 1240),
                child: FittedBox(child: SpriteFrame('island', width: size.width)),
              ),
            for (final (i, c) in friends.indexed)
              Positioned(left: size.width / 2 + const [-.30, .20, -.42, .32][i] * w - 4, top: floor - 40 + (i < 2 ? 10 : -4), child: Face(c, size: 46)),
            AnimatedBuilder(
              animation: _drop,
              builder: (_, child) {
                // Falls, then one small bounce.
                final t = _drop.value;
                final y = t < .6 ? -1 + (t / .6) * (t / .6) : -.14 * math.sin((t - .6) / .4 * math.pi);
                return Positioned(left: (size.width - chillu * 1.15) / 2, top: floor - chillu * .96 + y * size.height * .5, child: child!);
              },
              child: CreatureView(_chillu, size: chillu * 1.15, shadow: Tint.gold),
            ),
          ],
        );
      },
    );
  }

  Widget _scroll(List<Widget> children) => Center(
    child: SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    ),
  );

  Widget _body(Size size) {
    final l = ref.ledger;
    switch (_step) {
      case _Step.name:
        return _scroll([Field('Your name', controller: _name, onDone: (_) => _done())]);
      case _Step.salary:
        return SalaryDial(paise: _salary, onChanged: (v) => setState(() => _salary = v));
      case _Step.payday:
        return DayRing(day: _payday, onChanged: (v) => setState(() => _payday = v));
      case _Step.adopt:
        return _scroll([
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 8,
            children: [
              for (final c in l.categories)
                Press(
                  label: c.name,
                  selected: _adopted.contains(c.id),
                  onTap: () {
                    Feel.creature(c.creatureId);
                    setState(() => _adopted.contains(c.id) ? _adopted.remove(c.id) : _adopted.add(c.id));
                  },
                  child: SizedBox(
                    width: (size.width - 70) / 4,
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 160),
                              opacity: _adopted.contains(c.id) ? 1 : .55,
                              child: AnimatedSlide(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutBack,
                                offset: Offset(0, _adopted.contains(c.id) ? -.04 : .05),
                                child: Face(Critter.of(c), size: 62),
                              ),
                            ),
                            if (_adopted.contains(c.id))
                              const Positioned(right: 0, top: 0, child: DecoratedBox(decoration: BoxDecoration(color: Tint.backwater, shape: BoxShape.circle), child: Icon(Icons.check_rounded, size: 20, color: Tint.paper))),
                          ],
                        ),
                        Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(12.5, weight: 700)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ]);
      case _Step.emi:
        return _scroll([
          Row(
            children: [
              for (final (k, t) in const [('scooter', 'Two-wheeler'), ('car', 'Car'), ('item', 'Something else')])
                Expanded(
                  child: Press(
                    label: t,
                    selected: _model == k,
                    onTap: () => setState(() => _model = _model == k ? null : k),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.all(4),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(color: _model == k ? const Color(0xFFFFE6A8) : Tint.paper, borderRadius: BorderRadius.circular(22), border: Border.all(color: _model == k ? Tint.ink : const Color(0x141F2A37), width: 2)),
                      child: Column(
                        children: [
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 180),
                            opacity: _model == null || _model == k ? 1 : .5,
                            child: SpriteFrame(k, frame: 10, width: size.width * .25),
                          ),
                          Text(t, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(12.5, weight: 700)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_model != null) ...[
            Field('EMI', controller: _emi, number: true, prefix: '₹ '),
            Row(
              children: [
                Expanded(child: Field('Months left', controller: _months, number: true)),
                const SizedBox(width: 10),
                Expanded(child: Field('Due day', controller: _dom, number: true)),
              ],
            ),
            Field('Interest, if you know', controller: _rate, number: true, suffix: '% a year'),
          ],
        ]);
      case _Step.picks:
        return _scroll([
          for (final (i, (a, b)) in const [('Save a little', 'Enjoy a little'), ('Jokes please', 'Just the facts'), ('Remind me', 'Leave me be')].indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  for (final (k, t) in [(0, a), (1, b)])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SizedBox(
                          height: 62,
                          child: Pebble(t, center: true, on: _picks[i] == k, color: k == 0 ? Tint.gold : const Color(0xFF8FD9D3), onTap: () => setState(() => _picks[i] = k)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ]);
      case _Step.dream:
        return _scroll([Field('A trip, a phone…', controller: _dream), Field('Cost', controller: _cost, number: true, prefix: '₹ ')]);
      case _Step.upi:
        return UpiMagic(who: Critter.of(l.categories[1]));
      case _Step.place:
        return const FoggyMap();
      case _Step.time:
        return SunArc(minute: _minute, onChanged: (v) => setState(() => _minute = v));
      case _Step.hatch:
        return HatchingEgg(
          who: [for (final c in l.categories) if (_adopted.isEmpty || _adopted.contains(c.id)) Critter.of(c)].firstOrNull ?? Critter.income,
          onHatched: () => setState(() => _hatched = true),
        );
    }
  }
}

class _Dots extends StatelessWidget {
  const _Dots(this.at);
  final int at;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Step ${at + 1} of ${_Step.values.length}',
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _Step.values.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: i == at ? 22 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(color: i <= at ? Tint.ink : const Color(0x331F2A37), borderRadius: BorderRadius.circular(4)),
            ),
        ],
      ),
    ),
  );
}
