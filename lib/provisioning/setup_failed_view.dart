import 'package:flutter/material.dart';

import '../common/gradient_button.dart';
import 'setup_banner.dart';

/// Shown when setup can't even start: the computer's ID or stored setup
/// couldn't be read, or this copy was built without the setup server.
class SetupFailedView extends StatelessWidget {
  const SetupFailedView({
    super.key,
    required this.message,
    required this.busy,
    required this.onRetry,
  });

  final String message;
  final bool busy;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('setup.failed'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "This computer can't be set up",
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 24),
        SetupBanner(message: message, isError: true),
        const SizedBox(height: 24),
        GradientButton(
          key: const Key('setup.retry'),
          onPressed: busy ? null : onRetry,
          child: const Text('Try again'),
        ),
      ],
    );
  }
}
