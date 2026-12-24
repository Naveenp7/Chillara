import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../core/store.dart';
import '../../creatures/critter.dart';
import '../../engine/day.dart';
import '../../engine/ledger.dart';
import 'edit.dart';
import 'pickers.dart';

Future<void> openTimeline(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  barrierColor: const Color(0x40203040),
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: .72,
    maxChildSize: .97,
    minChildSize: .35,
    snap: true,
    snapSizes: const [.72],
    builder: (_, scroll) => TimelineSheet(scroll: scroll),
  ),
);

bool matches(Ledger l, Tx t, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final paise = parsePaise(q);
  if (paise != null && (t.amountPaise == paise || '${t.amountPaise ~/ 100}'.startsWith(q))) return true;
  final cats = [for (final k in {t.categoryId, for (final s in l.splitsOf(t.id)) s.categoryId}) l.category(k)];
  return [
    l.merchantName(t),
    t.note,
    t.type,
    shortDate(t.day.date),
    l.places[t.placeId]?.label ?? '',
    for (final c in cats) ...[c?.name ?? 'mystery', c?.creatureName ?? ''],
  ].any((s) => s.toLowerCase().contains(q));
}

class TimelineSheet extends ConsumerStatefulWidget {
  const TimelineSheet({super.key, required this.scroll, this.filter});

  final ScrollController scroll;

  /// Limits the list, for example to one category from the river.
  final bool Function(Tx)? filter;

  @override
  ConsumerState<TimelineSheet> createState() => _TimelineSheetState();
}

class _TimelineSheetState extends ConsumerState<TimelineSheet> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final today = ref.watch(todayProvider);
    final list = [for (final t in l.txs) if ((widget.filter?.call(t) ?? true) && matches(l, t, _search.text)) t];
    // Day headers mixed with their payments, newest first.
    final rows = <Object>[];
    final totals = <int, int>{};
    int? day;
    for (final t in list) {
      if (t.day != day) rows.add(day = t.day);
      rows.add(t);
      totals[t.day] = (totals[t.day] ?? 0) + t.effect * t.amountPaise;
    }
    return Container(
      decoration: const BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.vertical(top: Radius.circular(36))),
      clipBehavior: Clip.antiAlias,
      child: ListView.builder(
        controller: widget.scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20, 12, 20, 30 + MediaQuery.viewInsetsOf(context).bottom),
        itemCount: rows.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Column(
              children: [
                Container(width: 44, height: 5, decoration: BoxDecoration(color: const Color(0x331F2A37), borderRadius: BorderRadius.circular(3))),
                const SizedBox(height: 10),
                Field('Search', controller: _search, onChanged: (_) => setState(() {})),
              ],
            );
          }
          if (i == rows.length + 1) {
            return rows.isNotEmpty
                ? const SizedBox(height: 20)
                : Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Column(
                      children: [
                        const Face(Critter.income, size: 110),
                        const SizedBox(height: 14),
                        Text(_search.text.isEmpty ? 'Nothing here yet' : 'No match', style: Type.display(22)),
                      ],
                    ),
                  );
          }
          final r = rows[i - 1];
          if (r is Tx) return TxRow(key: ValueKey(r.id), l: l, t: r);
          final d = Day(r as int);
          return Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(header: true, child: Text(dayWord(d, today, d.date), style: Type.body(14, color: Tint.inkSoft, weight: 800))),
                ),
                if (totals[r] != 0) Text(Money.format(totals[r]!), style: Type.body(14, color: Tint.inkSoft, weight: 800)),
              ],
            ),
          );
        },
      ),
    );
  }
}

Critter critterFor(Ledger l, Tx t) {
  if (t.type == 'income' || t.type == 'transfer') return Critter.income;
  final c = l.category(t.categoryId);
  return c == null ? Critter.egg : Critter.of(c);
}

class TxRow extends ConsumerWidget {
  const TxRow({super.key, required this.l, required this.t, this.swipe = true});

  final Ledger l;
  final Tx t;
  final bool swipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final who = critterFor(l, t);
    final name = l.merchantName(t);
    final split = l.splitsOf(t.id).isNotEmpty;
    final kind = switch (t.type) {
      'income' => 'Income',
      'refund' => 'Returned, ${who.label}',
      'transfer' => 'Own account',
      _ => split ? 'Split' : (t.status == 'ask' ? 'Needs a creature' : who.label),
    };
    final title = name.isEmpty ? (t.note.isEmpty ? kind : t.note) : name;
    final sub = [if (title != kind) kind, clock(t.minute)].join(' · ');
    final plus = t.type == 'income' || t.type == 'refund';
    final row = Press(
      label: '$title, $kind, ${Money.format(t.amountPaise)}, ${clock(t.minute)}',
      depth: .02,
      onTap: () => openEdit(context, t.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Face(who, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(16, weight: 700)),
                  Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(13, color: Tint.inkSoft)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .36),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('${plus ? '+' : ''}${Money.format(t.amountPaise)}', style: Type.display(19, color: plus ? const Color(0xFF0B7F79) : Tint.ink)),
              ),
            ),
          ],
        ),
      ),
    );
    if (!swipe) return row;
    return Dismissible(
      key: ValueKey('d${t.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(color: Tint.laterite, borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.delete_rounded, color: Tint.paper),
      ),
      onDismissed: (_) => deleteTx(context, ref.store, t),
      child: row,
    );
  }
}

/// Deletes at once and offers a way back.
Future<void> deleteTx(BuildContext context, Store store, Tx t) async {
  Feel.thud();
  final messenger = Overlay.of(context, rootOverlay: true).context;
  await store.remove(t.id);
  if (messenger.mounted) say(messenger, 'Deleted ${Money.format(t.amountPaise)}', action: 'Undo', onAction: () => store.restore(t.id));
}
