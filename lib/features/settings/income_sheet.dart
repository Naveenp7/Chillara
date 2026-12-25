import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../core/store.dart';
import '../../engine/day.dart';
import '../../engine/ledger.dart';
import '../../engine/safe.dart';
import '../timeline/edit.dart';
import '../timeline/pickers.dart';

/// This cycle's income, and a place to add more than the salary.
class IncomeSheet extends ConsumerStatefulWidget {
  const IncomeSheet({super.key});

  @override
  ConsumerState<IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends ConsumerState<IncomeSheet> {
  final _amount = TextEditingController(), _from = TextEditingController();
  DateTime? _at;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _from.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final paise = parsePaise(_amount.text);
    if (paise == null || paise == 0) return setState(() => _error = 'Enter the amount');
    final d = _at, n = DateTime.now();
    await ref.store.add(Draft(paise: paise, type: 'income', merchant: _from.text.trim(), at: d == null ? null : DateTime(d.year, d.month, d.day, n.hour, n.minute)));
    Feel.play('coin');
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _amount.clear();
      _from.clear();
      _at = _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, today = ref.watch(todayProvider), cycle = l.cycle(today);
    final list = [for (final t in l.inCycle(cycle)) if (t.type == 'income' && t.status == 'done') t];
    final at = _at ?? DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Income', style: Type.display(28)),
        for (final t in list)
          Line(
            '${l.merchantName(t).isNotEmpty ? l.merchantName(t) : t.note.isNotEmpty ? t.note : 'Income'}, ${shortDate(t.day.date)}',
            value: '+${Money.format(t.amountPaise)}',
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => EditPage(t.id))),
          ),
        if (list.length > 1) Line('Together', value: Money.format(incomeIn(l, cycle))),
        const SizedBox(height: 8),
        Text('Extra income', style: Type.body(15, weight: 800)),
        Field('Amount', controller: _amount, number: true, prefix: '₹ '),
        Field('From', controller: _from),
        Line('Date', value: dayWord(Day.from(at), today, at), onTap: () async {
          final d = await pickDate(context, at);
          if (d != null) setState(() => _at = d);
        }),
        if (_error != null) Text(_error!, style: Type.body(14, color: Tint.laterite, weight: 700)),
        const SizedBox(height: 10),
        ToyButton('Add', onTap: _add),
      ],
    );
  }
}
