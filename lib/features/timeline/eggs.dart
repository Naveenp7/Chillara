import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/insights.dart';
import '../../engine/ledger.dart';
import 'pickers.dart';
import 'timeline.dart';

/// Payments that need a creature, as a pile of cards.
class EggsPage extends ConsumerStatefulWidget {
  const EggsPage({super.key});

  @override
  ConsumerState<EggsPage> createState() => _EggsPageState();
}

class _EggsPageState extends ConsumerState<EggsPage> with SingleTickerProviderStateMixin {
  late final _fly = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  Offset _drag = Offset.zero, _from = Offset.zero, _to = Offset.zero;

  /// Set aside for now; they come back next time.
  final _later = <int>{};
  bool _all = false;

  @override
  void dispose() {
    _fly.dispose();
    super.dispose();
  }

  Future<void> _away(Offset to, Future<void> Function() then) async {
    if (_fly.isAnimating) return;
    _from = _drag;
    _to = to;
    if (!calm(context)) await _fly.forward(from: 0);
    await then();
    if (!mounted) return;
    _fly.value = 0;
    setState(() {
      _drag = Offset.zero;
      _all = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final today = ref.watch(todayProvider);
    final eggs = [for (final t in l.asking) if (!_later.contains(t.id)) t];
    if (eggs.isEmpty) {
      return PaperPage(
        title: 'All sorted',
        footer: ToyButton('Done', onTap: () => Navigator.pop(context)),
        children: const [SizedBox(height: 90), Center(child: Face(Critter.income, size: 200))],
      );
    }
    final t = eggs.first;
    final store = ref.store;
    final guess = likely(l, today, t.minute, merchantId: t.merchantId);
    final shown = _all ? guess : guess.take(8).toList();
    Future<void> mark(String type) => store.edit(t.id, TransactionsCompanion(type: Value(type), categoryId: const Value(null), status: const Value('done')));

    return PaperPage(
      title: eggs.length == 1 ? 'Who ate this?' : '${eggs.length} mysteries',
      children: [
        SizedBox(
          height: 236,
          child: AnimatedBuilder(
            animation: _fly,
            builder: (context, _) {
              final k = Curves.easeIn.transform(_fly.value);
              final at = _fly.isAnimating ? Offset.lerp(_from, _to, k)! : _drag;
              return Stack(
                alignment: Alignment.center,
                children: [
                  for (var i = math.min(2, eggs.length - 1); i > 0; i--)
                    Transform.translate(offset: Offset(0, i * 11.0), child: Transform.scale(scale: 1 - i * .05, child: _card(l, eggs[i], today, behind: true))),
                  Transform.translate(
                    offset: at,
                    child: Transform.rotate(
                      angle: at.dx / 900,
                      child: Opacity(
                        opacity: _fly.isAnimating ? 1 - k * .7 : 1,
                        child: GestureDetector(
                          onPanUpdate: (d) => setState(() => _drag += d.delta),
                          onPanEnd: (d) {
                            if (_drag.dx.abs() > 90 || d.velocity.pixelsPerSecond.dx.abs() > 700) {
                              _away(Offset(_drag.dx.sign * 500, _drag.dy), () async => _later.add(t.id));
                            } else {
                              setState(() => _drag = Offset.zero);
                            }
                          },
                          child: _card(l, t, today),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (t.direction == 'in')
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToyButton('Income', onTap: () => _away(const Offset(0, 320), () => mark('income'))),
              const SizedBox(height: 10),
              Text('Money returned to', textAlign: TextAlign.center, style: Type.body(15, color: Tint.inkSoft, weight: 700)),
            ],
          ),
        CreatureGrid(
          categories: shown,
          onPick: (c) {
            Feel.creature(c.creatureId);
            _away(const Offset(0, 320), () async {
              if (t.direction == 'in') await store.edit(t.id, const TransactionsCompanion(type: Value('refund')));
              await store.categorise(t.id, c.id);
              final twins = [for (final o in eggs.skip(1)) if (o.merchantId != null && o.merchantId == t.merchantId && o.direction == t.direction) o];
              if (twins.isEmpty || !context.mounted) return;
              say(context, '${twins.length} more from ${l.merchantName(t)}', action: 'Same', onAction: () async {
                for (final o in twins) {
                  await store.categorise(o.id, c.id);
                }
              });
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (!_all && guess.length > 8) SoftButton('More', onTap: () => setState(() => _all = true)),
            SoftButton('Own account', onTap: () => _away(const Offset(0, -320), () => mark('transfer'))),
            SoftButton('Delete', color: Tint.laterite, onTap: () => _away(const Offset(-500, 0), () => deleteTx(context, store, t))),
          ],
        ),
      ],
    );
  }

  Widget _card(Ledger l, Tx t, int today, {bool behind = false}) => Container(
    width: 290,
    height: 210,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: behind ? const Color(0xFFF6F1FA) : Tint.paper, borderRadius: BorderRadius.circular(30), boxShadow: softShadow),
    child: behind
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SpriteFrame('egg', width: 62),
                Text('${t.direction == 'in' ? '+' : ''}${Money.format(t.amountPaise)}', style: Type.display(38)),
                SizedBox(
                  width: 250,
                  child: Text(l.merchantName(t).isEmpty ? 'Unknown' : l.merchantName(t), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: Type.body(17, weight: 700)),
                ),
                Text('${dayWord(t.day, today, t.day.date)}, ${clock(t.minute)}', style: Type.body(14, color: Tint.inkSoft)),
              ],
            ),
          ),
  );
}
