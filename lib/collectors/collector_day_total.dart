import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// A collector's totals for one day, from the collector collections report
/// (`CollectorCollectionsReport.Day`).
@immutable
class CollectorDayTotal {
  const CollectorDayTotal({
    required this.collectorStaffId,
    required this.payments,
    required this.amount,
    this.failedPayments = 0,
  });

  final String collectorStaffId;
  final int payments;
  final Money amount;
  final int failedPayments;

  static CollectorDayTotal? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonText(json['collectorStaffId']);
    final payments = jsonDouble(json['payments']);
    final amount = Money.fromJson(json['amount']);
    if (id == null || payments == null || amount == null) return null;
    return CollectorDayTotal(
      collectorStaffId: id,
      payments: payments.round(),
      amount: amount,
      failedPayments: jsonDouble(json['failedPayments'])?.round() ?? 0,
    );
  }
}
