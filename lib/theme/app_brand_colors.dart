import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The brand surfaces' colours (the sign-in panel and the sidebar): yellow
/// with black text in light mode, black with white text in dark mode. The
/// active sidebar item is a white pill in light mode and a yellow one in
/// dark mode.
///
/// Read it with `AppBrandColors.of(context)`. Light and dark instances are
/// registered on the matching [ThemeData].
@immutable
class AppBrandColors extends ThemeExtension<AppBrandColors> {
  const AppBrandColors({
    required this.background,
    required this.text,
    required this.subtleText,
    required this.activeBackground,
    required this.activeText,
  });

  final Color background;
  final Color text;
  final Color subtleText;

  /// The active sidebar item's pill and its text.
  final Color activeBackground;
  final Color activeText;

  static const light = AppBrandColors(
    background: AppColors.lightBrand,
    text: AppColors.lightOnBrand,
    subtleText: AppColors.lightOnBrandSubtle,
    activeBackground: AppColors.lightBrandActive,
    activeText: AppColors.lightOnBrandActive,
  );

  static const dark = AppBrandColors(
    background: AppColors.darkBrand,
    text: AppColors.darkOnBrand,
    subtleText: AppColors.darkOnBrandSubtle,
    activeBackground: AppColors.darkBrandActive,
    activeText: AppColors.darkOnBrandActive,
  );

  static AppBrandColors of(BuildContext context) =>
      Theme.of(context).extension<AppBrandColors>()!;

  @override
  AppBrandColors copyWith({
    Color? background,
    Color? text,
    Color? subtleText,
    Color? activeBackground,
    Color? activeText,
  }) {
    return AppBrandColors(
      background: background ?? this.background,
      text: text ?? this.text,
      subtleText: subtleText ?? this.subtleText,
      activeBackground: activeBackground ?? this.activeBackground,
      activeText: activeText ?? this.activeText,
    );
  }

  // Lets the colours animate smoothly when the app switches theme mode.
  @override
  AppBrandColors lerp(ThemeExtension<AppBrandColors>? other, double t) {
    if (other is! AppBrandColors) {
      return this;
    }
    return AppBrandColors(
      background: Color.lerp(background, other.background, t)!,
      text: Color.lerp(text, other.text, t)!,
      subtleText: Color.lerp(subtleText, other.subtleText, t)!,
      activeBackground: Color.lerp(activeBackground, other.activeBackground, t)!,
      activeText: Color.lerp(activeText, other.activeText, t)!,
    );
  }
}
