import 'package:flutter/foundation.dart';

import '../common/money.dart';

/// The loan portfolio's totals now (`LoanPortfolioReport`). Not tied to
/// the period: it's what's lent and owed today.
@immutable
class LoanPortfolioSummary {
  const LoanPortfolioSummary({
    required this.activeLoans,
    required this.overdueLoans,
    required this.amountLent,
    required this.outstanding,
    required this.overdue,
  });

  final int activeLoans;
  final int overdueLoans;
  final Money amountLent;
  final Money outstanding;
  final Money overdue;

  static LoanPortfolioSummary? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final active = json['activeLoans'];
    final overdueLoans = json['overdueLoans'];
    if (active is! num || overdueLoans is! num) return null;
    return LoanPortfolioSummary(
      activeLoans: active.toInt(),
      overdueLoans: overdueLoans.toInt(),
      amountLent: Money.fromJson(json['amountLent']) ?? Money.zero,
      outstanding: Money.fromJson(json['outstanding']) ?? Money.zero,
      overdue: Money.fromJson(json['overdue']) ?? Money.zero,
    );
  }
}
