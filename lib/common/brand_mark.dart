import 'package:flutter/material.dart';

import 'mark_text_colour.dart';

/// The "CC" tile used next to the app name: black with yellow letters in
/// light mode, yellow with black letters in dark mode.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  static const double _cornerRatio = 0.25;
  static const double _fontRatio = 0.36;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(size * _cornerRatio),
      ),
      child: Text(
        'CC',
        style: TextStyle(
          color: markTextColour(context),
          fontWeight: FontWeight.w700,
          fontSize: size * _fontRatio,
        ),
      ),
    );
  }
}
