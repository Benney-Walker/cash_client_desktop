import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// One active loan in the portfolio report (`LoanPortfolioReport.Loan`).
@immutable
class PortfolioLoan {
  const PortfolioLoan({
    required this.loanId,
    required this.memberName,
    required this.productName,
    required this.amount,
    required this.outstanding,
    required this.overdue,
    this.branchName,
    this.disbursementDate,
    this.nextDueDate,
  });

  final String loanId;
  final String memberName;
  final String? branchName;
  final String productName;
  final Money amount;
  final Money outstanding;
  final Money overdue;
  final DateTime? disbursementDate;
  final DateTime? nextDueDate;

  bool get isOverdue => overdue.isPositive;

  static PortfolioLoan? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonText(json['loanId']);
    final amount = Money.fromJson(json['amount']);
    if (id == null || amount == null) return null;
    return PortfolioLoan(
      loanId: id,
      memberName: jsonText(json['memberName']) ?? 'Member',
      branchName: jsonText(json['branchName']),
      productName: jsonText(json['productName']) ?? 'Loan',
      amount: amount,
      outstanding: Money.fromJson(json['outstanding']) ?? Money.zero,
      overdue: Money.fromJson(json['overdue']) ?? Money.zero,
      disbursementDate:
          DateTime.tryParse(jsonText(json['disbursementDate']) ?? ''),
      nextDueDate: DateTime.tryParse(jsonText(json['nextDueDate']) ?? ''),
    );
  }
}
