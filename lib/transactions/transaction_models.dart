export '../common/money.dart';
export 'account_details.dart';
export 'counter_settings.dart';
export 'transaction_draft.dart';
export 'transaction_kind.dart';
export 'transaction_record.dart';

/// An account number shown with only its last 4 digits, as the backend's
/// member SMS does: "•••• 4567".
String maskedAccount(String accountNumber) {
  final n = accountNumber.trim();
  if (n.length <= 4) return n;
  return '•••• ${n.substring(n.length - 4)}';
}
