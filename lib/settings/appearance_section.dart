import 'package:flutter/material.dart';

import 'theme_choice_tiles.dart';
import 'theme_controller.dart';

/// The Theme card of Settings: light, dark or the computer's setting, as
/// tiles with pictures, and a line saying what the choice does.
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key, required this.theme});

  final ThemeController theme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThemeChoiceTiles(
            key: const Key('settings.themeMode'),
            selected: theme.mode,
            onSelect: theme.setMode,
          ),
          const SizedBox(height: 10),
          Text(
            _describe(theme.mode),
            key: const Key('settings.themeModeHint'),
            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  static String _describe(ThemeMode mode) => switch (mode) {
        ThemeMode.system => "Matches your computer's light or dark setting.",
        ThemeMode.light => 'Always light.',
        ThemeMode.dark => 'Always dark.',
      };
}
