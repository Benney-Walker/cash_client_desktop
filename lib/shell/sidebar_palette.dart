import 'package:flutter/material.dart';

import '../theme/app_brand_colors.dart';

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
    final brand = AppBrandColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SidebarPalette(
      background: brand.background,
      text: brand.text,
      subtle: brand.subtleText,
      activeBackground: brand.activeBackground,
      activeText: brand.activeText,
      divider: brand.text.withValues(alpha: _dividerOpacity),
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
