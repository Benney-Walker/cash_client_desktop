import '../api/enum_by_backend_name.dart';

// What the Members page reads: search results and member details, as the
// backend sends them (CASH_CLIENT_DESKTOP.md section 20). Fields the backend
// doesn't send (yet, or for an Agent looking at another branch's member)
// are null, and the page leaves them out.

/// A member's membership status (`MembershipStatus`).
enum MembershipStatus {
  pending('PENDING', 'Pending'),
  active('ACTIVE', 'Active'),
  inactive('INACTIVE', 'Inactive'),
  suspended('SUSPENDED', 'Suspended');

  const MembershipStatus(this.backendName, this.label);

  final String backendName;
  final String label;

  static MembershipStatus? parse(Object? value) =>
      enumByBackendName(MembershipStatus.values, value, (s) => s.backendName);
}
