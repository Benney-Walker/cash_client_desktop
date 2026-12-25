import '../api/json_values.dart';

/// Where a member's ID document stands (`kyc.status`, section 18).
enum KycState {
  notSubmitted('NOT_SUBMITTED', 'ID not added'),
  // Every upload waits for a person since 24 December 2026 (banking
  // backend PR #34), so there is no separate automatic-check state.
  underReview('MANUAL_REVIEW', 'ID under review'),
  verified('VERIFIED', 'ID verified'),
  rejected('REJECTED', 'ID rejected');

  const KycState(this.backendName, this.label);

  final String backendName;
  final String label;

  static KycState? parse(Object? value) =>
      enumByBackendName(KycState.values, value, (s) => s.backendName);
}
