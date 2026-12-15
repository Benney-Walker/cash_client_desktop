/// The ID document review statuses the queue can show (`KycStatus`).
///
/// `MANUAL_REVIEW` is the queue proper: the automatic check couldn't decide.
/// `PENDING` documents are still waiting for that check, but an
/// Administrator can review them too.
enum KycReviewStatus {
  manualReview('MANUAL_REVIEW', 'Needs review'),
  pending('PENDING', 'Automatic check'),
  verified('VERIFIED', 'Verified'),
  rejected('REJECTED', 'Rejected');

  const KycReviewStatus(this.backendName, this.label);

  final String backendName;
  final String label;

  /// Approve and Reject only work on these (`KycService.reviewableRecord`).
  bool get reviewable => this == manualReview || this == pending;

  static KycReviewStatus? parse(Object? value) {
    for (final s in values) {
      if (s.backendName == value) return s;
    }
    return null;
  }
}
