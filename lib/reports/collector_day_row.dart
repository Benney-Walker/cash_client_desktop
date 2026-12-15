import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// A collector's day in the collections report
/// (`CollectorCollectionsReport.Day`).
@immutable
class CollectorDayRow {
  const CollectorDayRow({
    required this.date,
    required this.collectorName,
    required this.payments,
    required this.amount,
    required this.failedPayments,
    this.branchName,
  });

  final DateTime date;
  final String collectorName;
  final String? branchName;
  final int payments;
  final Money amount;
  final int failedPayments;

  static CollectorDayRow? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final date = DateTime.tryParse(jsonText(json['date']) ?? '');
    final amount = Money.fromJson(json['amount']);
    if (date == null || amount == null) return null;
    return CollectorDayRow(
      date: date,
      collectorName: jsonText(json['collectorName']) ?? jsonText(json['collectorStaffId']) ?? '—',
      branchName: jsonText(json['branchName']),
      payments: jsonIntOrZero(json['payments']),
      amount: amount,
      failedPayments: jsonIntOrZero(json['failedPayments']),
    );
  }
}
