/// The ID document review statuses the queue can show (`KycStatus`).
///
/// `MANUAL_REVIEW` is the queue proper. Since 24 December 2026 every upload
/// goes straight there: the backend has no automatic check any more, and
/// its V52 moved the `PENDING` records that waited for one to
/// `MANUAL_REVIEW` (banking backend PR #34).
enum KycReviewStatus {
  manualReview('MANUAL_REVIEW', 'Needs review'),
  verified('VERIFIED', 'Verified'),
  rejected('REJECTED', 'Rejected');

  const KycReviewStatus(this.backendName, this.label);

  final String backendName;
  final String label;

  /// Approve and Reject only work on these (`KycService.reviewableRecord`).
  bool get reviewable => this == manualReview;

  static KycReviewStatus? parse(Object? value) {
    for (final s in values) {
      if (s.backendName == value) return s;
    }
    return null;
  }
}
