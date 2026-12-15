import 'package:flutter/material.dart';

import '../theme/app_gradients.dart';

/// The sidebar's colours (chosen design 05 C): a yellow panel with a white
/// pill for the active item in light mode; a black panel with a yellow edge
/// and a yellow pill in dark mode.
@immutable
class SidebarPalette {
  const SidebarPalette({
    required this.background,
    required this.text,
    required this.subtle,
    required this.activeBackground,
    required this.activeText,
    required this.divider,
    this.edge,
  });

  factory SidebarPalette.of(BuildContext context) {
    final gradients = AppGradients.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SidebarPalette(
      background: gradients.panel.colors.first,
      text: gradients.panelText,
      subtle: gradients.panelTextSecondary,
      activeBackground: isDark ? scheme.primary : gradients.glassFill,
      activeText: isDark ? scheme.onPrimary : gradients.panelText,
      divider: gradients.panelText.withValues(alpha: _dividerOpacity),
      edge: isDark ? scheme.primary : null,
    );
  }

  static const double _dividerOpacity = 0.15;

  final Color background;
  final Color text;
  final Color subtle;
  final Color activeBackground;
  final Color activeText;
  final Color divider;

  /// The line between the sidebar and the page; dark mode only.
  final Color? edge;
}
