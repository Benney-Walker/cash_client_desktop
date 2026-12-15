import 'package:flutter/material.dart';

/// The yellow, black and white palette (redesign chosen by the owner on
/// 14 December 2026, shared with the collector mobile app). Brand surfaces
/// are yellow in light mode and black in dark mode. The tokens are recorded
/// in the "Desktop Redesign — Screen Choices" doc; change them there first.
///
/// Every text/background pairing here was checked against WCAG AA (4.5:1);
/// `test/theme/app_theme_test.dart` keeps it that way. Treat contrast as a
/// requirement, not polish.
///
/// Widgets should read colours from `Theme.of(context)` and [AppStatusColors]
/// rather than from this class, so light and dark mode both work.
///
/// The gradient-named values below are kept so existing code still compiles;
/// each "gradient" is one flat colour repeated. They are renamed in the
/// redesign's tidy-up stage.
abstract final class AppColors {
  static const _yellow = Color(0xFFFFCC00);
  static const _black = Color(0xFF111111);
  static const _white = Color(0xFFFFFFFF);
  static const _pureBlack = Color(0xFF000000);
  static const _darkPage = Color(0xFF121212);
  static const _darkSurface = Color(0xFF1E1E1E);
  static const _lightQuiet = Color(0xFFF5F5F5);
  static const _lightSecondaryText = Color(0xFF5C5C5C);
  static const _darkSecondaryText = Color(0xFFB3B3B3);
  static const _brandSubtle = Color(0xFF3D3300);
  static const _lightNote = Color(0xFFFFF5CC);
  static const _darkNote = Color(0xFF2E2A12);
  static const _transparent = Color(0x00000000);

  // Light mode
  static const lightPrimary = _black;
  static const lightOnPrimary = _white;
  static const lightPrimaryContainer = _lightNote;
  static const lightOnPrimaryContainer = _black;
  static const lightSecondary = _brandSubtle;
  static const lightOnSecondary = _white;
  static const lightSecondaryContainer = _lightQuiet;
  static const lightOnSecondaryContainer = _black;
  static const lightBackground = _white;
  static const lightCard = _white;
  static const lightContainer = _lightQuiet;
  static const lightRaised = _lightQuiet;
  static const lightRaisedHighest = Color(0xFFEBEBEB);
  static const lightBorder = Color(0xFFE0E0E0);
  // Darker than the border so input outlines stay visible on white cards
  // (3:1 for controls); the design's #E0E0E0 field border would not be.
  static const lightOutline = Color(0xFF8A8A8A);
  static const lightText = _black;
  static const lightTextSecondary = _lightSecondaryText;
  static const lightError = Color(0xFFC5221F);
  static const lightOnError = _white;
  static const lightErrorContainer = Color(0xFFFCE8E6);
  static const lightOnErrorContainer = Color(0xFFA50E0E);

  // Dark mode: near-black page, dark grey surfaces, yellow accents.
  static const darkPrimary = _yellow;
  static const darkOnPrimary = _black;
  static const darkPrimaryContainer = _darkNote;
  static const darkOnPrimaryContainer = _white;
  static const darkSecondary = _darkSecondaryText;
  static const darkOnSecondary = _black;
  static const darkSecondaryContainer = _darkSurface;
  static const darkOnSecondaryContainer = _white;
  static const darkBackground = _darkPage;
  static const darkLowest = Color(0xFF0A0A0A);
  static const darkCard = _darkSurface;
  static const darkContainer = _darkSurface;
  static const darkRaised = Color(0xFF262626);
  static const darkRaisedHighest = Color(0xFF2E2E2E);
  static const darkBorder = Color(0xFF3A3A3A);
  static const darkOutline = Color(0xFF8A8A8A);
  static const darkText = _white;
  static const darkTextSecondary = _darkSecondaryText;
  static const darkError = Color(0xFFF28B82);
  static const darkOnError = _black;
  static const darkErrorContainer = Color(0xFF2C1414);
  static const darkOnErrorContainer = Color(0xFFF28B82);

  // Status colours: a foreground for icon and label, on a matching tint.
  // Green is reserved for success and never used as a brand colour, so a
  // "completed" chip always means the backend confirmed it. Waiting states
  // use the pale-yellow note colour.
  static const lightSuccess = Color(0xFF137333);
  static const lightSuccessContainer = Color(0xFFE6F4EA);
  static const lightWarning = _black;
  static const lightWarningContainer = _lightNote;
  static const lightNeutral = _lightSecondaryText;
  static const lightNeutralContainer = _lightQuiet;

