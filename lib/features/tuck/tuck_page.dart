import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../core/treats.dart';
import '../../creatures/actor.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/safe.dart';
import '../timeline/eggs.dart';
import '../world/stage.dart';

/// Twenty quiet seconds: look at today, say good night, open one small egg.
class TuckPage extends ConsumerStatefulWidget {
  const TuckPage({super.key});

  @override
  ConsumerState<TuckPage> createState() => _TuckPageState();
}

class _TuckPageState extends ConsumerState<TuckPage> with SingleTickerProviderStateMixin {
  late final _crack = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final List<(Critter, Actor)> _beds;
  int _step = 0;
  bool _again = false;
  Surprise? _inside;

  @override
  void initState() {
    super.initState();
    final l = ref.read(ledgerProvider).requireValue;
    final today = ref.read(todayProvider);
    _again = l.reviews.contains(today);
    final ate = {for (final t in l.between(today, today)) ...l.shares(t).keys.whereType<int>()};
    final who = [for (final c in l.categories) if (ate.contains(c.id)) Critter.of(c)];
    if (who.isEmpty) who.addAll([for (final c in l.categories) if (c.adopted) Critter.of(c)].take(3));
    _beds = [for (final c in who.take(5)) (c, Actor(c.sprite))];
  }

  @override
  void dispose() {
    _crack.dispose();
    for (final (_, a) in _beds) {
      a.dispose();
    }
    super.dispose();
  }

  Future<void> _sleep() async {
    for (final (i, (c, a)) in _beds.indexed) {
      if (i > 0) await Future<void>.delayed(const Duration(milliseconds: 140));
      if (!mounted) return;
      a.settle('sleepy');
      Feel.creature(c.sprite);
    }
    await ref.store.tuckIn();
    if (!mounted) return;
    setState(() => _step = _again ? 2 : 1);
  }

  Future<void> _open() async {
    if (_crack.isAnimating || _inside != null) return;
    final l = ref.read(ledgerProvider).requireValue, today = ref.read(todayProvider);
    Feel.thud();
    Feel.play('wood');
    final fact = factTonight(l, today);
    final treat = fact ? null : await ref.store.giveTreat('egg');
    if (!mounted) return;
    if (!calm(context)) await _crack.forward();
    if (!mounted) return;
    Feel.creature('chillu');
    setState(() => _inside = (treat: treat, fact: fact || treat == null ? factOf(l, today) : null));
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final today = ref.watch(todayProvider);
    final spent = l.spent(l.between(today, today));
    final w = MediaQuery.sizeOf(context).width;
    final eggs = l.asking.length;
    return Scaffold(
      body: CustomPaint(
        painter: const SkyPainter(SkyMood(22, Weather.sunny)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            child: Column(
              children: [
                Align(alignment: Alignment.centerLeft, child: Dot(Icons.close_rounded, label: 'Close', onTap: () => Navigator.pop(context))),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        child: _step == 1 ? _eggView(w) : _today(spent, w, _step == 2),
                      ),
                    ),
                  ),
                ),
                if (_step == 0 && eggs > 0)
                  SoftButton(eggs == 1 ? 'One mystery left' : '$eggs mysteries left', color: Tint.ink, onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const EggsPage()))),
                if (_step == 0) ToyButton('Tuck in', onTap: _sleep),
                if (_step == 2 || _inside != null) ToyButton('Good night', onTap: () => Navigator.pop(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _today(int spent, double w, bool asleep) => Column(
    key: ValueKey(asleep),
    children: [
      Text(asleep ? 'All asleep' : (spent == 0 ? 'A free day' : 'Today'), style: Type.display(30)),
      if (!asleep) Text(Money.format(spent), style: Type.display(54)),
      const SizedBox(height: 20),
      Wrap(
        alignment: WrapAlignment.center,
        children: [for (final (c, a) in _beds) CreatureView(a, size: math.min(170, w * .44), shadow: c.color, tint: c.tint)],
      ),
    ],
  );

  Widget _eggView(double w) {
    final i = _inside;
    if (i != null) {
      return Column(
        key: const ValueKey('inside'),
        children: [
          TweenAnimationBuilder(
            tween: Tween(begin: calm(context) ? 1.0 : .2, end: 1.0),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: i.treat != null ? SpriteFrame(i.treat!.sprite, width: 230) : const Face(Critter.income, size: 170),
          ),
          const SizedBox(height: 18),
          Text(i.treat?.label ?? i.fact ?? 'Sleep well', textAlign: TextAlign.center, style: Type.display(i.treat != null ? 32 : 26)),
          if (i.treat != null) Text(i.treat!.hat ? 'It is in your Den' : 'It is in your World', style: Type.body(16, color: Tint.inkSoft)),
        ],
      );
    }
    return Press(
      key: const ValueKey('egg'),
      label: 'Open tonight\'s egg',
      onTap: _open,
      child: AnimatedBuilder(
        animation: _crack,
        builder: (_, child) {
          final t = _crack.value;
          return Transform.rotate(
            angle: math.sin(t * 40) * .16 * t,
            alignment: Alignment.bottomCenter,
            child: Transform.scale(scale: 1 + .12 * t, child: child),
          );
        },
        child: Column(children: [const Face(Critter.egg, size: 220), const SizedBox(height: 10), Text('Tap it', style: Type.display(26))]),
      ),
    );
  }
}
