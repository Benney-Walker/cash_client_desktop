/// The ID documents the backend accepts (`KycDocumentType`).
enum KycDocumentType {
  ghanaCard('ECOWAS_CARD', 'Ghana Card', 'GHA-123456789-0'),
  voterCard('VOTER_CARD', "Voter's ID card", null);

  const KycDocumentType(this.backendName, this.label, this.example);

  final String backendName;
  final String label;

  /// An example ID number, or null when the format isn't fixed yet (the
  /// voter card format is still to be decided on the backend).
  final String? example;

  // Same rule as the backend's IdNumberRules.
  static final _ghanaCardPin = RegExp(r'^GHA-\d{9}-\d$');

  /// The ID number as the backend stores it: trimmed and in capitals
  /// (`KycService.normalizeIdNumber`).
  static String normalize(String idNumber) => idNumber.trim().toUpperCase();

  /// Why [idNumber] would be refused for this document, or null if it's
  /// fine. Mirrors `normalizeIdNumber` and `IdNumberRules`.
  String? problemWith(String idNumber) {
    final normalized = normalize(idNumber);
    if (normalized.isEmpty) return 'Enter the ID number';
    if (normalized.length > 50) return 'Use at most 50 characters';
    if (this == ghanaCard && !_ghanaCardPin.hasMatch(normalized)) {
      return 'A Ghana Card number looks like GHA-123456789-0';
    }
    return null;
  }
}
