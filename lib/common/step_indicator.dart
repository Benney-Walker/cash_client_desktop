import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Where a step-by-step form is (chosen design 08 C, also used by Apply
/// for a loan and Add staff): "Step 3 of 5 · Account", "Next: ID document"
/// and a yellow progress bar.
class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.titles,
    required this.current,
    required this.keyPrefix,
  });

  final List<String> titles;
  final int current;
  final String keyPrefix;

  static const double _barHeight = 8;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final count = titles.length;
    final position = current + 1;
    final isLast = position >= count;

    return Semantics(
      label: 'Step $position of $count: ${titles[current]}',
      child: ExcludeSemantics(
        child: Column(
          key: Key('$keyPrefix.progress'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Step $position of $count · ${titles[current]}',
                    key: Key('$keyPrefix.step$current'),
                    style: textTheme.labelMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (!isLast)
                  Text(
                    'Next: ${titles[current + 1]}',
                    style: textTheme.labelMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(_barHeight / 2),
              child: LinearProgressIndicator(
                value: position / count,
                minHeight: _barHeight,
                color: AppColors.accent,
                backgroundColor: theme.brightness == Brightness.dark
                    ? scheme.outlineVariant
                    : scheme.surfaceContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
