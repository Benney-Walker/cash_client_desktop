import 'package:flutter/material.dart';

import 'submission_api.dart';
import 'submission_details_pane_state.dart';

/// One submission: totals, the cash count and Approve while it's waiting,
/// and its payments. Give it a key per submission so it starts fresh.
class SubmissionDetailsPane extends StatefulWidget {
  const SubmissionDetailsPane({
    super.key,
    required this.api,
    required this.submissionId,
    required this.onApproved,
  });

  final SubmissionApi api;
  final String submissionId;

  /// After an approval, so the list can drop it from Waiting.
  final VoidCallback onApproved;

  @override
  State<SubmissionDetailsPane> createState() => SubmissionDetailsPaneState();
}
