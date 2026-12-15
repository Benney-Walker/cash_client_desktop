import 'package:flutter/foundation.dart';

import '../common/money.dart';

/// The rules the counter needs to explain a transaction before it's sent:
/// the withdrawal fee, minimum balance, daily limit and the first deposit.
///
/// The backend keeps them in `financial_settings` but has no endpoint to
/// read them yet (asked in CASH_CLIENT_DESKTOP.md section 21); until it
/// does, the review step says a fee is added without its amount.
@immutable
class CounterSettings {
  const CounterSettings({
    required this.initialShareAmount,
    required this.minFirstDeposit,
    required this.withdrawalMinBalance,
    required this.withdrawalDailyLimit,
    required this.withdrawalFeeEnabled,
    required this.withdrawalFeePercentage,
    required this.withdrawalFeeValue,
  });

  final Money initialShareAmount;
  final Money minFirstDeposit;
  final Money withdrawalMinBalance;
  final Money withdrawalDailyLimit;
  final bool withdrawalFeeEnabled;

  /// True for a percentage fee, false for a flat one.
  final bool withdrawalFeePercentage;

  /// GHS for a flat fee; a percentage, such as 1.5, otherwise.
  final double withdrawalFeeValue;

  /// The fee on a withdrawal of [amount], worked out as the backend does
  /// (`FeeRules.withdrawalFee`): flat, or a percentage rounded half up to
  /// the pesewa.
  Money withdrawalFee(Money amount) {
    if (!withdrawalFeeEnabled) return Money.zero;
    if (!withdrawalFeePercentage) {
      return Money.pesewas((withdrawalFeeValue * 100).round());
    }
    // pesewas × percent / 100, half up. Work in hundredths of a percent to
    // stay in integers.
    final hundredths = (withdrawalFeeValue * 100).round();
    final raw = amount.pesewas * hundredths;
    return Money.pesewas((raw + 5000) ~/ 10000);
  }

  static CounterSettings? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final share = Money.fromJson(json['initialShareAmount']);
    final first = Money.fromJson(json['minFirstDeposit']);
    final minBalance = Money.fromJson(json['withdrawalMinBalance']);
    final limit = Money.fromJson(json['withdrawalDailyLimit']);
    final enabled = json['withdrawalFeeEnabled'];
    final type = json['withdrawalFeeType'];
    final value = json['withdrawalFeeValue'];
    if (share == null ||
        first == null ||
        minBalance == null ||
        limit == null ||
        enabled is! bool ||
        (type != 'FLAT' && type != 'PERCENTAGE') ||
        value is! num) {
      return null;
    }
    return CounterSettings(
      initialShareAmount: share,
      minFirstDeposit: first,
      withdrawalMinBalance: minBalance,
      withdrawalDailyLimit: limit,
      withdrawalFeeEnabled: enabled,
      withdrawalFeePercentage: type == 'PERCENTAGE',
      withdrawalFeeValue: value.toDouble(),
    );
  }
}
