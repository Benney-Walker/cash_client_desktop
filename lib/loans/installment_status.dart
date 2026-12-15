/// An installment's state (`ScheduleStatus`).
enum InstallmentStatus {
  pending('PENDING', 'Due later'),
  paid('PAID', 'Paid'),
  overdue('OVERDUE', 'Overdue');

  const InstallmentStatus(this.backendName, this.label);

  final String backendName;
  final String label;

  static InstallmentStatus? parse(Object? value) {
    for (final s in values) {
      if (s.backendName == value) return s;
    }
    return null;
  }
}
