import 'package:flutter/material.dart';

import '../theme/app_gradients.dart';

export 'page_glows.dart';

/// The brand surface behind the sidebar and the sign-in panel: yellow in
/// light mode, black in dark mode. Keeps its old name until the redesign's
/// tidy-up stage.
///
/// [child] is laid out with the backdrop's own constraints and drawn on top.
class GradientBackdrop extends StatelessWidget {
  const GradientBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);

    return ColoredBox(color: gradients.panel.colors.first, child: child);
  }
}
