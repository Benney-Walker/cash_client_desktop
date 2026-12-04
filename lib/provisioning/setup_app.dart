import 'package:flutter/material.dart';

import '../settings/theme_controller.dart';
import '../theme/app_theme.dart';

/// The app's frame while this computer isn't set up: the same title and
/// themes as the signed-in app, around [home].
class SetupApp extends StatelessWidget {
  const SetupApp({super.key, required this.theme, required this.home});

  final ThemeController theme;
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => MaterialApp(
        title: 'Cash Client',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.mode,
        home: home,
      ),
    );
  }
}
