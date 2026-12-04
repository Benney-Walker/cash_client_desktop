import 'package:flutter/material.dart';

import '../common/gradient_button.dart';
import '../theme/app_gradients.dart';
import 'setup_banner.dart';
import 'setup_code_formatter.dart';

/// Step 1: the setup code from the credit union's administrator.
class SetupCodeForm extends StatelessWidget {
  const SetupCodeForm({
    super.key,
    required this.controller,
    required this.busy,
    required this.onSubmit,
    required this.onChanged,
    this.error,
    this.notice,
  });

  static const String codeHint = 'K7MQ-3XWP-9HDA';

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSubmit;
  final VoidCallback onChanged;
  final String? error;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = this.error;
    final notice = this.notice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Enter your setup code',
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          "Your credit union's administrator gives you this code. You only "
          'need it once on this computer.',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        if (notice != null && error == null) ...[
          SetupBanner(message: notice, isError: false),
          const SizedBox(height: 16),
        ],
        if (error != null) ...[
          SetupBanner(message: error, isError: true),
          const SizedBox(height: 16),
        ],
        TextField(
          key: const Key('setup.code'),
          controller: controller,
          autofocus: true,
          enabled: !busy,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: const [SetupCodeFormatter()],
          onChanged: (_) => onChanged(),
          onSubmitted: (_) => onSubmit(),
          style: textTheme.titleMedium?.copyWith(letterSpacing: 2),
          decoration: const InputDecoration(
            labelText: 'Setup code',
            hintText: codeHint,
          ),
        ),
        const SizedBox(height: 24),
        GradientButton(
          key: const Key('setup.submit'),
          onPressed: busy ? null : onSubmit,
          child: busy ? _busyLabel(context) : const Text('Set up'),
        ),
      ],
    );
  }

  Widget _busyLabel(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppGradients.of(context).onButton,
          ),
        ),
        const SizedBox(width: 10),
        const Text('Setting up…'),
      ],
    );
  }
}
