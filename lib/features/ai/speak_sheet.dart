import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../app/ai.dart';
import '../../app/feel.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/ai/guard.dart';
import '../../core/native.dart';
import '../../core/store.dart';
import '../../creatures/critter.dart';
import '../../engine/entry_text.dart';

typedef Said = ({String heard, List<Draft> found});

List<Draft> draftsOf(String text, String source) => [
  for (final e in parseEntries(text.length > 500 ? text.substring(0, 500) : text))
    Draft(paise: e.paise, type: e.income ? 'income' : 'expense', categoryId: e.income ? null : e.categoryId, note: e.words, source: source),
];

enum _Mode { quiet, words, sound, busy }

/// "chaya 20, petrol 500". With a key the voice note goes to Gemini, which
/// knows Malayalam; without one the phone listens by itself.
class SpeakSheet extends ConsumerStatefulWidget {
  const SpeakSheet({super.key});

  @override
  ConsumerState<SpeakSheet> createState() => _SpeakSheetState();
}

class _SpeakSheetState extends ConsumerState<SpeakSheet> {
  final _stt = SpeechToText();
  final _typed = TextEditingController();
  _Mode _mode = _Mode.quiet;
  String _heard = '';
  double _level = 0;
  Timer? _ear;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
  }

  @override
  void dispose() {
    _ear?.cancel();
    if (_mode == _Mode.sound) Native.recorded().ignore();
    if (_mode == _Mode.words) _stt.cancel().ignore();
    _typed.dispose();
    super.dispose();
  }

  Future<void> _listen({bool phoneOnly = false}) async {
    if (!mounted) return;
    setState(() {
      _heard = '';
      _level = 0;
    });
    try {
      !phoneOnly && ref.read(jobsProvider) != null ? await _record() : await _transcribe();
    } on PlatformException {
      _deaf();
    } on MissingPluginException {
      _deaf();
    }
  }

  void _deaf() {
    if (!mounted) return;
    setState(() => _mode = _Mode.quiet);
    say(context, 'Cannot listen here. Type it');
  }

  // ------------------------------------------------- the phone's own ears

  Future<void> _transcribe() async {
    final ok = await _stt.initialize(
      onError: (_) => _mode == _Mode.words && _heard.isEmpty ? _deaf() : null,
      onStatus: (s) => s == 'done' && _mode == _Mode.words ? _end() : null,
    );
    if (!mounted) return;
    if (!ok) return _deaf();
    setState(() => _mode = _Mode.words);
    await _stt.listen(
      onResult: (r) => mounted ? setState(() => _heard = r.recognizedWords) : null,
      onSoundLevelChange: (v) => mounted ? setState(() => _level = ((v + 2) / 12).clamp(0, 1)) : null,
      // On this phone only: speech is never sent anywhere without a key.
      listenOptions: SpeechListenOptions(onDevice: true, partialResults: true, localeId: 'en_IN', listenFor: const Duration(seconds: 25), pauseFor: const Duration(seconds: 3)),
    );
  }

  // ---------------------------------------------------- a short voice note

  Future<void> _record() async {
    if (!await Native.record()) return _deaf();
    if (!mounted) return Native.recorded().ignore();
    setState(() => _mode = _Mode.sound);
    var spoke = false, still = 0, ticks = 0;
    _ear = Timer.periodic(const Duration(milliseconds: 120), (t) async {
      final v = await Native.loudness();
      if (!mounted || _mode != _Mode.sound) return;
      setState(() => _level = (math.log(v + 1) / math.log(32768) * 2 - 1).clamp(0, 1));
      ticks++;
      if (v > 2500) {
        spoke = true;
        still = 0;
      } else {
        still++;
      }
      // A pause after speaking, or 20 seconds in all.
      if ((spoke && still > 14) || ticks > 166) await _end();
    });
  }

  Future<void> _end() async {
    final was = _mode;
    if (was != _Mode.words && was != _Mode.sound) return;
    _ear?.cancel();
    setState(() => _mode = _Mode.busy);
    Feel.light();
    if (was == _Mode.words) {
      await _stt.stop();
      if (!mounted) return;
      return _heard.isEmpty ? setState(() => _mode = _Mode.quiet) : _take(_heard);
    }
    final audio = await Native.recorded();
    if (!mounted) return;
    final jobs = ref.read(jobsProvider), l = ref.read(ledgerProvider).requireValue;
    final r = audio == null || jobs == null ? null : await tryAi(context, () => jobs.entries(l, DateTime.now(), audio: audio));
    if (!mounted) return;
    if (r == null) return _listen(phoneOnly: true);
    _finish(r);
  }

  /// Local rules first. Only words they cannot place go to AI.
  Future<void> _take(String text) async {
    final local = draftsOf(text, 'voice');
    final jobs = ref.read(jobsProvider);
    final clear = local.isNotEmpty && local.every((d) => d.type == 'income' || d.categoryId != null);
    if (clear || jobs == null || looksPrivate(text)) return _finish((heard: text, found: local));
    setState(() => _mode = _Mode.busy);
    final r = await tryAi(context, () => jobs.entries(ref.read(ledgerProvider).requireValue, DateTime.now(), text: text));
    if (mounted) _finish((heard: text, found: r == null || r.found.isEmpty ? local : r.found));
  }

  void _finish(Said r) {
    if (r.found.isNotEmpty) return Navigator.pop(context, r);
    setState(() => _mode = _Mode.quiet);
    say(context, 'No amount found');
  }

  @override
  Widget build(BuildContext context) {
    final live = _mode == _Mode.words || _mode == _Mode.sound;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_mode == _Mode.busy ? 'Thinking…' : live ? 'I am listening' : 'Say or type', textAlign: TextAlign.center, style: Type.display(28)),
        Press(
          label: live ? 'Stop listening' : 'Listen',
          onTap: _mode == _Mode.busy ? null : (live ? _end : _listen),
          child: SizedBox(
            height: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Rings that grow with the voice.
                for (final k in const [1.0, .55])
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 130),
                    width: 118 + (live ? 64 * _level * k + 10 * k : 0),
                    height: 118 + (live ? 64 * _level * k + 10 * k : 0),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Tint.gold.withValues(alpha: .16 + .10 * (1 - k))),
                  ),
                const Face(Critter.income, size: 118),
                Positioned(
                  bottom: 26,
                  right: MediaQuery.sizeOf(context).width / 2 - 82,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: live ? Tint.laterite : Tint.ink, shape: BoxShape.circle),
                    child: Icon(live ? Icons.stop_rounded : Icons.mic_rounded, color: Tint.paper, size: 22),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 44, child: Center(child: Text(_heard.isEmpty ? '“chaya 20, petrol 500”' : _heard, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: Type.body(16, color: _heard.isEmpty ? Tint.inkSoft : Tint.ink, weight: 600)))),
        Row(
          children: [
            Expanded(child: Field('Type instead', controller: _typed, onDone: (s) => s.trim().isEmpty ? null : _take(s))),
            const SizedBox(width: 10),
            Dot(Icons.arrow_forward_rounded, label: 'Use typed words', onTap: () => _typed.text.trim().isEmpty || _mode == _Mode.busy ? null : _take(_typed.text)),
          ],
        ),
      ],
    );
  }
}
