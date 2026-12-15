import 'package:flutter/material.dart';

import 'approval_api.dart';
import 'member_update_review_pane_state.dart';
import 'review_queue.dart';

/// One member update request: current and proposed values side by side and,
/// while it's waiting, Approve and Reject.
class MemberUpdateReviewPane extends StatefulWidget {
  const MemberUpdateReviewPane({
    super.key,
    required this.api,
    required this.request,
    required this.onReviewed,
  });

  final ApprovalApi api;
  final MemberUpdateRequestRecord request;
  final OnReviewed onReviewed;

  @override
  State<MemberUpdateReviewPane> createState() =>
      MemberUpdateReviewPaneState();
}
