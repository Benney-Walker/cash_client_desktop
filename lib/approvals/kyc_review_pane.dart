import 'package:flutter/material.dart';

import 'approval_api.dart';
import 'kyc_review_pane_state.dart';
import 'review_queue.dart';

/// One ID document: the picture, its details and, while it can still be
/// reviewed, Approve and Reject.
class KycReviewPane extends StatefulWidget {
  const KycReviewPane({
    super.key,
    required this.api,
    required this.record,
    required this.onReviewed,
  });

  final ApprovalApi api;
  final KycRecord record;
  final OnReviewed onReviewed;

  @override
  State<KycReviewPane> createState() => KycReviewPaneState();
}
