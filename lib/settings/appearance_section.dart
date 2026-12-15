import 'package:flutter/material.dart';

import '../common/gradient_switch.dart';
import '../shell/sidebar_controller.dart';
import 'theme_choice_tiles.dart';
import 'theme_controller.dart';

/// The theme, as tiles with pictures, and whether to remember the sidebar
/// (chosen design 19 C).
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({
    super.key,
    required this.theme,
    required this.sidebar,
  });

  final ThemeController theme;
  final SidebarController sidebar;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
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
                style: textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Divider(),
        ListenableBuilder(
          listenable: sidebar,
          // The whole row toggles the switch, not just the knob, and screen
          // readers hear the label and the switch as one control.
          builder: (context, _) => MergeSemantics(
            child: ListTile(
              key: const Key('settings.rememberSidebar'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Remember sidebar state',
                style: textTheme.bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Reopen with the sidebar as you left it',
                style: textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              trailing: GradientSwitch(
                value: sidebar.remember,
                onChanged: sidebar.setRemember,
              ),
              onTap: () => sidebar.setRemember(!sidebar.remember),
            ),
          ),
        ),
      ],
    );
  }

  static String _describe(ThemeMode mode) => switch (mode) {
        ThemeMode.system => "Matches your computer's light or dark setting.",
        ThemeMode.light => 'Always light.',
        ThemeMode.dark => 'Always dark.',
      };
}
