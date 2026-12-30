import 'package:flutter/material.dart';

import 'submission_api.dart';
import 'submissions_tab.dart';
import 'submissions_page_state.dart';

/// The Daily submissions section (option S3, owner decisions 24 November
/// 2026): collectors' handed-in days on the left; the chosen one on the
/// right with its totals, payments and, while it's waiting, the cash-count
/// helper and Approve. A third tab, "Not submitted" (30 December 2026),
/// lists collectors' earlier days not handed in yet.
///
/// There's no rejection (backend decision): a count below the expected
/// cash can't be approved, so Approve stays off until the count reaches
/// it. A surplus is approved directly and recorded by the backend.
class SubmissionsPage extends StatefulWidget {
  const SubmissionsPage({
    super.key,
    required this.api,
    this.scopeBranch,
    this.initialTab = SubmissionsTab.waiting,
  });

  final SubmissionApi api;

  /// The tab to open on; the dashboard's "Collector days not submitted"
  /// card opens [SubmissionsTab.notSubmitted].
  final SubmissionsTab initialTab;

  /// An Agent's branch: the backend lists only its collectors' days, so the
  /// title says so (option B2).
  final String? scopeBranch;

  @override
  State<SubmissionsPage> createState() => SubmissionsPageState();
}
