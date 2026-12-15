import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import 'account_state.dart';

/// One of a member's accounts. Balances aren't sent (backend decision).
@immutable
class MemberAccountSummary {
  const MemberAccountSummary({
    required this.accountNumber,
    this.type,
    this.status,
  });

  final String accountNumber;

  /// `SAVINGS`, `CURRENT` or `SHARES`, shown as Savings, Current, Shares.
  final String? type;
  final AccountState? status;

  String get typeLabel {
    final t = type;
    if (t == null || t.isEmpty) return 'Account';
    return t[0] + t.substring(1).toLowerCase();
  }

  static MemberAccountSummary? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final number = jsonTextAsSent(json['accountNumber']);
    if (number == null) return null;
    return MemberAccountSummary(
      accountNumber: number,
      type: jsonTextAsSent(json['accountType']),
      status: AccountState.parse(json['status']),
    );
  }
}
