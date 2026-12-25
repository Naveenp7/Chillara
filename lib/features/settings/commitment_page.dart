import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/db/seed.dart';
import '../../core/money/money.dart';
import '../../core/store.dart';
import '../../engine/cycle.dart';
import '../../engine/day.dart';
import '../../engine/emi.dart';
import '../../engine/garage.dart';
import '../timeline/pickers.dart';

String dueText(String rule) {
  final p = rule.split(':');
  if (p[0] == 'monthly') return 'Every month, day ${p[1]}';
  final m = p[1].split('-');
  return 'Every year, ${shortDate(DateTime(2024, int.parse(m[0]), int.parse(m[1])))}';
}

class CommitmentsPage extends ConsumerWidget {
  const CommitmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger;
    void open([Commitment? c]) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CommitmentPage(c)));
    return PaperPage(
      title: 'EMIs & bills',
      footer: ToyButton('Add', onTap: open),
      children: [
        if (l.commitments.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Text('None yet', textAlign: TextAlign.center, style: Type.display(22, color: Tint.inkSoft))),
        for (final c in l.commitments)
          Paper(
            child: Press(
              onTap: () => open(c),
              depth: .02,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: Type.body(17, weight: 800)),
                          Text(c.active ? dueText(c.dueRule) : 'Stopped', style: Type.body(14, color: Tint.inkSoft)),
                        ],
                      ),
                    ),
                    Text(Money.format(c.amountPaise), style: Type.display(22)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class CommitmentPage extends ConsumerStatefulWidget {
  const CommitmentPage(this.old, {super.key});

  final Commitment? old;

  @override
  ConsumerState<CommitmentPage> createState() => _CommitmentPageState();
}

class _CommitmentPageState extends ConsumerState<CommitmentPage> {
  late final o = widget.old;
  late String _kind = o?.kind ?? 'emi';
  late String _model = o?.model ?? 'scooter';
  late final _name = TextEditingController(text: o?.name);
  late final _amount = TextEditingController(text: o == null ? '' : plainRupees(o!.amountPaise));
  late final _dom = TextEditingController(text: o != null && o!.dueRule.startsWith('monthly') ? o!.dueRule.split(':').last : (o == null ? '5' : ''));
  late final _months = TextEditingController(text: o?.endDay == null ? '' : '${_monthsLeft()}');
  late final _loan = TextEditingController(text: o?.principalPaise == null ? '' : plainRupees(o!.principalPaise!));
  late final _rate = TextEditingController(text: o?.rateBp == null ? '' : plainRupees(o!.rateBp!));
  late final _outstanding = TextEditingController(text: _currentBalance());
  late int? _cat = o?.categoryId;
  late bool _yearly = o?.dueRule.startsWith('yearly') ?? false;
  late DateTime _yearDay = _yearly ? _parseYearDay() : DateTime.now();
  late bool _active = o?.active ?? true;
  late bool? _auto = o == null ? null : Store.addsItself(ref.read(ledgerProvider).requireValue, o!);
  late final _monthsWere = _months.text;
  String? _error;

  DateTime _parseYearDay() {
    final m = o!.dueRule.split(':').last.split('-');
    return DateTime(2024, int.parse(m[0]), int.parse(m[1]));
  }

  String _currentBalance() {
    if (o == null) return '';
    final now = outstandingNow(o!, ref.read(ledgerProvider).requireValue.payments);
    return now == null ? '' : plainRupees(now);
  }

  int _monthsLeft() => loanView(ref.read(ledgerProvider).requireValue, o!, ref.read(todayProvider)).monthsLeft;

  @override
  void dispose() {
    for (final c in [_name, _amount, _dom, _months, _loan, _rate, _outstanding]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parsePaise(_amount.text), dom = int.tryParse(_dom.text);
    if (_name.text.trim().isEmpty) return setState(() => _error = 'Give it a name');
    if (amount == null || amount == 0) return setState(() => _error = 'Enter the amount');
    if (!_yearly && (dom == null || dom < 1 || dom > 31)) return setState(() => _error = 'Day must be 1 to 31');
    final emi = _kind == 'emi';
    final rate = parseRate(_rate.text), left = parsePaise(_outstanding.text), loan = parsePaise(_loan.text), months = int.tryParse(_months.text);
    final full = emi && rate != null && left != null;
    if (full && left > 0 && monthInterest(left, rate) >= amount) return setState(() => _error = 'EMI is below the interest');
    final today = ref.read(todayProvider);
    final rule = _yearly ? 'yearly:${_yearDay.month}-${_yearDay.day}' : 'monthly:$dom';
    int? end;
    if (emi && !full && months != null && months > 0) {
      if (o?.endDay != null && _months.text == _monthsWere && rule == o!.dueRule) {
        end = Day(o!.endDay!);
      } else {
        // The last of the remaining due days. One paid already is not remaining.
        final pays = ref.read(ledgerProvider).requireValue.payments;
        final days = dueDays(rule, today, today.plus(31 * (months + 3))).where((d) => o == null || !duePaid(o!, pays, d)).toList();
        end = days[months - 1];
      }
    }
    final corrected = o == null || _outstanding.text != _currentBalance();
    final id = await ref.store.saveCommitment(
      CommitmentsCompanion(
        id: o == null ? const Value.absent() : Value(o!.id),
        kind: Value(_kind),
        name: Value(_name.text.trim()),
        amountPaise: Value(amount),
        dueRule: Value(rule),
        startDay: Value(o?.startDay ?? today),
        endDay: Value(end),
        principalPaise: Value(full ? (loan ?? o?.principalPaise ?? left) : null),
        rateBp: Value(full ? rate : null),
        outstandingPaise: !full ? const Value(null) : (corrected ? Value(left) : const Value.absent()),
        // A new balance is true from yesterday, so an EMI paid today still counts.
        outstandingDay: !full ? const Value(null) : (corrected ? Value(today - 1) : const Value.absent()),
        categoryId: Value(_cat ?? (emi ? Cat.vehicle : _kind == 'subscription' ? Cat.subscriptions : Cat.bills)),
        model: Value(emi ? _model : 'item'),
        active: Value(_active),
      ),
    );
    if (_auto != null) await ref.store.set('auto:$id', _auto);
    await ref.store.catchUp();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final emi = _kind == 'emi';
    return PaperPage(
      title: o == null ? 'New' : o!.name,
      footer: ToyButton('Save', onTap: _save),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (k, t) in const [('emi', 'EMI'), ('bill', 'Bill'), ('subscription', 'Subscription')]) Pebble(t, on: _kind == k, onTap: () => setState(() => _kind = k)),
          ],
        ),
        if (emi) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (k, t) in const [('scooter', 'Two-wheeler'), ('car', 'Car'), ('item', 'Something else')])
                Pebble(t, on: _model == k, color: const Color(0xFF9DBDF5), onTap: () => setState(() => _model = k)),
            ],
          ),
        ],
        const SizedBox(height: 6),
        Field('Name', controller: _name),
        Field(emi ? 'EMI' : 'Amount', controller: _amount, number: true, prefix: '₹ '),
        if (!emi) Toggle('Once a year', on: _yearly, onChanged: (v) => setState(() => _yearly = v)),
        if (_yearly && !emi)
          Paper(
            child: Line('Due', value: shortDate(_yearDay), onTap: () async {
              final d = await pickDate(context, DateTime.now(), last: DateTime.now().add(const Duration(days: 370)));
              if (d != null) setState(() => _yearDay = d);
            }),
          )
        else
          Field('Day of month', controller: _dom, number: true),
        if (emi) Field('Months left', controller: _months, number: true),
        Toggle('Add on the due day', hint: 'No need to log it', on: _auto ?? _kind != 'bill', onChanged: (v) => setState(() => _auto = v)),
        if (emi) ...[
          Field('Interest rate', controller: _rate, number: true, suffix: '% a year', onChanged: (_) => setState(() {})),
          Field('Balance today', controller: _outstanding, number: true, prefix: '₹ ', onChanged: (_) => setState(() {})),
          Field('Full loan', controller: _loan, number: true, prefix: '₹ '),
          Text('Rate and balance show where each EMI goes.', style: Type.body(13, color: Tint.inkSoft)),
        ] else
          Paper(
            child: Line('Creature', value: l.category(_cat)?.creatureName ?? (_kind == 'bill' ? 'Minnu' : 'Loopy'), onTap: () => showPaper<void>(
              context,
              (c) => CreatureGrid(categories: l.categories, chosen: _cat, onPick: (x) {
                Navigator.pop(c);
                setState(() => _cat = x.id);
              }),
            )),
          ),
        if (o != null) Toggle('Active', on: _active, onChanged: (v) => setState(() => _active = v)),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: Type.body(15, color: Tint.laterite, weight: 700))),
      ],
    );
  }
}
