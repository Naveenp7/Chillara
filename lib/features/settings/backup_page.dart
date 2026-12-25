import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/backup.dart';
import '../../core/db/open.dart';
import '../../core/native.dart';
import '../../core/store.dart';
import '../../engine/day.dart';

String backupName(DateTime d) => 'chillara-${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}.chillara';

/// Once a day, when a folder and password are set. Never for demo data.
Future<void> autoBackup(Store store, DeviceNotifier device, DeviceFlags flags) async {
  final folder = flags.values['backupFolder'];
  if (folder == null || flags.on('demo')) return;
  final today = '${Day.from(DateTime.now())}';
  if (flags.values['backupDay'] == today) return;
  final password = await secrets.read(key: 'backupPassword');
  if (password == null) return;
  try {
    await Native.backupTo(folder, backupName(DateTime.now()), await makeBackup(store.db, password));
    await device.put('backupDay', today);
    await device.put('backupFailed', null);
  } on PlatformException {
    // The folder may have been removed. Settings shows this plainly.
    await device.put('backupFailed', '1');
  }
}

/// Runs a file job and puts what went wrong into words.
Future<String?> fileJob(Future<String?> Function() job) async {
  try {
    return await job();
  } on WrongPassword {
    return 'Wrong password';
  } on BadBackup {
    return 'Not a Chillara backup';
  } on Exception {
    return 'That did not work';
  }
}

/// On a new phone there is nothing to replace, so nothing to confirm.
Future<void> restoreFirst(BuildContext context, Store store, ValueChanged<bool> busy) async {
  final file = await Native.pickFile();
  if (file == null || !context.mounted) return;
  final pass = await showPaper<String>(context, (_) => const _AskPassword());
  if (pass == null || !context.mounted) return;
  busy(true);
  final word = await fileJob(() async {
    await restoreBackup(store.db, file, pass);
    return null;
  });
  if (!context.mounted) return;
  busy(false);
  if (word != null) say(context, word);
}

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _busy = false;

  Future<void> _run(Future<String?> Function() job) async {
    setState(() => _busy = true);
    final word = await fileJob(job);
    if (!mounted) return;
    setState(() => _busy = false);
    if (word != null) say(context, word);
  }

  Future<void> _setUp() async {
    final pass = await showPaper<String>(context, (_) => const _NewPassword());
    if (pass == null || !mounted) return;
    await _run(() async {
      final folder = await Native.pickFolder();
      if (folder == null) return null;
      await Native.backupTo(folder.uri, backupName(DateTime.now()), await makeBackup(ref.store.db, pass));
      await secrets.write(key: 'backupPassword', value: pass);
      final d = ref.read(deviceProvider.notifier);
      await d.put('backupFolder', folder.uri);
      await d.put('backupFolderName', folder.name);
      await d.put('backupFailed', null);
      await d.put('backupDay', '${Day.from(DateTime.now())}');
      return 'First backup saved';
    });
  }

  Future<void> _restore() async {
    final file = await Native.pickFile();
    if (file == null || !mounted) return;
    final pass = await showPaper<String>(context, (_) => const _AskPassword());
    if (pass == null || !mounted) return;
    if (!await confirm(context, 'Replace everything?', body: 'This backup takes the place of all current data.', yes: 'Replace', danger: true)) return;
    await _run(() async {
      await restoreBackup(ref.store.db, file, pass);
      return 'Everything is back';
    });
  }

  @override
  Widget build(BuildContext context) {
    final flags = ref.watch(deviceProvider).requireValue;
    final folder = flags.values['backupFolderName'];
    final day = int.tryParse(flags.values['backupDay'] ?? '');
    final demo = flags.on('demo');
    return PaperPage(
      title: 'Backup',
      children: [
        if (_busy) const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: Tint.gold))),
        if (demo)
          Paper(padding: const EdgeInsets.all(20), child: Text('Turn off demo mode first.', style: Type.body(16, weight: 700)))
        else ...[
          Paper(
            child: Column(
              children: [
                Line('Folder', value: folder ?? 'Choose', onTap: _busy ? null : _setUp),
                if (folder != null) Line('Last backup', value: day == null ? 'None' : shortDate(Day(day).date)),
                if (folder != null)
                  Line('Back up now', onTap: _busy
                      ? null
                      : () => _run(() async {
                          final d = ref.read(deviceProvider.notifier);
                          await d.put('backupDay', null);
                          await autoBackup(ref.store, d, await ref.read(deviceProvider.future));
                          return (await ref.read(deviceProvider.future)).on('backupFailed') ? 'Folder not reachable' : 'Saved';
                        })),
              ],
            ),
          ),
          if (flags.on('backupFailed')) Text('Last try failed. Choose the folder again.', style: Type.body(14, color: Tint.laterite, weight: 700)),
          Paper(
            child: Column(
              children: [
                Line('Restore', onTap: _busy ? null : _restore),
                Line('Export for spreadsheets', onTap: _busy
                    ? null
                    : () => _run(() async {
                        final l = await ref.store.read();
                        // The mark at the start lets Excel read Malayalam and ₹.
                        final ok = await Native.saveAs('chillara.csv', 'text/csv', Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(toCsv(l))]));
                        return ok ? 'Saved' : null;
                      })),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _NewPassword extends StatefulWidget {
  const _NewPassword();

  @override
  State<_NewPassword> createState() => _NewPasswordState();
}

class _NewPasswordState extends State<_NewPassword> {
  final _a = TextEditingController(), _b = TextEditingController();
  String? _error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Backup password', style: Type.display(26)),
      Text('If you forget it, nobody can open the backup.', style: Type.body(15, color: Tint.laterite, weight: 700)),
      Field('Password', controller: _a, hidden: true, autofocus: true),
      Field('Again', controller: _b, hidden: true, error: _error),
      const SizedBox(height: 10),
      ToyButton('Choose folder', onTap: () {
        if (_a.text.length < 6) return setState(() => _error = 'At least 6 characters');
        if (_a.text != _b.text) return setState(() => _error = 'They are different');
        Navigator.pop(context, _a.text);
      }),
    ],
  );
}

class _AskPassword extends StatefulWidget {
  const _AskPassword();

  @override
  State<_AskPassword> createState() => _AskPasswordState();
}

class _AskPasswordState extends State<_AskPassword> {
  final _a = TextEditingController();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Backup password', style: Type.display(26)),
      Field('Password', controller: _a, hidden: true, autofocus: true, onDone: (v) => Navigator.pop(context, v)),
      const SizedBox(height: 10),
      ToyButton('Open', onTap: () => Navigator.pop(context, _a.text)),
    ],
  );
}
