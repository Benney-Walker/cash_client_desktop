import 'package:flutter/material.dart';

/// The short bar above the brand panel's headline: black on the yellow
/// panel, yellow on the black one (the theme's primary colour either way).
class PanelRule extends StatelessWidget {
  const PanelRule({super.key});

  static const double _width = 56;
  static const double _height = 6;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width,
      height: _height,
      color: Theme.of(context).colorScheme.primary,
    );
  }
}
