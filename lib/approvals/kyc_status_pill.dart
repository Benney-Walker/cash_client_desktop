import 'package:flutter/material.dart';

import '../common/step_flow.dart';
import 'approval_api.dart';

StatusPill kycStatusPill(KycReviewStatus status) => switch (status) {
      KycReviewStatus.manualReview => const StatusPill(
          label: 'Needs review', tone: StatusTone.warning),
      KycReviewStatus.pending => const StatusPill(
          label: 'Waiting for the automatic check',
          tone: StatusTone.neutral,
          icon: Icons.hourglass_empty,
        ),
      KycReviewStatus.verified =>
        const StatusPill(label: 'Verified', tone: StatusTone.success),
      KycReviewStatus.rejected =>
        const StatusPill(label: 'Rejected', tone: StatusTone.danger),
    };
