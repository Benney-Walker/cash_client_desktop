/// A collector's daily submission status (`CollectorSubmissionStatus`).
enum SubmissionStatus {
  submitted('SUBMITTED', 'Waiting'),
  approved('APPROVED', 'Approved');

  const SubmissionStatus(this.backendName, this.label);

  final String backendName;
  final String label;

  static SubmissionStatus? parse(Object? value) {
    for (final s in values) {
      if (s.backendName == value) return s;
    }
    return null;
  }
}
