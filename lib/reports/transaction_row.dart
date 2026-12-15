import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';
import '../dashboard/dashboard_models.dart' show transactionTypeLabel, TypeTotal;

/// One row of the transactions report: a day, a branch, a type
/// (`TransactionReport.Row`).
@immutable
class TransactionRow {
  const TransactionRow({
    required this.date,
    required this.type,
    required this.count,
    required this.amount,
    required this.fees,
    this.branchName,
  });

  final DateTime date;
  final String? branchName;
  final String type;
  final int count;
  final Money amount;
  final Money fees;

  String get typeLabel => transactionTypeLabel(type);

  static TransactionRow? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final date = DateTime.tryParse(jsonText(json['date']) ?? '');
    final type = jsonText(json['type']);
    final amount = Money.fromJson(json['amount']);
    if (date == null || type == null || amount == null) return null;
    return TransactionRow(
      date: date,
      branchName: jsonText(json['branchName']),
      type: type,
      count: jsonIntOrZero(json['count']),
      amount: amount,
      fees: Money.fromJson(json['fees']) ?? Money.zero,
    );
  }
}
