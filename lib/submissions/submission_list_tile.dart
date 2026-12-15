import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'submission_models.dart';

/// One collector's day in the list (chosen design 10 B): name, branch and
/// time, and the expected cash. The chosen one is pale yellow with a
/// yellow bar on its left edge.
class SubmissionListTile extends StatelessWidget {
  const SubmissionListTile({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final CollectorSubmission item;
  final bool selected;
  final VoidCallback onTap;

  static const double _barWidth = 4;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final when = item.submittedAt;
    final details = [
      item.branchName,
      if (when != null) dateAndTime(when),
    ].whereType<String>().join(' · ');
    final radius = BorderRadius.circular(AppTheme.controlRadius);

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          key: Key('sub.item.${item.submissionId}'),
          color: selected ? scheme.primaryContainer : Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: selected ? AppColors.accent : Colors.transparent,
                    width: _barWidth,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.collectorName,
                          style: textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (details.isNotEmpty)
                          Text(
                            details,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    item.expectedAmount.plain,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
