import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';
import 'portfolio_row.dart';

/// The loan portfolio report (`LoanPortfolioReport`).
@immutable
class PortfolioReportData {
  const PortfolioReportData({
    required this.loans,
    required this.activeLoans,
    required this.overdueLoans,
    required this.amountLent,
    required this.outstanding,
    required this.overdue,
    this.asOf,
  });

  final DateTime? asOf;
  final List<PortfolioRow> loans;
  final int activeLoans;
  final int overdueLoans;
  final Money amountLent;
  final Money outstanding;
  final Money overdue;

  static PortfolioReportData? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final loans = json['loans'];
    if (loans is! List) return null;
    return PortfolioReportData(
      asOf: DateTime.tryParse(jsonText(json['asOf']) ?? ''),
      loans: loans.map(PortfolioRow.fromJson).whereType<PortfolioRow>().toList(),
      activeLoans: jsonIntOrZero(json['activeLoans']),
      overdueLoans: jsonIntOrZero(json['overdueLoans']),
      amountLent: Money.fromJson(json['amountLent']) ?? Money.zero,
      outstanding: Money.fromJson(json['outstanding']) ?? Money.zero,
      overdue: Money.fromJson(json['overdue']) ?? Money.zero,
    );
  }
}
