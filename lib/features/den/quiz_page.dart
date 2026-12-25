import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feel.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../creatures/actor.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/ledger.dart';
import '../../engine/quiz.dart';

/// Three questions about real days. A wrong answer is just as funny.
class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key});

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  late final List<Question> _all = quizLeft(ref.read(ledgerProvider).requireValue, ref.read(todayProvider));
  final _host = Actor('mystery', pause: .6);
  int _at = 0, _right = 0;
  int? _picked;

  @override
  void dispose() {
    _host.dispose();
    super.dispose();
  }

  void _pick(int i) {
    if (_picked != null) return;
    final q = _all[_at], ok = i == q.answer;
    setState(() {
      _picked = i;
      if (ok) _right++;
    });
    ok ? Feel.creature('mystery') : Feel.thud();
    Feel.play(ok ? 'coin' : 'bubble');
    _host.play(ok ? 'happy' : 'poke');
    ref.store.answered(q.key, ok);
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger, w = MediaQuery.sizeOf(context).width;
    if (_at >= _all.length) {
      return PaperPage(
        title: '$_right of ${_all.length}',
        footer: ToyButton('Done', onTap: () => Navigator.pop(context)),
        children: [
          const SizedBox(height: 40),
          Center(child: CreatureView(_host, size: w * .7, shadow: Critter.egg.color)),
          Text(_right == _all.length ? 'You know your world' : 'Your world surprised you', textAlign: TextAlign.center, style: Type.display(26)),
        ],
      );
    }
    final q = _all[_at], done = _picked != null;
    return PaperPage(
      title: '${_at + 1} of ${_all.length}',
      footer: done
          // Always in view, however small the phone.
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_picked == q.answer ? 'Yes!' : 'Got you!', textAlign: TextAlign.center, style: Type.display(24)),
                Text(q.reveal, textAlign: TextAlign.center, style: Type.body(17, weight: 700)),
                const SizedBox(height: 10),
                ToyButton(_at + 1 < _all.length ? 'Next' : 'See score', onTap: () => setState(() {
                  _at++;
                  _picked = null;
                })),
              ],
            )
          : null,
      children: [
        Center(child: CreatureView(_host, size: w * .46, shadow: Critter.egg.color)),
        Text(q.text, textAlign: TextAlign.center, style: Type.display(26)),
        const SizedBox(height: 4),
        for (final (i, c) in q.choices.indexed) _choice(l, q, i, c),
      ],
    );
  }

  Widget _choice(Ledger l, Question q, int i, Choice c) {
    final done = _picked != null, right = i == q.answer, cat = l.category(c.category);
    final look = !done ? Tint.paper : (right ? const Color(0xFFD5F2E3) : (i == _picked ? const Color(0xFFFFE3DB) : Tint.paper));
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Press(
      onTap: done ? null : () => _pick(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        constraints: const BoxConstraints(minHeight: 66),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(color: look, borderRadius: BorderRadius.circular(24), boxShadow: softShadow, border: Border.all(color: done && right ? Tint.ink : Colors.transparent, width: 2)),
        child: Row(
          children: [
            if (cat != null) Padding(padding: const EdgeInsets.only(right: 12), child: Face(Critter.of(cat), size: 50)),
            Expanded(child: Text(c.label, style: Type.body(19, weight: 700))),
            if (done && right) const Icon(Icons.check_circle_rounded, color: Tint.ink, semanticLabel: 'Right answer'),
          ],
        ),
      ),
      ),
    );
  }
}
