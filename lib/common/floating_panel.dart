import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A bordered panel that sits over a map (chosen design 11 B). Its height
/// follows its content, up to the space it is given.
class FloatingPanel extends StatelessWidget {
  const FloatingPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.topCenter,
      // A Material, not a decorated box, so the list tiles inside can paint
      // their selected colour and ink.
      child: Material(
        color: scheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
