import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color brand = Color(0xFF4F46E5); // indigo
  static const Color brandDark = Color(0xFF3730A3);
  static const Color accent = Color(0xFF14B8A6); // teal
  static const Color success = Color(0xFF16A34A);
  static const Color danger = Color(0xFFDC2626);
  static const Color warning = Color(0xFFF59E0B);

  static const Color lightBackground = Color(0xFFF6F7FB);
  static const Color darkBackground = Color(0xFF0F1117);

  /// Soft, distinct colors used to tell subjects apart at a glance.
  static const List<Color> subjectPalette = [
    Color(0xFF4F46E5),
    Color(0xFF0EA5E9),
    Color(0xFF14B8A6),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFFEF4444),
    Color(0xFF22C55E),
  ];

  static Color forIndex(int index) =>
      subjectPalette[index % subjectPalette.length];
}
