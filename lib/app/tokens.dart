import 'package:flutter/widgets.dart';

abstract final class Tint {
  static const skyTop = Color(0xFFEAF6FF);
  static const skyLow = Color(0xFFFFF8EC);
  static const paper = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1F2A37);
  static const inkSoft = Color(0xFF5B6776);
  static const gold = Color(0xFFFFB81C);
  static const backwater = Color(0xFF14A8A0);
  static const laterite = Color(0xFFC8553D);
}

abstract final class Type {
  static const _fallback = ['NotoMalayalam'];

  static TextStyle display(double size, {Color color = Tint.ink}) => TextStyle(
    fontFamily: 'Baloo',
    fontFamilyFallback: _fallback,
    fontSize: size,
    height: 1.1,
    color: color,
    fontVariations: const [FontVariation('wght', 700)],
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle body(
    double size, {
    Color color = Tint.ink,
    double weight = 600,
  }) => TextStyle(
    fontFamily: 'Manrope',
    fontFamilyFallback: _fallback,
    fontSize: size,
    height: 1.3,
    color: color,
    fontVariations: [FontVariation('wght', weight)],
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
