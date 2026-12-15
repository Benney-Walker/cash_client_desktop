import 'package:flutter/material.dart';

import '../common/gradient_button.dart';
import '../common/info_note.dart';
import '../common/labelled_field.dart';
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
  static const String tiedNote =
      'This computer will only work with the credit union that owns this '
      'code. Only Bynex Labs can change that.';
  static const double _gap = 20;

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
        Text('Enter your setup code', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          "Your credit union's administrator gives you this code. You only "
          'need it once on this computer.',
          style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: _gap),
        if (notice != null && error == null) ...[
          SetupBanner(message: notice, isError: false),
          const SizedBox(height: 16),
        ],
        if (error != null) ...[
          SetupBanner(message: error, isError: true),
          const SizedBox(height: 16),
        ],
        LabelledField(
          label: 'Setup code',
          child: TextField(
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
            decoration: const InputDecoration(hintText: codeHint),
          ),
        ),
        const SizedBox(height: _gap),
        const InfoNote(text: tiedNote),
        const SizedBox(height: _gap),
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
