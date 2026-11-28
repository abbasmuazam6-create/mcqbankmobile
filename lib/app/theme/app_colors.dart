import 'package:flutter/material.dart';
import '../../core/theme/topper_hub_theme.dart';

/// App-wide semantic colors, aligned with the TopperHub palette so every
/// screen matches the dashboard.
abstract final class AppColors {
  static const Color brand = TopperHubColors.indigoDeep;
  static const Color brandDark = TopperHubColors.violetDeep;
  static const Color accent = TopperHubColors.cyanDeep;
  static const Color success = TopperHubColors.emerald;
  static const Color danger = TopperHubColors.rose;
  static const Color warning = TopperHubColors.amber;

  /// Distinct colors used to tell siblings apart at a glance.
  static const List<Color> subjectPalette = [
    TopperHubColors.indigo,
    TopperHubColors.cyan,
    TopperHubColors.violet,
    TopperHubColors.emerald,
    TopperHubColors.amber,
    TopperHubColors.rose,
    TopperHubColors.sky,
    TopperHubColors.violetDeep,
  ];

  static Color forIndex(int index) =>
      subjectPalette[index % subjectPalette.length];
}
