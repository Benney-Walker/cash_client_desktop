import 'package:flutter/material.dart';

import 'mark_text_colour.dart';
import 'names.dart';

/// The staff member's initials on a round badge, in the same colours as the
/// "CC" mark.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  static const double _fontRatio = 0.36;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials(name),
          style: TextStyle(
            color: markTextColour(context),
            fontWeight: FontWeight.w700,
            fontSize: size * _fontRatio,
          ),
        ),
      ),
    );
  }
}
