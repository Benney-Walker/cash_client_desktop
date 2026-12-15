import 'package:cash_client_desktop/theme/app_brand_colors.dart';
import 'package:cash_client_desktop/theme/app_colors.dart';
import 'package:cash_client_desktop/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contrast.dart';

void main() {
  for (final entry in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    final brand = entry.value.extension<AppBrandColors>();

    group('${entry.key} brand colours', () {
      test('are registered on the theme', () {
        expect(brand, isNotNull);
      });

      test('text on the brand surface is readable', () {
        for (final text in [brand!.text, brand.subtleText]) {
          expect(
            contrastRatio(text, brand.background),
            greaterThanOrEqualTo(minTextContrast),
            reason: '$text on ${brand.background}',
          );
        }
      });

      test("the active item's text is readable on its pill", () {
        expect(
          contrastRatio(brand!.activeText, brand.activeBackground),
          greaterThanOrEqualTo(minTextContrast),
        );
      });
    });
  }

  test('light mode is yellow and dark mode is black', () {
    expect(AppBrandColors.light.background, AppColors.accent);
    expect(AppBrandColors.dark.background, const Color(0xFF000000));
  });

  test('switching theme mode blends without errors', () {
    final mid = AppBrandColors.light.lerp(AppBrandColors.dark, 0.5);
    expect(mid.background, isNot(AppBrandColors.light.background));
    expect(AppBrandColors.light.lerp(AppBrandColors.dark, 1).text,
        AppBrandColors.dark.text);
  });
}
