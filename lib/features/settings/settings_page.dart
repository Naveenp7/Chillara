import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/ai.dart';
import '../../app/feel.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../engine/ledger.dart';
import '../../engine/safe.dart';
import '../ai/key_page.dart';
import '../outside/outside_page.dart';
import '../capture/capture_page.dart';
import '../lock/lock.dart';
import 'backup_page.dart';
import 'commitment_page.dart';
import 'creatures_page.dart';
import 'festivals_page.dart';
import 'income_sheet.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger;
    final flags = ref.watch(deviceProvider).requireValue;
    final store = ref.store;
    void go(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
    return PaperPage(
      title: 'Settings',
      trailing: Dot(Icons.info_outline_rounded, label: 'Credits', onTap: () => go(const CreditsPage())),
      children: [
        Paper(
          child: Column(
            children: [
              Line('Salary', value: l.salaryPaise == 0 ? 'Not set' : '${Money.format(l.salaryPaise)}, day ${l.payday}', onTap: () => showPaper<void>(context, (_) => const SalarySheet())),
              Line('Income', value: Money.format(incomeIn(l, l.cycle(ref.watch(todayProvider)))), onTap: () => showPaper<void>(context, (_) => const IncomeSheet())),
              Line('EMIs & bills', value: '${l.commitments.where((c) => c.active).length}', onTap: () => go(const CommitmentsPage())),
              Line('Creatures & plans', onTap: () => go(const CreaturesPage())),
              Line('Dream', value: l.goals.where((g) => !g.done).firstOrNull?.name ?? 'None', onTap: () => showPaper<void>(context, (_) => const GoalSheet())),
            ],
          ),
        ),
        Paper(
          child: Column(
            children: [
              Line('UPI capture', value: !l.flag('capture') ? 'Off' : (ref.watch(captureProvider).value?.paused(l, DateTime.now()) ?? false ? 'Paused' : 'On'), onTap: () => go(const CapturePage())),
              Line('Reminders & widgets', onTap: () => go(const OutsidePage())),
              Toggle('App lock', on: flags.on('lock'), onChanged: (v) async {
                // Turning it on or off both need the phone's own lock.
                if (await unlock()) {
                  await ref.read(deviceProvider.notifier).put('lock', v ? '1' : null);
                } else if (context.mounted) {
                  say(context, 'Set a screen lock on this phone first');
                }
              }),
              Toggle('Haptics', on: l.flag('haptics', true), onChanged: (v) {
                Feel.haptics = v;
                store.set('haptics', v);
              }),
              Toggle('Sound', on: l.flag('sound'), onChanged: (v) {
                Feel.sound = v;
                Feel.play('coin');
                store.set('sound', v);
              }),
            ],
          ),
        ),
        Paper(
          child: Column(
            children: [
              Line('Backup', value: flags.values['backupFolderName'] ?? 'Off', onTap: () => go(const BackupPage())),
              Toggle('Demo mode', on: flags.on('demo'), hint: 'Made-up data, kept apart from yours', onChanged: (v) => ref.read(deviceProvider.notifier).put('demo', v ? '1' : null)),
              Line('Festivals', onTap: () => go(const FestivalsPage())),
              Line('Gemini AI', value: ref.watch(jobsProvider) == null ? 'Off' : 'On', onTap: () => go(const KeyPage())),
            ],
          ),
        ),
      ],
    );
  }
}

class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: rootBundle.loadString('assets/CREDITS.md'),
    builder: (_, s) => PaperPage(
      title: 'Credits',
      children: [
        Paper(
          padding: const EdgeInsets.all(18),
          child: Text((s.data ?? '').replaceAll(RegExp(r'[#*`]'), ''), style: Type.body(14)),
        ),
      ],
    ),
  );
}

class SalarySheet extends ConsumerStatefulWidget {
  const SalarySheet({super.key});

  @override
  ConsumerState<SalarySheet> createState() => _SalarySheetState();
}

