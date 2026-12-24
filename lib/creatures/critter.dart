import 'package:flutter/widgets.dart';

import '../app/tokens.dart';
import '../core/db/db.dart';
import 'atlas.dart';
import 'creature_view.dart';

/// Who eats the coins: a category's creature, or Chillu for income.
@immutable
class Critter {
  const Critter({required this.categoryId, required this.label, required this.name, required this.sprite, required this.color, this.spare = false});

  factory Critter.of(Category c) =>
      Critter(categoryId: c.id, label: c.name, name: c.creatureName, sprite: c.creatureId, color: Color(c.colour), spare: spares.contains(c.creatureId));

  static const income = Critter(categoryId: null, label: 'Income', name: 'Chillu', sprite: 'chillu', color: Tint.gold);
  static const egg = Critter(categoryId: null, label: 'Mystery', name: 'Mystery Egg', sprite: 'mystery', color: Color(0xFFD9CDE8));

  /// White bodies that take any colour.
  static const spares = ['blob', 'star', 'cube', 'drop'];

  final int? categoryId;
  final String label;
  final String name;
  final String sprite;
  final Color color;
  final bool spare;

  Color? get tint => spare ? color : null;

  @override
  bool operator ==(Object o) => o is Critter && o.categoryId == categoryId && o.sprite == sprite && o.color == color && o.label == label && o.name == name;

  @override
  int get hashCode => Object.hash(categoryId, sprite, color, label, name);
}

/// Small still picture of a creature.
class Face extends StatelessWidget {
  const Face(this.who, {super.key, required this.size});

  final Critter who;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _FacePainter(who));
}

class _FacePainter extends CustomPainter {
  _FacePainter(this.who) : super(repaint: AtlasStore.instance);

  final Critter who;

  @override
  void paint(Canvas canvas, Size size) {
    final clip = AtlasStore.instance.sprites[who.sprite]?.clips['face'];
    if (clip == null) return;
    paintContact(canvas, Offset(size.width * .52, size.height * .95), size.width * .30, who.color, .7);
    paintFrame(canvas, size, clip, 0, 1, tint: who.tint);
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.who != who;
}
