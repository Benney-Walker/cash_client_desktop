import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'loan_math.dart';
import 'loan_product.dart';

/// What a loan costs, worked out the way the backend does (`LoanRules`):
/// flat interest = amount × yearly rate × months ÷ 12, rounded half up to
/// the pesewa; each installment but the last carries the amount and the
/// interest divided by the months, rounded down; the last takes the rest.
@immutable
class LoanQuote {
  const LoanQuote({
    required this.amount,
    required this.months,
    required this.interest,
    required this.fee,
    required this.monthly,
    required this.lastInstallment,
  });

  final Money amount;
  final int months;
  final Money interest;
  final Money fee;

  /// Every installment but the last.
  final Money monthly;
  final Money lastInstallment;

  Money get toRepay => amount + interest;

  /// What reaches the member's account: the loan less the fee.
  Money get paidIn => amount - fee;

  static LoanQuote of(LoanProduct product, Money amount, int months) {
    final interest = Money.pesewas(divideHalfUp(
      amount.pesewas * product.ratePercentHundredths * months,
      10000 * 12,
    ));
    final principalEach = amount.pesewas ~/ months;
    final interestEach = interest.pesewas ~/ months;
    final lastPrincipal = amount.pesewas - principalEach * (months - 1);
    final lastInterest = interest.pesewas - interestEach * (months - 1);
    return LoanQuote(
      amount: amount,
      months: months,
      interest: interest,
      fee: product.feeFor(amount),
      monthly: Money.pesewas(principalEach + interestEach),
      lastInstallment: Money.pesewas(lastPrincipal + lastInterest),
    );
  }
}
