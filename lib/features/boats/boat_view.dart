import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../creatures/creature_view.dart';
import '../../engine/friends.dart';
import '../../engine/ledger.dart';

/// Sails are light enough for a dark letter on every one.
const _sails = [Color(0xFFFFB9A8), Color(0xFFFFD98A), Color(0xFFB9E3A0), Color(0xFFA9DDF2), Color(0xFFD3C2F5), Color(0xFFF7BEDC), Color(0xFFA9E4DA)];

/// The same friend always sails under the same colour.
/// Colours are given out in the order friends were first met.
Color sailOf(Ledger l, String friend) {
  final met = friendsOf(l).reversed.toList(), at = met.indexWhere((f) => f.trim().toLowerCase() == friend.trim().toLowerCase());
  return _sails[(at < 0 ? met.length : at) % _sails.length];
}

/// A small wooden boat; the friend's first letter is on the sail.
class BoatView extends ConsumerWidget {
  const BoatView(this.friend, {super.key, required this.width});

  final String friend;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: width,
      child: Stack(
        children: [
          SpriteFrame('sailer', width: width),
          SpriteFrame('sail', width: width, tint: sailOf(ref.ledger, friend)),
          Align(
            alignment: const Alignment(-.07, -.12),
            child: Text(friend.trim().isEmpty ? '?' : friend.trim().characters.first.toUpperCase(), textScaler: TextScaler.noScaling, style: Type.display(width * .20)),
          ),
        ],
      ),
    ),
  );
}
