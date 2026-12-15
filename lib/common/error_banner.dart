import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A failed request, announced to screen readers, with an optional button
/// that takes the user to where the problem can be fixed.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionKey,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = actionLabel;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, size: 20, color: scheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: scheme.onErrorContainer),
                  ),
                  if (label != null && onAction != null)
                    TextButton(
                      key: actionKey,
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.onErrorContainer,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: onAction,
                      child: Text(label),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
