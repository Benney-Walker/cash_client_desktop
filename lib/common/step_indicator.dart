import 'package:flutter/material.dart';

import '../theme/app_gradients.dart';

/// The row of numbered steps above the card: done steps get a check, the
/// current one the gradient.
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gradients = AppGradients.of(context);

    return Semantics(
      label: 'Step ${current + 1} of ${titles.length}: ${titles[current]}',
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < titles.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Divider(
                    indent: 8,
                    endIndent: 8,
                    color: i <= current ? scheme.primary : scheme.outline,
                  ),
                ),
              Row(
                key: Key('$keyPrefix.step$i'),
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: i == current ? gradients.button : null,
                      color: i < current ? scheme.primaryContainer : null,
                      border: i > current
                          ? Border.all(color: scheme.outline, width: 1.5)
                          : null,
                    ),
                    child: i < current
                        ? Icon(Icons.check,
                            size: 16, color: scheme.onPrimaryContainer)
                        : Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: i == current
                                  ? gradients.onButton
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    titles[i],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          i == current ? FontWeight.w600 : FontWeight.w400,
                      color: i == current
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
