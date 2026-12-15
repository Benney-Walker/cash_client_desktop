import 'package:flutter/material.dart';

import 'mark_text_colour.dart';
import 'names.dart';

/// The staff member's initials on a round badge, in the same colours as the
/// "CC" mark, or grey with dark letters when [quiet] (a card that isn't
/// chosen).
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.quiet = false,
  });

  final String name;
  final double size;
  final bool quiet;

  static const double _fontRatio = 0.36;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: quiet ? scheme.surfaceContainer : scheme.primary,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials(name),
          style: TextStyle(
            color: quiet ? scheme.onSurface : markTextColour(context),
            fontWeight: FontWeight.w700,
            fontSize: size * _fontRatio,
          ),
        ),
      ),
    );
  }
}
