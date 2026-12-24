import '../common/step_flow.dart';
import 'approval_api.dart';

StatusPill kycStatusPill(KycReviewStatus status) => switch (status) {
      KycReviewStatus.manualReview => const StatusPill(
          label: 'Needs review', tone: StatusTone.warning),
      KycReviewStatus.verified =>
        const StatusPill(label: 'Verified', tone: StatusTone.success),
      KycReviewStatus.rejected =>
        const StatusPill(label: 'Rejected', tone: StatusTone.danger),
    };