  static const darkSuccess = Color(0xFF81C995);
  static const darkSuccessContainer = Color(0xFF10291A);
  static const darkWarning = _white;
  static const darkWarningContainer = _darkNote;
  static const darkNeutral = _darkSecondaryText;
  static const darkNeutralContainer = _darkSurface;

  // Hero surfaces are the brand surface: yellow in light, black in dark.
  static const lightHeroStops = [_yellow, _yellow, _yellow];
  static const darkHeroStops = [_pureBlack, _pureBlack, _pureBlack];
  static const lightOnHero = _black;
  static const darkOnHero = _white;
  static const lightOnHeroSecondary = _brandSubtle;
  static const darkOnHeroSecondary = _darkSecondaryText;

  // Light mode brand surfaces (sign-in panel, sidebar) and the main button.
  static const lightPanelStops = [_yellow, _yellow];
  static const lightPanelGlows = [_transparent, _transparent, _transparent];
  static const lightPanelText = _black;
  static const lightPanelTextSecondary = _brandSubtle;
  static const lightIllustrationStops = [_brandSubtle, _brandSubtle];
  static const lightButtonStops = [_black, _black];
  static const lightOnButton = _white;
  static const lightPageGlows = [_transparent, _transparent];
  // The sidebar's active item is a white pill on the yellow panel.
  static const lightGlassFill = _white;
  static const lightGlassBorder = _white;
  static const lightGlassCard = _white;
  static const lightGlassCardBorder = lightBorder;

  // Dark mode brand surfaces: black, with a yellow line where they meet the
  // page (drawn by the widgets).
  static const darkPanelStops = [_pureBlack, _pureBlack, _pureBlack];
  static const darkPanelGlows = [_transparent, _transparent];
  static const darkPanelText = _white;
  static const darkPanelTextSecondary = _darkSecondaryText;
  static const darkIllustrationStops = [_yellow, _yellow];
  static const darkButtonStops = [_yellow, _yellow, _yellow];
  static const darkOnButton = _black;
  static const darkPageGlows = [_transparent, _transparent];
  // A faint pill until the redesigned sidebar (stage 4) draws the yellow one.
  static const darkGlassFill = Color(0x29FFFFFF);
  static const darkGlassBorder = Color(0x29FFFFFF);
  static const darkGlassCard = _darkSurface;
  static const darkGlassCardBorder = darkBorder;

  // Accent tiles (the credit union tile on setup, branch tiles): yellow
  // with a black icon in both modes.
  static const accent = _yellow;
  static const onAccent = _black;

  /// Secondary text on the yellow accent (for example a chosen report's
  /// description), the same in both modes.
  static const onAccentSubtle = _brandSubtle;

  // The "CC" mark and initials badges: black with yellow letters in light
  // mode, yellow with black letters in dark mode (on the primary colour).
  static const lightOnMark = _yellow;
  static const darkOnMark = _black;

  // The small pictures of each theme in Settings (chosen design 19 C):
  // the same in both modes, since each shows one particular theme.
  static const themePreviewBrandLight = _yellow;
  static const themePreviewBrandDark = _pureBlack;
  static const themePreviewPageLight = _white;
  static const themePreviewPageDark = _darkPage;
  static const themePreviewEdge = lightBorder;

  // The collector's map (chosen design 11 B). Map tiles are light in both
  // modes, so these don't change with the theme: a black route, yellow
  // payment pins with a black edge, a white start dot and a black end.
  static const mapRoute = _black;
  static const mapPin = _yellow;
  static const mapPinEdge = _black;
  static const mapOnPin = _black;
  static const mapStart = _white;
  static const mapEnd = _black;
  static const mapOnEnd = _white;
  static const mapFailedPin = lightError;
  static const mapOnFailedPin = _white;

  // Inactivity lock: a dim layer over the app and a nearly opaque card, so
  // its text stays readable whatever is behind it.
  static const lightLockScrim = Color(0x59111111); // black at 35%
  static const lightLockCard = Color(0xF0FFFFFF); // white at 94%
  static const darkLockScrim = Color(0x8C000000); // black at 55%
  static const darkLockCard = Color(0xF01E1E1E); // surface at 94%
}