class _SalarySheetState extends ConsumerState<SalarySheet> {
  late final Ledger _l = ref.read(ledgerProvider).requireValue;
  late final _salary = TextEditingController(text: _l.salaryPaise == 0 ? '' : plainRupees(_l.salaryPaise));
  late final _day = TextEditingController(text: '${_l.intSetting('payday', 1)}');
  late final _saving = TextEditingController(text: _l.intSetting('savingsPaise', 0) == 0 ? '' : plainRupees(_l.intSetting('savingsPaise', 0)));
  late final _cycle = _l.cycleRows[_l.cycle(ref.read(todayProvider)).start];
  late final _carry = TextEditingController(text: (_cycle?.carryOverPaise ?? 0) == 0 ? '' : plainRupees(_cycle!.carryOverPaise));
  late bool _auto = _l.flag('autoSalary', true);
  late bool _calendar = _l.flag('calendarMonths');
  String? _error;

  @override
  void dispose() {
    for (final c in [_salary, _day, _saving, _carry]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    int? money(TextEditingController c) => c.text.trim().isEmpty ? 0 : parsePaise(c.text);
    final salary = money(_salary), saving = money(_saving), carry = money(_carry), day = int.tryParse(_day.text);
    if (salary == null || saving == null || carry == null) return setState(() => _error = 'Check the amounts');
    if (day == null || day < 1 || day > 31) return setState(() => _error = 'Payday is 1 to 31');
    final s = ref.store;
    await s.db.transaction(() async {
      await s.setSalary(salary);
      await s.set('autoSalary', _auto);
      await s.set('payday', day);
      await s.set('savingsPaise', saving);
      await s.set('calendarMonths', _calendar);
      final start = (await s.read()).cycle(s.today).start;
      await s.db.into(s.db.cycles).insertOnConflictUpdate(CyclesCompanion.insert(startDay: Value(start), carryOverPaise: Value(carry)));
      await s.catchUp();
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Salary', style: Type.display(28)),
      Field('Every month', controller: _salary, number: true, prefix: '₹ '),
      Field('Payday', controller: _day, number: true),
      Field('Save each month', controller: _saving, number: true, prefix: '₹ '),
      Field('Carried over this time', controller: _carry, number: true, prefix: '₹ '),
      Toggle('Add on payday', hint: 'No need to log it', on: _auto, onChanged: (v) => setState(() => _auto = v)),
      Toggle('Count from the 1st', on: _calendar, onChanged: (v) => setState(() => _calendar = v)),
      if (_error != null) Text(_error!, style: Type.body(14, color: Tint.laterite, weight: 700)),
      const SizedBox(height: 10),
      ToyButton('Save', onTap: _save),
    ],
  );
}

class GoalSheet extends ConsumerStatefulWidget {
  const GoalSheet({super.key});

  @override
  ConsumerState<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<GoalSheet> {
  late final Goal? _old = ref.read(ledgerProvider).requireValue.goals.where((g) => !g.done).firstOrNull;
  late final _name = TextEditingController(text: _old?.name);
  late final _target = TextEditingController(text: _old == null ? '' : plainRupees(_old.targetPaise));
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _write(GoalsCompanion row) async {
    final db = ref.store.db;
    _old == null ? await db.into(db.goals).insert(row) : await (db.update(db.goals)..where((g) => g.id.equals(_old.id))).write(row);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Your dream', style: Type.display(28)),
      Field('Name', controller: _name),
      Field('Cost', controller: _target, number: true, prefix: '₹ ', error: _error),
      const SizedBox(height: 10),
      ToyButton('Save', onTap: () {
        final p = parsePaise(_target.text);
        if (p == null || p == 0 || _name.text.trim().isEmpty) return setState(() => _error = 'Needs a name and cost');
        _write(GoalsCompanion(name: Value(_name.text.trim()), targetPaise: Value(p), createdDay: _old == null ? Value(ref.read(todayProvider)) : const Value.absent()));
      }),
      if (_old != null) SoftButton('Done with this one', onTap: () => _write(const GoalsCompanion(done: Value(true)))),
    ],
  );
}
