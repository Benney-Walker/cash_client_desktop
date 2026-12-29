import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One card of Settings (chosen design A, 29 December 2026): a 12 px
/// rounded card with a hairline border, and a bold [title] when it has
/// one.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  static const double _padding = 18;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = this.title;
    // A Material, not a coloured box, so the rows inside keep their tap
    // ripple.
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
