import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'loan_fee_type.dart';

/// What a product edit sends (`LoanProductRequest`).
@immutable
class LoanProductDraft {
  const LoanProductDraft({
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

  final String name;
  final int ratePercentHundredths;
  final Money minAmount;
  final Money maxAmount;
  final int maxTermMonths;
  final LoanFeeType feeType;

  /// Pesewas for a flat fee, hundredths of a percent for a percentage.
  final int feeValue;
  final int guarantorsRequired;
  final bool active;

  Map<String, Object?> toJson() => {
        'name': name,
        'interestRatePercent': ratePercentHundredths / 100,
        'minAmount': minAmount.toJson(),
        'maxAmount': maxAmount.toJson(),
        'maxTermMonths': maxTermMonths,
        'processingFeeType': feeType.backendName,
        'processingFeeValue': feeValue / 100,
        'guarantorsRequired': guarantorsRequired,
        'active': active,
      };
}
