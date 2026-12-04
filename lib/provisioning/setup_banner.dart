import 'package:flutter/material.dart';

import '../theme/app_status_colors.dart';

/// A message above the setup form: an error, or a neutral notice such as
/// "this computer was released". Always an icon and text, never colour
/// alone.
class SetupBanner extends StatelessWidget {
  const SetupBanner({super.key, required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = AppStatusColors.of(context);
    final background = isError ? scheme.errorContainer : status.neutralContainer;
    final foreground = isError ? scheme.onErrorContainer : status.neutral;

    // Announced by screen readers as soon as it appears.
    return Semantics(
      liveRegion: true,
      child: Container(
        key: Key(isError ? 'setup.error' : 'setup.notice'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.info_outline,
              size: 20,
              color: foreground,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
