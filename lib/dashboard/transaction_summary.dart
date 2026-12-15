import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'type_total.dart';

/// The transactions report for the period (`TransactionReport`): only its
/// totals; the dashboard doesn't need the daily rows.
@immutable
class TransactionSummary {
  const TransactionSummary({
    required this.byType,
    required this.count,
    required this.amount,
    required this.fees,
  });

  final List<TypeTotal> byType;
  final int count;
  final Money amount;
  final Money fees;

  Money _total(String type) =>
      byType.where((t) => t.type == type).firstOrNull?.amount ?? Money.zero;

  Money get deposits => _total('DEPOSIT');
  Money get withdrawals => _total('WITHDRAWAL');

  static TransactionSummary? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final totals = json['totals'];
    final count = json['count'];
    if (totals is! List || count is! num) return null;
    return TransactionSummary(
      byType: totals.map(TypeTotal.fromJson).whereType<TypeTotal>().toList()
        ..sort((a, b) => b.amount.compareTo(a.amount)),
      count: count.toInt(),
      amount: Money.fromJson(json['amount']) ?? Money.zero,
      fees: Money.fromJson(json['fees']) ?? Money.zero,
    );
  }
}
