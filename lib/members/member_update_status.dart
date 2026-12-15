/// Where a member update request stands (`MemberUpdateStatus`).
enum MemberUpdateStatus {
  pending('PENDING', 'Waiting'),
  approved('APPROVED', 'Approved'),
  rejected('REJECTED', 'Rejected');

  const MemberUpdateStatus(this.backendName, this.label);

  final String backendName;
  final String label;

  static MemberUpdateStatus? parse(Object? value) {
    for (final s in values) {
      if (s.backendName == value) return s;
    }
    return null;
  }
}
