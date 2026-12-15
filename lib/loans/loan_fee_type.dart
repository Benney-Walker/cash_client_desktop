/// How a product's processing fee is worked out (`LoanFeeType`).
enum LoanFeeType {
  flat('FLAT', 'Fixed amount'),
  percentage('PERCENTAGE', 'Percentage of the loan');

  const LoanFeeType(this.backendName, this.label);

  final String backendName;
  final String label;

  static LoanFeeType? parse(Object? value) {
    for (final t in values) {
      if (t.backendName == value) return t;
    }
    return null;
  }
}
