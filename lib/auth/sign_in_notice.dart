import 'package:flutter/material.dart';

import '../theme/app_status_colors.dart';

/// A neutral message, such as "your session has ended". Not an error, so it
/// uses the neutral status colours, with an icon as well as text.
class SignInNotice extends StatelessWidget {
  const SignInNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);

    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('login.notice'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: status.neutralContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 20, color: status.neutral),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: status.neutral),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
