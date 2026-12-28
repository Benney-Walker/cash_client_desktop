import 'package:flutter/material.dart';

/// The yellow bar across the top of every page while the financial
/// settings have never been saved (owner decisions 28 December 2026).
/// Managers get "Set them now" ([onSetNow]); Agents, who can't set them,
/// get the note alone.
class SettingsNotSetBar extends StatelessWidget {
  const SettingsNotSetBar({super.key, this.onSetNow});

  static const _k = 'settingsNotSet';
  static const _managerText = "The financial settings aren't set yet. "
      'Nothing can be recorded until they are.';
  static const _agentText = 'A manager must set the financial settings '
      'before anything can be recorded.';

  /// Opens Financial settings; null for Agents.
  final VoidCallback? onSetNow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onSetNow = this.onSetNow;
    return Material(
      key: const Key(_k),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                color: scheme.onPrimaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                onSetNow == null ? _agentText : _managerText,
                style: TextStyle(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onSetNow != null)
              FilledButton(
                key: const Key('$_k.setNow'),
                onPressed: onSetNow,
                child: const Text('Set them now'),
              ),
          ],
        ),
      ),
    );
  }
}
