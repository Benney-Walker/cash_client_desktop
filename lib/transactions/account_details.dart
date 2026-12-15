import 'package:flutter/foundation.dart';

import '../common/money.dart';
import '../members/member_profile.dart';

/// An account as the counter sees it (`AccountBalanceResponse` from
/// `GET /api/transaction/v1/account/{accountNumber}`).
@immutable
class AccountDetails {
  const AccountDetails({
    required this.accountNumber,
    required this.type,
    required this.currentBalance,
    required this.availableBalance,
    required this.memberName,
    this.status,
    this.memberId,
  });

  final String accountNumber;

  /// `SAVINGS`, `CURRENT` or `SHARES`.
  final String type;
  final AccountState? status;
  final Money currentBalance;
  final Money availableBalance;
  final String? memberId;
  final String memberName;

  bool get isShares => type == 'SHARES';
  bool get canTransact => status == AccountState.active;

  String get typeLabel =>
      type.isEmpty ? 'Account' : type[0] + type.substring(1).toLowerCase();

  static AccountDetails? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final number = json['accountNumber'];
    final type = json['accountType'];
    final current = Money.fromJson(json['currentBalance']);
    final available = Money.fromJson(json['availableBalance']);
    final name = json['memberName'];
    if (number is! String ||
        number.isEmpty ||
        type is! String ||
        current == null ||
        available == null) {
      return null;
    }
    return AccountDetails(
      accountNumber: number,
      type: type,
      status: AccountState.parse(json['status']),
      currentBalance: current,
      availableBalance: available,
      memberId: json['memberId'] is String ? json['memberId'] as String : null,
      memberName: name is String && name.trim().isNotEmpty ? name : 'Member',
    );
  }
}
