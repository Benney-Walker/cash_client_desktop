import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../common/selectable_list_tile.dart';
import 'submission_models.dart';

/// One collector's day in the list (chosen design 10 B): name, branch and
/// time, and the expected cash.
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

  @override
  Widget build(BuildContext context) {
    final when = item.submittedAt;
    final details = [
      item.branchName,
      if (when != null) dateAndTime(when),
    ].whereType<String>().join(' · ');

    return SelectableListTile(
      key: Key('sub.item.${item.submissionId}'),
      title: item.collectorName,
      subtitle: details.isEmpty ? null : Text(details),
      selected: selected,
      onTap: onTap,
      trailing: Text(
        item.expectedAmount.plain,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
      ),
    );
  }
}
