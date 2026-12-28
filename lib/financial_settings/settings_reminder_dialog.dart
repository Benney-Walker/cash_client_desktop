import 'package:flutter/material.dart';

/// The pop-up a Manager sees after signing in while the financial settings
/// have never been saved (owner decision 28 December 2026). It answers
/// true for "Go to Financial settings", false or null for Later.
class SettingsReminderDialog extends StatelessWidget {
  const SettingsReminderDialog({super.key});

  static const _k = 'settingsReminder';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      key: const Key(_k),
      icon: Icon(Icons.warning_amber_rounded, color: scheme.onSurface),
      title: const Text('Set the financial settings first'),
      content: const Text(
        "Deposits, withdrawals, new members and loans can't be recorded "
        'until a manager sets the withdrawal fee, limits and first-deposit '
        'rules.',
      ),
      actions: [
        TextButton(
          key: const Key('$_k.later'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Later'),
        ),
        FilledButton(
          key: const Key('$_k.go'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Go to Financial settings'),
        ),
      ],
    );
  }
}
