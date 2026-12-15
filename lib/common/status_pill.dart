import 'package:flutter/material.dart';

import '../theme/app_status_colors.dart';
import 'status_tone.dart';

/// A status shown as a small icon and a label, so it doesn't rely on colour
/// alone. Neutral pills get a hairline border so they stay visible on grey.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final StatusTone tone;

  /// Replaces the tone's usual icon.
  final IconData? icon;

  static const double _iconSize = 14;
  static const double _fontSize = 12;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground, toneIcon) = switch (tone) {
      StatusTone.success => (
          status.successContainer,
          status.success,
          Icons.check_circle,
        ),
      StatusTone.warning => (
          status.warningContainer,
          status.warning,
          Icons.schedule,
        ),
      StatusTone.danger => (
          status.dangerContainer,
          status.danger,
          Icons.cancel_outlined,
        ),
      StatusTone.neutral => (
          status.neutralContainer,
          status.neutral,
          Icons.remove_circle_outline,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: tone == StatusTone.neutral
            ? Border.all(color: scheme.outlineVariant)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? toneIcon, size: _iconSize, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontSize: _fontSize,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
