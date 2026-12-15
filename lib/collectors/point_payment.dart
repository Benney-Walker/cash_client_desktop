import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// The payment a location point was taken for
/// (`LocationPointResponse.Payment`).
@immutable
class PointPayment {
  const PointPayment({
    required this.type,
    required this.amount,
    this.transactionId,
    this.status,
    this.memberName,
    this.accountNumber,
  });

  final String? transactionId;

  /// `DEPOSIT`, `SHARES`, …
  final String type;
  final Money amount;

  /// `COMPLETED`, `FAILED`, …
  final String? status;
  final String? memberName;
  final String? accountNumber;

  bool get failed => status == 'FAILED';

  String get typeLabel => switch (type) {
        'DEPOSIT' => 'Deposit',
        'SHARES' => 'Shares',
        'WITHDRAWAL' => 'Withdrawal',
        _ => type,
      };

  static PointPayment? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final type = json['type'];
    final amount = Money.fromJson(json['amount']);
    if (type is! String || amount == null) return null;
    return PointPayment(
      transactionId: jsonText(json['transactionId']),
      type: type,
      amount: amount,
      status: jsonText(json['status']),
      memberName: jsonText(json['memberName']),
      accountNumber: jsonText(json['accountNumber']),
    );
  }
}
