import 'package:flutter/material.dart';

import '../common/dashed_border_painter.dart';
import '../theme/app_theme.dart';
import 'branch_card.dart';

/// The last card in the grid: a dashed outline with "Add branch" (chosen
/// design 18 C). It keeps the key branches.add.
class AddBranchCard extends StatelessWidget {
  const AddBranchCard({super.key, required this.onPressed});

  /// Null while the list is loading.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppTheme.cardRadius);
    final enabled = onPressed != null;
    final colour = enabled
        ? scheme.onSurface
        : scheme.onSurface.withValues(alpha: _disabledOpacity);

    return Semantics(
      button: true,
      enabled: enabled,
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: scheme.outlineVariant,
          radius: AppTheme.cardRadius,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            key: const Key('branches.add'),
            borderRadius: radius,
            onTap: onPressed,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(minHeight: BranchCard.minHeight),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: colour),
                    const SizedBox(height: 8),
                    Text(
                      'Add branch',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colour,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _disabledOpacity = 0.38;
}
