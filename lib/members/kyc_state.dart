import '../api/enum_by_backend_name.dart';

/// Where a member's ID document stands (`kyc.status`, section 18).
enum KycState {
  notSubmitted('NOT_SUBMITTED', 'ID not added'),
  pending('PENDING', 'ID under review'),
  manualReview('MANUAL_REVIEW', 'ID under manual review'),
  verified('VERIFIED', 'ID verified'),
  rejected('REJECTED', 'ID rejected');

  const KycState(this.backendName, this.label);

  final String backendName;
  final String label;

  static KycState? parse(Object? value) =>
      enumByBackendName(KycState.values, value, (s) => s.backendName);
}
