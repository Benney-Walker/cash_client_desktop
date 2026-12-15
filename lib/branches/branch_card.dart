import 'package:flutter/material.dart';

import '../common/accent_tile.dart';
import '../common/status_pill.dart';
import '../common/status_tone.dart';
import '../theme/app_theme.dart';
import 'branch.dart';

/// One branch as a card (chosen design 18 C): the yellow branch tile, the
/// name, where it is, and "Just added" right after it was added.
class BranchCard extends StatelessWidget {
  const BranchCard({super.key, required this.branch, this.justAdded = false});

  final Branch branch;
  final bool justAdded;

  static const double minHeight = 120;
  static const double _nameSize = 17;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final location = branch.location;

    return Container(
      constraints: const BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AccentTile(icon: Icons.store_outlined),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  branch.name,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: _nameSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (justAdded)
                const StatusPill(
                  key: Key('branches.justAdded'),
                  label: 'Just added',
                  tone: StatusTone.warning,
                ),
            ],
          ),
          if (location != null) ...[
            const SizedBox(height: 2),
            Text(
              location,
              style: textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
