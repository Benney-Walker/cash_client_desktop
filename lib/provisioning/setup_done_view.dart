import 'package:flutter/material.dart';

import '../common/gradient_button.dart';
import '../common/gradient_icon_tile.dart';

/// Step 2: which credit union this computer now belongs to.
///
/// The company backend ties the computer as soon as the code is accepted,
/// and the name only comes back inside the signed config, so this step
/// reports the result rather than asking first (CASH_CLIENT_DESKTOP.md
/// section 31).
class SetupDoneView extends StatelessWidget {
  const SetupDoneView({
    super.key,
    required this.creditUnionName,
    required this.onContinue,
  });

  final String creditUnionName;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      key: const Key('setup.done'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'This computer is set up',
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const GradientIconTile(icon: Icons.account_balance_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  creditUnionName,
                  key: const Key('setup.creditUnion'),
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'This computer now works only with this credit union. If that '
          "isn't yours, contact Bynex Labs to release it.",
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        GradientButton(
          key: const Key('setup.continue'),
          onPressed: onContinue,
          child: const Text('Continue to sign in'),
        ),
      ],
    );
  }
}
