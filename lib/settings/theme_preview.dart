import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'split_colour_box.dart';

/// A small picture of a theme (chosen design 19 C): a sidebar strip and a
/// page. System shows light over dark.
class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key, required this.mode});

  final ThemeMode mode;

  static const double _height = 72;
  static const double _sidebarShare = 0.3;
  static const double _darkSidebarEdge = 2;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        height: _height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          border: Border.all(color: AppColors.themePreviewEdge),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: constraints.maxWidth * _sidebarShare,
                child: _sidebar(),
              ),
              Expanded(child: _page()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sidebar() => switch (mode) {
        ThemeMode.system => const SplitColourBox(
            top: AppColors.themePreviewBrandLight,
            bottom: AppColors.themePreviewBrandDark,
          ),
        ThemeMode.light =>
          const ColoredBox(color: AppColors.themePreviewBrandLight),
        ThemeMode.dark => const DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.themePreviewBrandDark,
              border: Border(
                right: BorderSide(
                  color: AppColors.themePreviewBrandLight,
                  width: _darkSidebarEdge,
                ),
              ),
            ),
          ),
      };

  Widget _page() => switch (mode) {
        ThemeMode.system => const SplitColourBox(
            top: AppColors.themePreviewPageLight,
            bottom: AppColors.themePreviewPageDark,
          ),
        ThemeMode.light =>
          const ColoredBox(color: AppColors.themePreviewPageLight),
        ThemeMode.dark =>
          const ColoredBox(color: AppColors.themePreviewPageDark),
      };
}
