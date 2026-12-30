import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/dates.dart';
import '../common/money.dart';

/// One collector's day with payments not yet handed in
/// (`UnsubmittedCollectionResponse`, banking PR #46): the cash they still
/// hold for it. [amount] is the completed payments, the cash to hand in;
/// failed ones are counted apart.
@immutable
class UnsubmittedDay {
  const UnsubmittedDay({
    required this.collectorStaffId,
    required this.collectorName,
    required this.date,
    required this.paymentCount,
    required this.amount,
    this.branchName,
    this.failedCount = 0,
    this.failedAmount = Money.zero,
  });

  final String collectorStaffId;
  final String collectorName;
  final String? branchName;
  final DateTime date;
  final int paymentCount;
  final Money amount;
  final int failedCount;
  final Money failedAmount;

  /// Null for a row the app can't read.
  static UnsubmittedDay? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final staffId = jsonTextAsSent(json['collectorStaffId']);
    final date = parseIsoDate(jsonTextAsSent(json['date']) ?? '');
    final amount = Money.fromJson(json['amount']);
    if (staffId == null || date == null || amount == null) return null;
    final count = json['paymentCount'];
    final failed = json['failedCount'];
    return UnsubmittedDay(
      collectorStaffId: staffId,
      collectorName: jsonName(json['collectorName']) ?? 'Collector',
      branchName: jsonName(json['branchName']),
      date: date,
      paymentCount: count is int ? count : 0,
      amount: amount,
      failedCount: failed is int ? failed : 0,
      failedAmount: Money.fromJson(json['failedAmount']) ?? Money.zero,
    );
  }
}
