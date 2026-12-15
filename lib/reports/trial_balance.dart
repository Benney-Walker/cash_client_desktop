import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'trial_balance_line.dart';

/// The trial balance (`TrialBalanceResponse`).
@immutable
class TrialBalance {
  const TrialBalance({
    required this.lines,
    required this.totalDebits,
    required this.totalCredits,
    required this.balanced,
  });

  final List<TrialBalanceLine> lines;
  final Money totalDebits;
  final Money totalCredits;

  /// False only if the ledger is broken.
  final bool balanced;

  static TrialBalance? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final accounts = json['accounts'];
    if (accounts is! List) return null;
    return TrialBalance(
      lines: accounts.map(TrialBalanceLine.fromJson).whereType<TrialBalanceLine>().toList(),
      totalDebits: Money.fromJson(json['totalDebits']) ?? Money.zero,
      totalCredits: Money.fromJson(json['totalCredits']) ?? Money.zero,
      balanced: json['balanced'] == true,
    );
  }
}
