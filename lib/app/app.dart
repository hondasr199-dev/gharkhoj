import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_settings.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class GharKhojApp extends ConsumerWidget {
  const GharKhojApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'GharKhoj',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode, // Profile > Preferences (wireframes S25)
      routerConfig: router,
    );
  }
}
