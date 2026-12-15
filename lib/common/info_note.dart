import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A note in the design's pale yellow (dark mode: the dark note colour),
/// for rules and consequences staff should read before acting.
class InfoNote extends StatelessWidget {
  const InfoNote({super.key, required this.text});

  final String text;

  static const double _padding = 14;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: scheme.onPrimaryContainer, height: 1.45),
      ),
    );
  }
}
