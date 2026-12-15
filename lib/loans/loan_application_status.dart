/// Where an application stands (`ApplicationStatus`).
enum LoanApplicationStatus {
  pending('PENDING', 'Waiting'),
  approved('APPROVED', 'Approved'),
  rejected('REJECTED', 'Rejected');

  const LoanApplicationStatus(this.backendName, this.label);

  final String backendName;
  final String label;

  static LoanApplicationStatus? parse(Object? value) {
    for (final s in values) {
      if (s.backendName == value) return s;
    }
    return null;
  }
}
