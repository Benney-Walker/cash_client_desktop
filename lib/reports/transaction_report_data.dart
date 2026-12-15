import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';
import '../dashboard/dashboard_models.dart' show transactionTypeLabel, TypeTotal;
import 'transaction_row.dart';

/// The transactions report (`TransactionReport`).
@immutable
class TransactionReportData {
  const TransactionReportData({
    required this.rows,
    required this.totals,
    required this.count,
    required this.amount,
    required this.fees,
  });

  final List<TransactionRow> rows;
  final List<TypeTotal> totals;
  final int count;
  final Money amount;
  final Money fees;

  static TransactionReportData? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final rows = json['rows'];
    final totals = json['totals'];
    if (rows is! List || totals is! List) return null;
    return TransactionReportData(
      rows: rows.map(TransactionRow.fromJson).whereType<TransactionRow>().toList(),
      totals: totals.map(TypeTotal.fromJson).whereType<TypeTotal>().toList(),
      count: jsonIntOrZero(json['count']),
      amount: Money.fromJson(json['amount']) ?? Money.zero,
      fees: Money.fromJson(json['fees']) ?? Money.zero,
    );
  }
}
