import 'package:flutter/material.dart';

import '../theme/app_gradients.dart';

/// The brand surface behind the sign-in panel: yellow in light mode, black
/// in dark mode.
///
/// [child] is laid out with the surface's own constraints and drawn on top.
class BrandSurface extends StatelessWidget {
  const BrandSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);

    return ColoredBox(color: gradients.panel.colors.first, child: child);
  }
}
