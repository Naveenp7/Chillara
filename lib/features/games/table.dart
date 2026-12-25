import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/treats.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';

/// Keeps the best score and gives the weekly present.
Future<Treat?> finishGame(WidgetRef ref, String game, int score) async {
  final store = ref.store;
  if (score > ref.read(ledgerProvider).requireValue.intSetting('best:$game', 0)) await store.set('best:$game', score);
  return score > 0 ? store.gameGift(game) : null;
}

/// How a round ended. Always friendly.
class Finish extends StatelessWidget {
  const Finish({super.key, required this.who, required this.big, required this.small, required this.gift, required this.onAgain});

  final Critter who;
  final String big, small;
  final Treat? gift;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xD9FFF8EC),
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: TweenAnimationBuilder(
            tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : .86, end: 1.0),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Column(
              children: [
                Face(who, size: 150),
                Text(big, textAlign: TextAlign.center, style: Type.display(54)),
                Text(small, textAlign: TextAlign.center, style: Type.body(18, color: Tint.inkSoft, weight: 700)),
                if (gift case final g?) ...[
                  const SizedBox(height: 18),
                  Paper(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        SpriteFrame(g.sprite, width: 76),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.label, style: Type.display(22)),
                              Text(g.hat ? 'Try it in the Den' : 'Now in your World', style: Type.body(15, color: Tint.inkSoft)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                ToyButton('Play again', onTap: onAgain),
                SoftButton('Done', color: Tint.ink, onTap: () => Navigator.pop(context)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
