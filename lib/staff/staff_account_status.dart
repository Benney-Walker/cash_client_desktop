/// Whether a staff account can sign in (`StaffStatus`).
enum StaffAccountStatus {
  active('ACTIVE', 'Active'),
  inactive('INACTIVE', 'Inactive');

  const StaffAccountStatus(this.backendName, this.label);

  final String backendName;
  final String label;

  static StaffAccountStatus? parse(Object? value) {
    for (final s in values) {
      if (s.backendName == value) return s;
    }
    return null;
  }
}
