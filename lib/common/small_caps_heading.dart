import 'package:flutter/material.dart';

/// A small grey heading in capitals with wide letter spacing, over a group
/// (staff by role, the parts of Settings).
class SmallCapsHeading extends StatelessWidget {
  const SmallCapsHeading(this.text, {super.key});

  final String text;

  static const double _size = 13;
  static const double _spacing = 1;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: _size,
              fontWeight: FontWeight.w700,
              letterSpacing: _spacing,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
