import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/ai.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/ai/gemini.dart';
import '../../core/ai/jobs.dart';
import '../../core/native.dart';

/// Adds, tests and removes the Gemini key.
class KeyPage extends ConsumerStatefulWidget {
  const KeyPage({super.key});

  @override
  ConsumerState<KeyPage> createState() => _KeyPageState();
}

class _KeyPageState extends ConsumerState<KeyPage> {
  final _key = TextEditingController();
  late final TextEditingController _model;
  bool _busy = false, _more = false;
  ({bool ok, String text})? _result;

  @override
  void initState() {
    super.initState();
    _model = TextEditingController(text: ref.read(modelProvider));
  }

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _test(Jobs jobs) async {
    setState(() {
      _busy = true;
      _result = null;
    });
    ({bool ok, String text}) r;
    try {
      await jobs.test();
      r = (ok: true, text: 'Works. Hello from Chillu!');
    } on AiTrouble catch (e) {
      r = (
        ok: false,
        text: switch (e.why) {
          Trouble.key => 'Google does not accept this key',
          Trouble.quota => 'The key is right, but its limit is used up',
          Trouble.offline => 'No internet. Try again later',
          Trouble.slow => 'Google took too long. Try again',
          Trouble.reply => 'The key is right, but the model did not answer',
        },
      );
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _result = r;
      });
    }
  }

  Future<void> _save() async {
    final k = _key.text.trim();
    if (!RegExp(r'^[\x21-\x7E]{20,200}$').hasMatch(k)) return setState(() => _result = (ok: false, text: 'That is not a full key'));
    await ref.read(keyProvider.notifier).put(k);
    _key.clear();
    if (mounted) await _test(ref.read(jobsProvider)!);
  }

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(jobsProvider), l = ref.ledger, store = ref.store, r = _result;
    return PaperPage(
      title: 'Gemini AI',
      children: [
        Paper(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (jobs == null) ...[
                Field('API key', controller: _key, hidden: true, onDone: (_) => _save()),
                Row(
                  children: [
                    Expanded(
                      child: SoftButton('Paste', color: Tint.ink, onTap: () async {
                        _key.text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
                      }),
                    ),
                    Expanded(child: SoftButton('Get a key', color: Tint.ink, onTap: () => Native.open('https://aistudio.google.com/apikey'))),
                  ],
                ),
                const SizedBox(height: 8),
                ToyButton('Save and test', busy: _busy, onTap: _busy ? null : _save),
              ] else ...[
                Row(
                  children: [
                    const Icon(Icons.key_rounded, color: Tint.backwater),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Key saved on this phone', style: Type.body(16, weight: 700))),
                  ],
                ),
                const SizedBox(height: 14),
                ToyButton('Test', busy: _busy, onTap: _busy ? null : () => _test(jobs)),
              ],
              if (r != null)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        Icon(r.ok ? Icons.check_circle_rounded : Icons.error_rounded, color: r.ok ? Tint.backwater : Tint.laterite),
                        const SizedBox(width: 8),
                        Expanded(child: Text(r.text, style: Type.body(15, weight: 700))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Paper(
          child: Line('Google handles data differently on free and paid keys', value: 'Terms', onTap: () => Native.open('https://ai.google.dev/gemini-api/terms')),
        ),
        if (jobs != null)
          Paper(
            child: Column(
              children: [
                Toggle('Guess new shops', on: l.flag('aiGuess', true), hint: 'Sends the shop name only', onChanged: (v) => store.set('aiGuess', v)),
                Toggle('Playful episode lines', on: l.flag('aiLines', true), hint: 'Sends the card figures', onChanged: (v) => store.set('aiLines', v)),
                Line(
                  'Remove key',
                  danger: true,
                  onTap: () async {
                    if (!await confirm(context, 'Remove the key?', yes: 'Remove', danger: true)) return;
                    await ref.read(keyProvider.notifier).put(null);
                    if (mounted) setState(() => _result = null);
                  },
                ),
              ],
            ),
          ),
        SoftButton(_more ? 'Less' : 'Advanced', onTap: () => setState(() => _more = !_more)),
        if (_more)
          Paper(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Field('Model', controller: _model),
                ToyButton('Use this model', onTap: () async {
                  final m = _model.text.trim();
                  if (m.isNotEmpty && !RegExp(r'^[a-z0-9.\-]+$').hasMatch(m)) return say(context, 'That is not a model name');
                  if (m.isEmpty) _model.text = geminiModel;
                  await ref.read(deviceProvider.notifier).put('model', m.isEmpty || m == geminiModel ? null : m);
                  if (context.mounted) say(context, 'Saved');
                }),
              ],
            ),
          ),
      ],
    );
  }
}
