import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// One payment a collector recorded during the day
/// (`CollectorPaymentResponse`).
@immutable
class SubmissionPayment {
  const SubmissionPayment({
    required this.transactionId,
    required this.amount,
    required this.accountNumber,
    required this.memberName,
    this.type,
    this.completed = true,
    this.failureReason,
    this.createdAt,
  });

  final String transactionId;
  final Money amount;
  final String accountNumber;
  final String memberName;

  /// `SAVINGS` or `SHARES`.
  final String? type;

  /// False for a payment the backend couldn't apply (`FAILED`); its cash
  /// isn't part of the expected amount.
  final bool completed;
  final String? failureReason;

  /// When the collector recorded it, on the phone.
  final DateTime? createdAt;

  String get typeLabel => switch (type) {
        'SHARES' => 'Shares',
        'SAVINGS' => 'Savings',
        _ => type ?? '',
      };

  static SubmissionPayment? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonTextAsSent(json['transactionId']);
    final amount = Money.fromJson(json['amount']);
    if (id == null || amount == null) return null;
    return SubmissionPayment(
      transactionId: id,
      amount: amount,
      accountNumber: jsonTextAsSent(json['accountNumber']) ?? '',
      memberName: jsonTextAsSent(json['memberName']) ?? '',
      type: jsonTextAsSent(json['type']),
      completed: json['status'] != 'FAILED',
      failureReason: jsonTextAsSent(json['failureReason']),
      createdAt: jsonTime(json['createdAt']),
    );
  }
}
