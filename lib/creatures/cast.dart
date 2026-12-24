import 'package:flutter/widgets.dart';

/// Characters that exist in this build.
enum Cast {
  chillu('Chillu', null, Color(0xFFFFB81C)),
  theepori('Theepori', 'Fuel', Color(0xFFFF7A1A)),
  biri('Biri', 'Food', Color(0xFFF7A300));

  const Cast(this.label, this.category, this.color);

  final String label;
  final String? category;
  final Color color;

  static const feedable = [theepori, biri];
}
