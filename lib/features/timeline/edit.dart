import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../creatures/critter.dart';
import '../../engine/day.dart';
import '../../engine/friends.dart';
import '../../engine/insights.dart';
import '../../engine/ledger.dart';
import '../boats/lend_sheet.dart';
import 'pickers.dart';
import 'timeline.dart';

Future<void> openEdit(BuildContext context, int id, {bool split = false}) =>
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => EditPage(id, startSplit: split)));

/// Everything about one payment. Saves when the button is pressed.
class EditPage extends ConsumerStatefulWidget {
  const EditPage(this.id, {super.key, this.startSplit = false});

  final int id;
  final bool startSplit;

  @override
  ConsumerState<EditPage> createState() => _EditPageState();
}

class _EditPageState extends ConsumerState<EditPage> {
  late final Tx _old = ref.read(ledgerProvider).requireValue.txs.firstWhere((t) => t.id == widget.id);
  late final _l0 = ref.read(ledgerProvider).requireValue;
  late final _amount = TextEditingController(text: plainRupees(_old.amountPaise));
  late final _merchant = TextEditingController(text: _l0.merchantName(_old));
  late final _note = TextEditingController(text: _old.note);
  late String _type = _old.type;
  late int? _cat = _old.categoryId;
  late int? _commitment = _old.commitmentId;
  late int? _place = _old.placeId;
  late DateTime _at = DateTime.fromMillisecondsSinceEpoch(_old.occurredAt + _old.tzOffset * 60000, isUtc: true);
  late final Map<int, TextEditingController> _parts = {for (final s in _l0.splitsOf(_old.id)) s.categoryId: TextEditingController(text: plainRupees(s.amountPaise))};
  late bool _splitting = _parts.isNotEmpty || widget.startSplit;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_amount, _merchant, _note, ..._parts.values]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _paise => parsePaise(_amount.text);
  int get _partSum => _parts.values.fold(0, (s, c) => s + (parsePaise(c.text) ?? 0));

  Future<void> _save() async {
    final paise = _paise;
    if (paise == null || paise == 0) return setState(() => _error = 'Enter an amount');
    if (_splitting && _partSum > paise) return setState(() => _error = 'Parts are more than the total');
    final lent = _l0.debts.isEmpty ? 0 : ref.read(ledgerProvider).requireValue.debts.where((d) => d.transactionId == _old.id).fold(0, (s, d) => s + d.amountPaise);
    if (_type == 'expense' && lent > paise) return setState(() => _error = 'Friends owe more than this');
    setState(() => _busy = true);
    final store = ref.store;
    final spends = _type == 'expense' || _type == 'refund';
    // Keep the original offset, so the wall clock shown is the one stored.
    final at = _at.millisecondsSinceEpoch - _old.tzOffset * 60000;
    await store.edit(
      _old.id,
      TransactionsCompanion(
        amountPaise: Value(paise),
        type: Value(_type),
        direction: Value(_type == 'expense' || (_type == 'transfer' && _old.direction == 'out') ? 'out' : 'in'),
        categoryId: Value(spends ? _cat : null),
        merchantId: Value(await store.merchantId(_merchant.text)),
        note: Value(_note.text.trim()),
        occurredAt: Value(at),
        commitmentId: Value(_type == 'expense' ? _commitment : null),
        placeId: Value(_place),
        status: Value(spends && _cat == null ? 'ask' : 'done'),
      ),
    );
    if (spends && _cat != null && (_cat != _old.categoryId || _old.status == 'ask')) await store.categorise(_old.id, _cat!);
    await store.split(_old.id, {
      if (_splitting && spends)
        for (final e in _parts.entries)
          if ((parsePaise(e.value.text) ?? 0) > 0 && e.key != _cat) e.key: parsePaise(e.value.text)!,
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final spends = _type == 'expense' || _type == 'refund';
    final cats = [for (final c in l.categories) if (c.adopted || c.id == _cat) c];
    final now = DateTime.now();
    final unusual = isUnusual(l, _old);
    return PaperPage(
      title: Money.format(_paise ?? 0),
      trailing: Dot(
        Icons.delete_rounded,
        label: 'Delete',
        ink: Tint.laterite,
        onTap: () async {
          final nav = Navigator.of(context);
          await deleteTx(context, ref.store, _old);
          nav.pop();
        },
      ),
      footer: ToyButton('Save', busy: _busy, onTap: _save),
      children: [
        if (unusual)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('Bigger than usual here', style: Type.body(14, color: Tint.laterite, weight: 700)),
          ),
        Field('Amount', controller: _amount, number: true, prefix: '₹ ', error: _error, onChanged: (_) => setState(() => _error = null)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (k, t) in const [('expense', 'Spent'), ('income', 'Income'), ('refund', 'Returned'), ('transfer', 'Own account')])
              Pebble(t, on: _type == k, onTap: () => setState(() => _type = k)),
          ],
        ),
        if (spends) ...[
          const SizedBox(height: 12),
          Paper(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
            child: CreatureGrid(categories: cats, chosen: _cat, onPick: (c) => setState(() => _cat = c.id)),
          ),
        ],
        Field('Shop or person', controller: _merchant),
        Field('Note', controller: _note),
        Paper(
          child: Column(
            children: [
              Line(
                'Date',
                value: dayWord(Day.from(_at), ref.watch(todayProvider), _at),
                onTap: () async {
                  final d = await pickDate(context, DateTime(_at.year, _at.month, _at.day).isAfter(now) ? now : _at);
                  if (d != null) setState(() => _at = DateTime.utc(d.year, d.month, d.day, _at.hour, _at.minute));
                },
              ),
              Line(
                'Time',
                value: clock(_at.hour * 60 + _at.minute),
                onTap: () async {
                  final t = await pickTime(context, TimeOfDay(hour: _at.hour, minute: _at.minute));
                  if (t != null) setState(() => _at = DateTime.utc(_at.year, _at.month, _at.day, t.hour, t.minute));
                },
              ),
              if (l.places.isNotEmpty)
                Line('Place', value: l.places[_place]?.label ?? 'None', onTap: () async {
                  final p = await pickPlace(context, l);
                  if (p != null) setState(() => _place = p == 0 ? null : p);
                }),
              if (l.commitments.isNotEmpty && _type == 'expense')
                Line('EMI or bill', value: l.commitments.where((c) => c.id == _commitment).firstOrNull?.name ?? 'None', onTap: () async {
                  final c = await showPaper<int>(
                    context,
                    (c) => Column(
                      children: [
                        Line('None', onTap: () => Navigator.pop(c, 0)),
                        for (final m in l.commitments) Line(m.name, value: Money.format(m.amountPaise), onTap: () => Navigator.pop(c, m.id)),
                      ],
                    ),
                  );
                  if (c != null) setState(() => _commitment = c == 0 ? null : c);
                }),
              if (_type == 'expense' && _old.type == 'expense')
                Line(
                  'Friends owe me',
                  value: switch (l.debts.where((d) => d.transactionId == _old.id && d.closedDay == null).fold(0, (s, d) => s + leftOf(l, d))) {
                    0 => 'None',
                    final v => Money.format(v),
                  },
                  onTap: () => openLend(context, _old.id),
                ),
              if (spends) Toggle('Split', on: _splitting, onChanged: (v) => setState(() => _splitting = v)),
            ],
          ),
        ),
        if (spends && _splitting)
          Paper(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in _parts.entries)
                  Row(
                    children: [
                      Face(Critter.of(l.category(e.key)!), size: 40),
                      const SizedBox(width: 12),
                      Expanded(child: Field(l.category(e.key)!.name, controller: e.value, number: true, prefix: '₹ ', onChanged: (_) => setState(() => _error = null))),
                      IconButton(tooltip: 'Remove part', icon: const Icon(Icons.close_rounded, color: Tint.inkSoft), onPressed: () => setState(() => _parts.remove(e.key)?.dispose())),
                    ],
                  ),
                Line(
                  'Add part',
                  value: 'Rest: ${Money.format(((_paise ?? 0) - _partSum).clamp(0, 1 << 50))}',
                  onTap: () => showPaper<void>(
                    context,
                    (c) => CreatureGrid(
                      categories: [for (final x in cats) if (x.id != _cat && !_parts.containsKey(x.id)) x],
                      onPick: (x) {
                        Navigator.pop(c);
                        setState(() => _parts[x.id] = TextEditingController());
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Returns a place id, 0 for none, null when closed.
Future<int?> pickPlace(BuildContext context, Ledger l) {
  final named = [for (final p in l.places.values) if (p.label.isNotEmpty) p]..sort((a, b) => a.label.compareTo(b.label));
  return showPaper<int>(
    context,
    (c) => Column(
      children: [
        Line('None', onTap: () => Navigator.pop(c, 0)),
        for (final p in named) Line(p.label, onTap: () => Navigator.pop(c, p.id)),
      ],
    ),
  );
}
