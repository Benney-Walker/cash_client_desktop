import 'package:flutter/material.dart';

/// The main button: a solid [FilledButton] in the theme's primary colour
/// (black with white text in light mode, yellow with black text in dark
/// mode). Keeps its old name until the redesign's tidy-up stage.
///
/// Owner decision: keep to one main action per screen. Secondary actions
/// stay outlined or text buttons.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  /// Null while busy or unavailable. The button is then dimmed and ignores
  /// presses.
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FilledButton(onPressed: onPressed, child: child);
  }
}
