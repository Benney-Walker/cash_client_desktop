import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A section in the redesign: a 20 px bold heading (with an optional note
/// on the right) above a bordered box.
class SectionBlock extends StatelessWidget {
  const SectionBlock({
    super.key,
    required this.title,
    required this.child,
    this.note,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  });

  final String title;
  final Widget child;

  /// Small grey text at the right of the heading.
  final Widget? note;
  final EdgeInsetsGeometry padding;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final note = this.note;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: Text(title, style: textTheme.titleLarge)),
            if (note != null)
              DefaultTextStyle.merge(
                style: textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
                child: note,
              ),
          ],
        ),
        const SizedBox(height: _gap),
        Container(
          padding: padding,
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          ),
          child: child,
        ),
      ],
    );
  }
}
