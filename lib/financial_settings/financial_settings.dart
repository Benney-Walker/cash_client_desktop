import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// The credit union's financial settings (`FinancialSettingsResponse`):
/// the withdrawal fee and limits, the first-deposit rules and how long a
/// member waits before borrowing. Managers change them on the Financial
/// settings page; the backend checks [version] so an edit made from an
/// out-of-date copy is refused.
///
/// They start empty ([configured] false) until a Manager saves them once,
/// and the backend refuses other changes until then (409
/// `FINANCIAL_SETTINGS_NOT_SET`). While empty the amounts are 0 and the fee
/// choices null.
@immutable
class FinancialSettings {
  const FinancialSettings({
    required this.initialShareAmount,
    required this.minFirstDeposit,
    required this.withdrawalMinBalance,
    required this.withdrawalDailyLimit,
    required this.withdrawalFeeEnabled,
    required this.withdrawalFeePercentage,
    required this.withdrawalFeeHundredths,
    required this.loanMinMembershipMonths,
    required this.version,
    this.configured = true,
    this.updatedAt,
    this.updatedBy,
  });

  static const _flat = 'FLAT';
  static const _percentage = 'PERCENTAGE';
  static const _hundredthsPerUnit = 100;

  /// Taken from a member's first deposit for the shares account.
  final Money initialShareAmount;

  /// A member's first deposit must be at least this; never below
  /// [initialShareAmount].
  final Money minFirstDeposit;

  /// What an account must keep after a withdrawal and its fee.
  final Money withdrawalMinBalance;

  /// The most that can be withdrawn from one account in a day.
  final Money withdrawalDailyLimit;
  /// Null while the settings have never been saved.
  final bool? withdrawalFeeEnabled;

  /// True for a percentage of the amount, false for a fixed amount; null
  /// while the settings have never been saved.
  final bool? withdrawalFeePercentage;

  /// The fee in hundredths: pesewas for a fixed fee, hundredths of a
  /// percent otherwise (150 is 1.5%).
  final int withdrawalFeeHundredths;
  final int loanMinMembershipMonths;
  final int version;

  /// False until a Manager first saves the settings. A backend that
  /// doesn't send it (before 28 December 2026) had them set already.
  final bool configured;
  final DateTime? updatedAt;

  /// The staff ID of whoever saved last.
  final String? updatedBy;

  /// The body of `PUT /api/v1/financial-settings`: every value and the
  /// version last read. The form makes sure both fee choices are made.
  Map<String, Object> toUpdateJson() => {
        'initialShareAmount': initialShareAmount.toJson(),
        'minFirstDeposit': minFirstDeposit.toJson(),
        'withdrawalMinBalance': withdrawalMinBalance.toJson(),
        'withdrawalDailyLimit': withdrawalDailyLimit.toJson(),
        'withdrawalFeeEnabled': withdrawalFeeEnabled == true,
        'withdrawalFeeType':
            withdrawalFeePercentage == true ? _percentage : _flat,
        'withdrawalFeeValue': withdrawalFeeHundredths / _hundredthsPerUnit,
        'loanMinMembershipMonths': loanMinMembershipMonths,
        'version': version,
      };

  /// Null for a body the app can't read.
  static FinancialSettings? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final share = Money.fromJson(json['initialShareAmount']);
    final firstDeposit = Money.fromJson(json['minFirstDeposit']);
    final minBalance = Money.fromJson(json['withdrawalMinBalance']);
    final dailyLimit = Money.fromJson(json['withdrawalDailyLimit']);
    final feeEnabled = json['withdrawalFeeEnabled'];
    final feeType = json['withdrawalFeeType'];
    final feeValue = json['withdrawalFeeValue'];
    final months = json['loanMinMembershipMonths'];
    final version = json['version'];
    final configuredValue = json['configured'];
    final configured = configuredValue is bool ? configuredValue : true;
    final feeChoicesRead = configured
        ? feeEnabled is bool && (feeType == _flat || feeType == _percentage)
        : (feeEnabled == null || feeEnabled is bool) &&
            (feeType == null || feeType == _flat || feeType == _percentage);
    if (share == null ||
        firstDeposit == null ||
        minBalance == null ||
        dailyLimit == null ||
        !feeChoicesRead ||
        feeValue is! num ||
        months is! int ||
        version is! int) {
      return null;
    }
    final updatedAt = jsonTextAsSent(json['updatedAt']);
    return FinancialSettings(
      initialShareAmount: share,
      minFirstDeposit: firstDeposit,
      withdrawalMinBalance: minBalance,
      withdrawalDailyLimit: dailyLimit,
      withdrawalFeeEnabled: feeEnabled as bool?,
      withdrawalFeePercentage: feeType == null ? null : feeType == _percentage,
      withdrawalFeeHundredths: (feeValue * _hundredthsPerUnit).round(),
      loanMinMembershipMonths: months,
      version: version,
      configured: configured,
      updatedAt:
          updatedAt == null ? null : DateTime.tryParse(updatedAt)?.toLocal(),
      updatedBy: jsonTextAsSent(json['updatedBy']),
    );
  }
}
