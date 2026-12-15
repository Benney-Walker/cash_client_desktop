import '../common/money.dart';
import '../common/step_flow.dart';
import 'loan_api.dart';

StatusPill installmentPill(InstallmentStatus status) => switch (status) {
      InstallmentStatus.paid =>
        const StatusPill(label: 'Paid', tone: StatusTone.success),
      InstallmentStatus.overdue =>
        const StatusPill(label: 'Overdue', tone: StatusTone.danger),
      InstallmentStatus.pending =>
        const StatusPill(label: 'Due later', tone: StatusTone.neutral),
    };

/// Where a loan stands: repaid, overdue (with the amount) or being repaid.
StatusPill loanStatusPill(LoanDetails loan) {
  if (loan.closed) {
    return const StatusPill(label: 'Repaid', tone: StatusTone.success);
  }
  if (loan.overdue.isPositive) {
    return StatusPill(label: '${loan.overdue} overdue', tone: StatusTone.danger);
  }
  return const StatusPill(label: 'Being repaid', tone: StatusTone.neutral);
}

/// "GH₵ 2,000.00 · 6 months".
String amountAndTerm(Money amount, int months) =>
    '$amount · ${months == 1 ? '1 month' : '$months months'}';
