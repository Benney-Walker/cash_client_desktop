import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_gradients.dart';
import 'app_status_colors.dart';

/// Light and dark [ThemeData] for the desktop app.
///
/// This follows the collector mobile app's theme so both apps share one look:
/// flat yellow, black and white, with no gradients, glass or glows (redesign
/// chosen 14 December 2026). The additions are the bundled Inter font, the
/// sidebar ([NavigationRail]) styling, and the brand surfaces in
/// [AppGradients].
///
/// The colour schemes are written out in full instead of using
/// `ColorScheme.fromSeed`. A seed would generate its own tones, and the agreed
/// palette (and its contrast checks) would no longer be what ships.
///
/// Surface roles are used consistently in both modes:
/// `surface` is the page, `surfaceContainerLow` is a card or the sidebar,
/// `surfaceContainerHigh` is a raised area such as a dialog, and
/// `outlineVariant` is the hairline border.
abstract final class AppTheme {
  static const String fontFamily = 'Inter';

  // Kept at the mobile app's 48dp so controls look the same in both apps.
  static const double minTouchTarget = 48;
  static const double buttonHeight = 52;
  static const double cardRadius = 12;
  static const double controlRadius = 8;
  static const double fieldPadding = 14;

  static ThemeData get light => _build(
        const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.lightPrimary,
          onPrimary: AppColors.lightOnPrimary,
          primaryContainer: AppColors.lightPrimaryContainer,
          onPrimaryContainer: AppColors.lightOnPrimaryContainer,
          secondary: AppColors.lightSecondary,
          onSecondary: AppColors.lightOnSecondary,
          secondaryContainer: AppColors.lightSecondaryContainer,
          onSecondaryContainer: AppColors.lightOnSecondaryContainer,
          error: AppColors.lightError,
          onError: AppColors.lightOnError,
          errorContainer: AppColors.lightErrorContainer,
          onErrorContainer: AppColors.lightOnErrorContainer,
          surface: AppColors.lightBackground,
          onSurface: AppColors.lightText,
          onSurfaceVariant: AppColors.lightTextSecondary,
          surfaceContainerLowest: AppColors.lightCard,
          surfaceContainerLow: AppColors.lightCard,
          surfaceContainer: AppColors.lightContainer,
          surfaceContainerHigh: AppColors.lightRaised,
          surfaceContainerHighest: AppColors.lightRaisedHighest,
          outline: AppColors.lightOutline,
          outlineVariant: AppColors.lightBorder,
          inverseSurface: AppColors.lightText,
          onInverseSurface: AppColors.lightBackground,
          inversePrimary: AppColors.darkPrimary,
          surfaceTint: Colors.transparent,
        ),
        AppStatusColors.light,
        AppGradients.light,
      );

  static ThemeData get dark => _build(
        const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkOnPrimary,
          primaryContainer: AppColors.darkPrimaryContainer,
          onPrimaryContainer: AppColors.darkOnPrimaryContainer,
          secondary: AppColors.darkSecondary,
          onSecondary: AppColors.darkOnSecondary,
          secondaryContainer: AppColors.darkSecondaryContainer,
          onSecondaryContainer: AppColors.darkOnSecondaryContainer,
          error: AppColors.darkError,
          onError: AppColors.darkOnError,
          errorContainer: AppColors.darkErrorContainer,
          onErrorContainer: AppColors.darkOnErrorContainer,
          surface: AppColors.darkBackground,
          onSurface: AppColors.darkText,
          onSurfaceVariant: AppColors.darkTextSecondary,
          surfaceContainerLowest: AppColors.darkLowest,
          surfaceContainerLow: AppColors.darkCard,
          surfaceContainer: AppColors.darkContainer,
          surfaceContainerHigh: AppColors.darkRaised,
          surfaceContainerHighest: AppColors.darkRaisedHighest,
          outline: AppColors.darkOutline,
          outlineVariant: AppColors.darkBorder,
          inverseSurface: AppColors.darkText,
          onInverseSurface: AppColors.darkBackground,
          inversePrimary: AppColors.lightPrimary,
          surfaceTint: Colors.transparent,
        ),
        AppStatusColors.dark,
        AppGradients.dark,
      );

  static ThemeData _build(
    ColorScheme scheme,
    AppStatusColors status,
    AppGradients gradients,
  ) {
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    const buttonMinimumSize = Size(64, minTouchTarget);
    const mainButtonMinimumSize = Size(64, buttonHeight);

    return ThemeData(
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [status, gradients],
      textTheme: _textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        // Keep the bar the page colour when content scrolls under it.
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      // A button's text style replaces the ambient one rather than merging
      // with it, so the family has to be named here or the label would fall
      // back to the platform font.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: mainButtonMinimumSize,
          shape: controlShape,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinimumSize,
          shape: controlShape,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.onSurface),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonMinimumSize,
          shape: controlShape,
          foregroundColor: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.all(fieldPadding),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      // The design's switch: the chosen option black with white text (yellow
      // with black text in dark mode), the others plain, inside a hairline.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          // Material's default is 40dp; match the other buttons.
          minimumSize: const WidgetStatePropertyAll(Size(0, minTouchTarget)),
          shape: WidgetStatePropertyAll(controlShape),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primary
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      // Tabs: a yellow underline under the chosen one.
      tabBarTheme: TabBarThemeData(
        indicatorColor: AppColors.accent,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.accent, width: 3),
        ),
        labelColor: scheme.onSurface,
        unselectedLabelColor: scheme.onSurfaceVariant,
        dividerColor: scheme.outlineVariant,
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      // A chosen row in a list is pale yellow (dark mode: the dark note).
      listTileTheme: ListTileThemeData(
        selectedTileColor: scheme.primaryContainer,
        selectedColor: scheme.onPrimaryContainer,
        shape: controlShape,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
      ),
      // The sidebar sits on the light gradient panel (option D3). The selected
      // item is a glass pill. Every pairing below is covered by the contrast
      // tests in app_gradients_test.dart.
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: gradients.glassFill,
        indicatorShape: StadiumBorder(
          side: BorderSide(color: gradients.glassBorder),
        ),
        selectedIconTheme: IconThemeData(color: gradients.panelText),
        unselectedIconTheme:
            IconThemeData(color: gradients.panelTextSecondary),
        selectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: gradients.panelText,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: gradients.panelTextSecondary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }

  // The design's type scale: page title 30 Bold, section title 20 Bold,
  // body 15, labels 13 Medium.
  static const TextTheme _textTheme = TextTheme(
    headlineMedium: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 15),
    bodyMedium: TextStyle(fontSize: 14),
    bodySmall: TextStyle(fontSize: 13),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
  );
}
