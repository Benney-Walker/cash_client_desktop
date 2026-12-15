import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'loan_fee_type.dart';
import 'loan_math.dart';

/// A loan product (`LoanProductResponse`). Rates and percentages are kept
/// in hundredths of a percent so the arithmetic is exact: 24.5% is 2450.
@immutable
class LoanProduct {
  const LoanProduct({
    required this.id,
    required this.name,
    required this.ratePercentHundredths,
    required this.minAmount,
    required this.maxAmount,
    required this.maxTermMonths,
    required this.feeType,
    required this.feeValue,
    required this.guarantorsRequired,
    required this.active,
  });

  final int id;
  final String name;

  /// Yearly flat interest rate, in hundredths of a percent.
  final int ratePercentHundredths;
  final Money minAmount;
  final Money maxAmount;
  final int maxTermMonths;
  final LoanFeeType feeType;

  /// For [LoanFeeType.flat] an amount in pesewas; for
  /// [LoanFeeType.percentage] hundredths of a percent.
  final int feeValue;
  final int guarantorsRequired;
  final bool active;

  String get rateLabel => '${percentLabel(ratePercentHundredths)}% a year';

  String get feeLabel => switch (feeType) {
        LoanFeeType.flat when feeValue == 0 => 'No processing fee',
        LoanFeeType.flat => '${Money.pesewas(feeValue)} processing fee',
        LoanFeeType.percentage => '${percentLabel(feeValue)}% processing fee',
      };

  /// The processing fee on [amount], as the backend works it out
  /// (`LoanRules.processingFee`: a percentage rounded half up).
  Money feeFor(Money amount) => switch (feeType) {
        LoanFeeType.flat => Money.pesewas(feeValue),
        LoanFeeType.percentage =>
          Money.pesewas(divideHalfUp(amount.pesewas * feeValue, 10000)),
      };

  static LoanProduct? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'];
    final name = json['name'];
    final rate = percentHundredths(json['interestRatePercent']);
    final min = Money.fromJson(json['minAmount']);
    final max = Money.fromJson(json['maxAmount']);
    final term = json['maxTermMonths'];
    final feeType = LoanFeeType.parse(json['processingFeeType']);
    if (id is! int ||
        name is! String ||
        rate == null ||
        min == null ||
        max == null ||
        term is! int ||
        feeType == null) {
      return null;
    }
    final feeValue = feeType == LoanFeeType.flat
        ? Money.fromJson(json['processingFeeValue'])?.pesewas
        : percentHundredths(json['processingFeeValue']);
    return LoanProduct(
      id: id,
      name: name,
      ratePercentHundredths: rate,
      minAmount: min,
      maxAmount: max,
      maxTermMonths: term,
      feeType: feeType,
      feeValue: feeValue ?? 0,
      guarantorsRequired: (json['guarantorsRequired'] as num?)?.toInt() ?? 0,
      active: json['active'] == true,
    );
  }
}
