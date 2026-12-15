import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'theme_preview.dart';

/// System, Light and Dark as three tiles, each with a picture of the theme
/// (chosen design 19 C). The chosen tile has a 2 px edge in the main-button
/// colour. Each tile has the key `settings.theme.<mode>`.
class ThemeChoiceTiles extends StatelessWidget {
  const ThemeChoiceTiles({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onSelect;

  static const _labels = {
    ThemeMode.system: 'System',
    ThemeMode.light: 'Light',
    ThemeMode.dark: 'Dark',
  };
  static const double _gap = 12;
  static const double _selectedEdge = 2;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Theme',
      container: true,
      child: Row(
        children: [
          for (final mode in ThemeMode.values) ...[
            if (mode != ThemeMode.values.first) const SizedBox(width: _gap),
            Expanded(child: _tile(context, mode)),
          ],
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, ThemeMode mode) {
    final scheme = Theme.of(context).colorScheme;
    final chosen = mode == selected;
    final radius = BorderRadius.circular(AppTheme.cardRadius);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: chosen,
      button: true,
      child: Material(
        key: Key('settings.theme.${mode.name}'),
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: chosen
              ? BorderSide(color: scheme.primary, width: _selectedEdge)
              : BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () => onSelect(mode),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ThemePreview(mode: mode),
                const SizedBox(height: 10),
                Text(
                  _labels[mode]!,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
