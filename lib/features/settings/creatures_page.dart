import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../creatures/critter.dart';
import '../../engine/insights.dart';

/// Names, monthly plans and which creatures live here.
class CreaturesPage extends ConsumerWidget {
  const CreaturesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger;
    final cycle = l.cycle(ref.watch(todayProvider));
    final custom = l.categories.where((c) => c.custom).length;
    return PaperPage(
      title: 'Creatures & plans',
      footer: custom < 4 ? ToyButton('New creature', onTap: () => showPaper<void>(context, (_) => const CreatureSheet(null))) : null,
      children: [
        for (final c in l.categories)
          Opacity(
            opacity: c.adopted ? 1 : .55,
            child: Paper(
              child: Press(
                depth: .02,
                onTap: () => showPaper<void>(context, (_) => CreatureSheet(c)),
                child: Row(
                  children: [
                    Face(Critter.of(c), size: 54),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.creatureName, style: Type.body(17, weight: 800)),
                          Text(c.name, style: Type.body(14, color: Tint.inkSoft)),
                        ],
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(Money.format(spentOn(l, c.id, cycle)), style: Type.display(19)),
                            Text(c.planPaise == 0 ? 'No plan' : 'of ${Money.format(c.planPaise)}', style: Type.body(13, color: Tint.inkSoft)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class CreatureSheet extends ConsumerStatefulWidget {
  const CreatureSheet(this.old, {super.key});

  final Category? old;

  @override
  ConsumerState<CreatureSheet> createState() => _CreatureSheetState();
}

class _CreatureSheetState extends ConsumerState<CreatureSheet> {
  late final o = widget.old;
  late final _name = TextEditingController(text: o?.creatureName);
  late final _category = TextEditingController(text: o?.name);
  late final _plan = TextEditingController(text: o == null || o!.planPaise == 0 ? '' : plainRupees(o!.planPaise));
  late String _body = o?.creatureId ?? 'blob';
  late int _colour = o?.colour ?? _colours.first;
  late bool _adopted = o?.adopted ?? true;
  String? _error;

  static const _colours = [0xFF7CC8F5, 0xFFB79BEA, 0xFFFF9DB8, 0xFF9BD66B, 0xFFFFC76B, 0xFF6FD6CC, 0xFFF59B7C, 0xFFB9C4D0];

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _plan.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _category.text.trim().isEmpty) return setState(() => _error = 'Needs a name');
    final plan = _plan.text.trim().isEmpty ? 0 : parsePaise(_plan.text);
    if (plan == null) return setState(() => _error = 'Check the amount');
    final db = ref.store.db;
    final row = CategoriesCompanion(
      name: Value(_category.text.trim()),
      creatureName: Value(_name.text.trim()),
      creatureId: Value(_body),
      colour: Value(_colour),
      planPaise: Value(plan),
      adopted: Value(_adopted),
    );
    if (o == null) {
      final n = ref.read(ledgerProvider).requireValue.categories.length;
      await db.into(db.categories).insert(row.copyWith(sort: Value(100 + n), custom: const Value(true)));
    } else {
      await (db.update(db.categories)..where((c) => c.id.equals(o!.id))).write(row);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final spare = o?.custom ?? true;
    final who = Critter(categoryId: 0, label: '', name: '', sprite: _body, color: Color(_colour), spare: Critter.spares.contains(_body));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Face(who, size: 130)),
        if (spare) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final s in Critter.spares)
                Press(
                  label: s,
                  selected: _body == s,
                  onTap: () => setState(() => _body = s),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(border: Border.all(width: 2, color: _body == s ? Tint.ink : Colors.transparent), borderRadius: BorderRadius.circular(18)),
                    child: Face(Critter(categoryId: 0, label: '', name: '', sprite: s, color: Color(_colour), spare: true), size: 44),
                  ),
                ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final (i, c) in _colours.indexed)
                Press(
                  label: 'Colour ${i + 1}',
                  selected: _colour == c,
                  onTap: () => setState(() => _colour = c),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Container(width: 38, height: 38, decoration: BoxDecoration(color: Color(c), shape: BoxShape.circle, border: Border.all(width: 3, color: _colour == c ? Tint.ink : Tint.paper))),
                  ),
                ),
            ],
          ),
        ],
        Field('Creature name', controller: _name),
        Field('Eats', controller: _category),
        Field('Monthly plan', controller: _plan, number: true, prefix: '₹ '),
        if (o != null) Toggle('Lives here', on: _adopted, onChanged: (v) => setState(() => _adopted = v)),
        if (_error != null) Text(_error!, style: Type.body(14, color: Tint.laterite, weight: 700)),
        const SizedBox(height: 12),
        ToyButton('Save', onTap: _save),
      ],
    );
  }
}
