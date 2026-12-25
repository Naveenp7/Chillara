import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../engine/friends.dart';
import 'boat_view.dart';

/// Who was part of one payment, and what each owes. Starts with equal shares.
Future<bool> openLend(BuildContext context, int txId) async => await showPaper<bool>(context, (_) => LendSheet(txId)) ?? false;

class _Share {
  _Share(this.name, int paise, {this.own = false}) : text = TextEditingController(text: paise == 0 ? '' : plainRupees(paise));

  final String name;
  final TextEditingController text;

  /// Typed by hand, so equal splitting leaves it alone.
  bool own;
  int get paise => parsePaise(text.text) ?? 0;
}

class LendSheet extends ConsumerStatefulWidget {
  const LendSheet(this.txId, {super.key});

  final int txId;

  @override
  ConsumerState<LendSheet> createState() => _LendSheetState();
}

class _LendSheetState extends ConsumerState<LendSheet> {
  late final Tx _tx;

  /// Shares that already brought money back, or were let go, stay as they are.
  late final List<Debt> _fixed;
  final _shares = <_Share>[];
  final _name = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final l = ref.read(ledgerProvider).requireValue;
    _tx = l.txs.firstWhere((t) => t.id == widget.txId);
    final mine = [for (final d in l.debts) if (d.transactionId == widget.txId) d];
    bool fixed(Debt d) => d.closedDay != null || l.debtPayments.any((p) => p.debtId == d.id);
    _fixed = [for (final d in mine) if (fixed(d)) d];
    for (final d in mine) {
      if (!fixed(d)) _shares.add(_Share(d.friend, d.amountPaise, own: true));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    for (final s in _shares) {
      s.text.dispose();
    }
    super.dispose();
  }

  int get _taken => _fixed.fold(0, (s, d) => s + d.amountPaise);
  int get _sum => _taken + _shares.fold(0, (s, x) => s + x.paise);

  void _even() {
    final own = _shares.where((s) => s.own).fold(0, (a, s) => a + s.paise), free = [for (final s in _shares) if (!s.own) s];
    final each = equalShare((_tx.amountPaise - _taken - own).clamp(0, _tx.amountPaise), free.length);
    for (final s in free) {
      s.text.text = plainRupees(each);
    }
  }

  void _add(String name) {
    final n = name.trim();
    if (n.isEmpty || _shares.any((s) => s.name.toLowerCase() == n.toLowerCase())) return;
    Feel.light();
    setState(() {
      _shares.add(_Share(n, 0));
      _name.clear();
      _even();
    });
  }

  void _drop(_Share s) => setState(() {
    _shares.remove(s);
    _even();
    WidgetsBinding.instance.addPostFrameCallback((_) => s.text.dispose());
  });

  Future<void> _save() async {
    // A name still in the box counts too.
    _add(_name.text);
    setState(() => _busy = true);
    await ref.store.lend(widget.txId, {for (final s in _shares) if (s.paise > 0) s.name: s.paise});
    if (!mounted) return;
    Feel.play('wood');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, over = _sum > _tx.amountPaise;
    final known = [for (final f in friendsOf(l)) if (!_shares.any((s) => s.name.toLowerCase() == f.toLowerCase())) f].take(6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Who was with you?', style: Type.display(28)),
        Text([Money.format(_tx.amountPaise), if (l.merchantName(_tx).isNotEmpty) l.merchantName(_tx)].join(' · '), style: Type.body(15, color: Tint.inkSoft, weight: 700)),
        const SizedBox(height: 10),
        for (final d in _fixed) Line(d.friend, value: Money.format(d.amountPaise), leading: BoatView(d.friend, width: 48)),
        for (final s in _shares)
          Row(
            key: ObjectKey(s),
            children: [
              BoatView(s.name, width: 64),
              const SizedBox(width: 8),
              Expanded(
                child: Field(s.name, controller: s.text, number: true, prefix: '₹ ', onChanged: (_) => setState(() {
                  s.own = true;
                  _even();
                })),
              ),
              IconButton(tooltip: 'Remove ${s.name}', icon: const Icon(Icons.close_rounded, color: Tint.inkSoft), onPressed: () => _drop(s)),
            ],
          ),
        if (known.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Wrap(spacing: 8, runSpacing: 8, children: [for (final f in known) Pebble(f, on: false, onTap: () => _add(f))]),
          ),
        Row(
          children: [
            Expanded(child: Field("Friend's name", controller: _name, onChanged: (_) => setState(() {}))),
            const SizedBox(width: 10),
            Dot(Icons.add_rounded, label: 'Add friend', color: Tint.gold, onTap: _name.text.trim().isEmpty ? null : () => _add(_name.text)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text(over ? 'More than the bill' : 'Your part', style: Type.body(16, weight: 700, color: over ? const Color(0xFFA63F2A) : Tint.ink))),
            Text(Money.format(over ? _sum - _tx.amountPaise : _tx.amountPaise - _sum), style: Type.display(22, color: over ? const Color(0xFFA63F2A) : Tint.ink)),
          ],
        ),
        const SizedBox(height: 14),
        ToyButton('Send the boats', busy: _busy, onTap: over || (_shares.isEmpty && _name.text.trim().isEmpty && !l.debts.any((d) => d.transactionId == widget.txId)) ? null : _save),
      ],
    );
  }
}
