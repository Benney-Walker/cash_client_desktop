import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// One general ledger account in the trial balance
/// (`TrialBalanceResponse.Line`).
@immutable
class TrialBalanceLine {
  const TrialBalanceLine({
    required this.accountCode,
    required this.name,
    required this.totalDebits,
    required this.totalCredits,
    required this.balance,
    this.category,
  });

  final String accountCode;
  final String name;
  final String? category;
  final Money totalDebits;
  final Money totalCredits;

  /// On the account's normal side, so positive is the usual case.
  final Money balance;

  static TrialBalanceLine? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final code = jsonText(json['accountCode']);
    final name = jsonText(json['name']);
    if (code == null || name == null) return null;
    return TrialBalanceLine(
      accountCode: code,
      name: name,
      category: jsonText(json['category']),
      totalDebits: Money.fromJson(json['totalDebits']) ?? Money.zero,
      totalCredits: Money.fromJson(json['totalCredits']) ?? Money.zero,
      balance: Money.fromJson(json['balance']) ?? Money.zero,
    );
  }
}
