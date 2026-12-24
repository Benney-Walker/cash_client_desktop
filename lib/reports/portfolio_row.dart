import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// One loan in the portfolio report (`LoanPortfolioReport.Loan`).
@immutable
class PortfolioRow {
  const PortfolioRow({
    required this.memberName,
    required this.productName,
    required this.amount,
    required this.totalToRepay,
    required this.paid,
    required this.outstanding,
    required this.overdue,
    this.branchName,
    this.disbursementDate,
    this.nextDueDate,
  });

  final String memberName;
  final String? branchName;
  final String productName;
  final DateTime? disbursementDate;
  final Money amount;
  final Money totalToRepay;
  final Money paid;
  final Money outstanding;
  final Money overdue;
  final DateTime? nextDueDate;

  static PortfolioRow? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final amount = Money.fromJson(json['amount']);
    if (amount == null) return null;
    return PortfolioRow(
      memberName: jsonText(json['memberName']) ?? '—',
      branchName: jsonName(json['branchName']),
      productName: jsonText(json['productName']) ?? '—',
      disbursementDate: DateTime.tryParse(jsonText(json['disbursementDate']) ?? ''),
      amount: amount,
      totalToRepay: Money.fromJson(json['totalToRepay']) ?? Money.zero,
      paid: Money.fromJson(json['paid']) ?? Money.zero,
      outstanding: Money.fromJson(json['outstanding']) ?? Money.zero,
      overdue: Money.fromJson(json['overdue']) ?? Money.zero,
      nextDueDate: DateTime.tryParse(jsonText(json['nextDueDate']) ?? ''),
    );
  }
}
