import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../core/store.dart';
import '../../creatures/critter.dart';
import '../../engine/day.dart';
import '../timeline/edit.dart' show pickPlace;
import '../timeline/pickers.dart';
import '../timeline/timeline.dart' show critterFor;

class MoreResult {
  const MoreResult(this.draft, {this.split = false, this.lend = false});

  final Draft draft;
  final bool split;
  final bool lend;
}

/// The less common details: date, note, place, split, income, return, repeat.
class MoreSheet extends ConsumerStatefulWidget {
  const MoreSheet(this.draft, {super.key, this.split = false, this.lend = false});

  final Draft draft;
  final bool split;
  final bool lend;

  @override
  ConsumerState<MoreSheet> createState() => _MoreSheetState();
}

class _MoreSheetState extends ConsumerState<MoreSheet> {
  late Draft _d = widget.draft;
  late int? _place = widget.draft.placeId;
  late bool _split = widget.split;
  late bool _lend = widget.lend;
  late final _who = TextEditingController(text: widget.draft.merchant);
  late final _note = TextEditingController(text: widget.draft.note);

  @override
  void dispose() {
    _who.dispose();
    _note.dispose();
    super.dispose();
  }

  Draft get _result => Draft(paise: _d.paise, type: _d.type, categoryId: _d.categoryId, merchant: _who.text.trim(), note: _note.text.trim(), at: _d.at, source: _d.source, placeId: _place);

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final today = ref.watch(todayProvider);
    // The latest three different payments, ready to repeat.
    final seen = <Object>{};
    final again = [
      for (final t in l.txs)
        if (t.type == 'expense' && t.commitmentId == null && t.categoryId != null && seen.length < 3 && seen.add((t.merchantId, t.categoryId, t.amountPaise))) t,
    ];
    final at = _d.at ?? DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (k, t) in const [('expense', 'Spent'), ('income', 'Income'), ('refund', 'Returned')]) Pebble(t, on: _d.type == k, onTap: () => setState(() => _d = _d.copyWith(type: k))),
          ],
        ),
        Line(
          'Date',
          value: dayWord(Day.from(at), today, at),
          onTap: () async {
            final d = await pickDate(context, at);
            if (d != null) setState(() => _d = _d.copyWith(at: DateTime(d.year, d.month, d.day, at.hour, at.minute)));
          },
        ),
        if (l.places.values.any((p) => p.label.isNotEmpty))
          Line('Place', value: l.places[_place]?.label ?? 'None', onTap: () async {
            final p = await pickPlace(context, l);
            if (p != null) setState(() => _place = p == 0 ? null : p);
          }),
        Field('Shop or person', controller: _who),
        Field('Note', controller: _note),
        if (_d.type != 'income') Toggle('Split after adding', on: _split, onChanged: (v) => setState(() => _split = v)),
        if (_d.type == 'expense') Toggle('Friends owe me a part', on: _lend, onChanged: (v) => setState(() => _lend = v)),
        if (again.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.only(top: 6, bottom: 6), child: Text('Again', style: Type.body(14, color: Tint.inkSoft, weight: 800))),
          Row(
            children: [
              for (final t in again)
                Expanded(
                  child: Press(
                    label: 'Repeat ${Money.format(t.amountPaise)} ${critterFor(l, t).label} ${l.merchantName(t)}',
                    onTap: () => Navigator.pop(context, MoreResult(Draft(paise: t.amountPaise, categoryId: t.categoryId, merchant: l.merchantName(t)))),
                    child: Column(
                      children: [
                        Face(critterFor(l, t), size: 46),
                        const SizedBox(height: 6),
                        Text(Money.format(t.amountPaise), style: Type.display(17)),
                        Text(l.merchantName(t), maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(12, color: Tint.inkSoft)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        ToyButton('Done', onTap: () => Navigator.pop(context, MoreResult(_result, split: _split, lend: _lend && _d.type == 'expense'))),
      ],
    );
  }
}
