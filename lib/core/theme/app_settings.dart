import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Theme mode picked in Profile > Preferences (wireframes S25).
/// System default; Light/Dark actually apply via app.dart.
class ThemeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider =
    NotifierProvider<ThemeController, ThemeMode>(ThemeController.new);

/// Display language (EN / hi / gu). Cosmetic in the demo — real string
/// switching lands with the ARB files in sprint 1 (wireframes §10.3).
class LocaleController extends Notifier<String> {
  @override
  String build() => 'en';

  void set(String locale) => state = locale;
}

final localeProvider =
    NotifierProvider<LocaleController, String>(LocaleController.new);
