import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/ai.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/ai/gemini.dart';
import '../../core/ai/guard.dart';
import '../../creatures/actor.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/ask.dart';

const _tries = ['Safe today?', 'Spent this week?', 'Biggest this month?', 'Next bill?', 'Hungriest last month?', 'Which shop most?'];

/// Questions about my own numbers. Code counts; AI may only choose what to
/// count and put the result into words.
class AskPage extends ConsumerStatefulWidget {
  const AskPage({super.key});

  @override
  ConsumerState<AskPage> createState() => _AskPageState();
}

class _AskPageState extends ConsumerState<AskPage> {
  final _question = TextEditingController();
  final _chillu = Actor('chillu', pause: 1.6);
  ({Answer? answer, String? line})? _said;
  bool _busy = false;
  int _turn = 0;

  @override
  void dispose() {
    _question.dispose();
    _chillu.dispose();
    super.dispose();
  }

  Future<void> _ask(String q) async {
    q = q.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    final turn = ++_turn;
    bool current() => mounted && turn == _turn;
    setState(() {
      _question.text = q;
      _busy = true;
    });
    final l = ref.read(ledgerProvider).requireValue, today = ref.read(todayProvider);
    final jobs = looksPrivate(q) ? null : ref.read(jobsProvider);
    final short = q.length > 300 ? q.substring(0, 300) : q;
    // A question the phone understands needs no help.
    var query = readQuestion(l, short);
    var online = jobs != null;
    if (query == null && jobs != null) {
      try {
        query = await jobs.route(l, short);
      } on AiTrouble catch (e) {
        online = false;
        if (mounted && current()) say(context, e.text);
      }
    }
    if (!current()) return;
    if (query == null) return _show(null, null);
    final a = answer(l, today, query);
    String? line;
    if (online) {
      try {
        line = await jobs!.phrase(short, a).timeout(const Duration(seconds: 6));
      } catch (_) {
        // Slow, wrong or with a stray number: the plain sentence stands.
      }
    }
    if (current()) _show(a, line);
  }

  void _show(Answer? a, String? line) {
    _chillu.play(a == null ? 'poke' : 'happy');
    setState(() {
      _busy = false;
      _said = (answer: a, line: line);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _said, a = s?.answer;
    return PaperPage(
      title: 'Ask Chillu',
      children: [
        SizedBox(height: 190, child: Center(child: CreatureView(_chillu, size: 200, shadow: Critter.income.color))),
        AnimatedSwitcher(
          duration: Duration(milliseconds: calm(context) ? 0 : 280),
          transitionBuilder: (c, t) => FadeTransition(opacity: t, child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(t), child: c)),
          child: Semantics(
            key: ValueKey((_busy, _turn, s)),
            liveRegion: true,
            child: Paper(
              padding: const EdgeInsets.all(20),
              child: SizedBox(width: double.infinity, child: _busy
                  ? Text('Counting…', textAlign: TextAlign.center, style: Type.display(24, color: Tint.inkSoft))
                  : s == null
                  ? Text('What shall I count?', textAlign: TextAlign.center, style: Type.display(24))
                  : a == null
                  ? Text('I only know your own numbers', textAlign: TextAlign.center, style: Type.display(22))
                  : Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (a.who != null) Padding(padding: const EdgeInsets.only(right: 10), child: Face(Critter.of(a.who!), size: 56)),
                            Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(a.big, style: Type.display(44)))),
                          ],
                        ),
                        Text(a.text, textAlign: TextAlign.center, style: Type.body(16, weight: 700)),
                        if (s.line != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(s.line!, textAlign: TextAlign.center, style: Type.body(16, color: Tint.inkSoft))),
                      ],
                    ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(child: Field('Your question', controller: _question, onDone: _ask)),
            const SizedBox(width: 10),
            Dot(Icons.arrow_upward_rounded, label: 'Ask', onTap: () => _ask(_question.text)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [for (final q in _tries) Pebble(q, on: false, onTap: () => _ask(q))]),
      ],
    );
  }
}
