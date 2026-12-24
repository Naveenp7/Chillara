import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../core/store.dart';
import '../../creatures/critter.dart';
import '../../engine/ledger.dart';
import '../timeline/pickers.dart';

/// Several payments found in one go. Nothing is saved until the button.
/// Returns how many were saved.
class ConfirmSheet extends ConsumerStatefulWidget {
  const ConfirmSheet(this.found, {super.key, this.heard});

  final List<Draft> found;

  /// The words they came from, so a mistake is easy to see.
  final String? heard;

  @override
  ConsumerState<ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends ConsumerState<ConfirmSheet> {
  late final _items = [...widget.found];
  bool _busy = false;

  Critter _who(Ledger l, Draft d) {
    if (d.type == 'income') return Critter.income;
    final c = l.category(d.categoryId);
    return c == null ? Critter.egg : Critter.of(c);
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Right?', style: Type.display(28)),
        if (widget.heard != null) Text('“${widget.heard}”', style: Type.body(14, color: Tint.inkSoft)),
        const SizedBox(height: 6),
        for (var i = 0; i < _items.length; i++)
          Row(
            children: [
              Press(
                label: 'Change creature, ${_who(l, _items[i]).label}',
                onTap: () => showPaper<void>(
                  context,
                  (c) => CreatureGrid(
                    categories: [for (final x in l.categories) if (x.adopted) x],
                    chosen: _items[i].categoryId,
                    onPick: (x) {
                      Navigator.pop(c);
                      setState(() => _items[i] = _items[i].copyWith(categoryId: x.id, type: 'expense'));
                    },
                  ),
                ),
                child: Padding(padding: const EdgeInsets.all(6), child: Face(_who(l, _items[i]), size: 52)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_items[i].merchant.isEmpty ? _who(l, _items[i]).label : _items[i].merchant, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(16, weight: 700)),
                    if (_items[i].note.isNotEmpty) Text(_items[i].note, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(13, color: Tint.inkSoft)),
                  ],
                ),
              ),
              Text(Money.format(_items[i].paise), style: Type.display(22)),
              IconButton(tooltip: 'Leave out', icon: const Icon(Icons.close_rounded, color: Tint.inkSoft), onPressed: () => setState(() => _items.removeAt(i))),
            ],
          ),
        const SizedBox(height: 14),
        ToyButton(
          _items.length < 2 ? 'Add' : 'Add ${_items.length}',
          busy: _busy,
          onTap: _items.isEmpty
              ? null
              : () async {
                  setState(() => _busy = true);
                  final store = ref.store;
                  for (final d in _items) {
                    // Without a creature it becomes a Mystery Egg, not a guess.
                    await store.add(d.copyWith(ask: d.type != 'income' && d.categoryId == null));
                  }
                  if (context.mounted) Navigator.pop(context, _items.length);
                },
        ),
      ],
    );
  }
}
