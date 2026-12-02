import 'package:flutter/material.dart';

import 'tokens.dart';

/// Material 3 theme built from [AppColors] tokens (spec §7).
///
/// Notes:
/// - `fontFamily: 'Inter'` falls back to the platform font until the TTFs are
///   bundled (see pubspec.yaml TODO + README §4).
/// - Native scroll physics and per-platform page transitions are kept
///   intentionally (spec §7).
ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    colorSchemeSeed: AppColors.primary,
    brightness: brightness,
    scaffoldBackgroundColor: isDark ? AppColors.bgDark : AppColors.bg,
    fontFamily: 'Inter',
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}
