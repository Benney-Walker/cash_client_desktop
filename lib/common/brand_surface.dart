import 'package:flutter/material.dart';

import '../theme/app_brand_colors.dart';

/// The brand surface behind the sign-in panel: yellow in light mode, black
/// in dark mode.
///
/// [child] is laid out with the surface's own constraints and drawn on top.
class BrandSurface extends StatelessWidget {
  const BrandSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppBrandColors.of(context).background,
      child: child,
    );
  }
}
