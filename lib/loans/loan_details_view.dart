import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../common/outlined_section.dart';
import '../common/ruled_rows.dart';
import 'loan_api.dart';
import 'loan_labels.dart';
import 'loan_row.dart';

/// One loan: its terms, what's paid and owed, and the installments. The
/// status pill goes beside the name ([loanStatusPill]).
class LoanDetailsView extends StatelessWidget {
  const LoanDetailsView({super.key, required this.loan});

  final LoanDetails loan;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final next = loan.nextDue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedSection(
          key: const Key('loan.terms'),
          title: loan.productName,
          child: RuledRows(
            children: [
              LoanRow(label: 'Member', value: loan.memberName),
              if (loan.accountNumber != null)
                LoanRow(label: 'Account', value: loan.accountNumber!),
              LoanRow(label: 'Lent', value: loan.amount.toString()),
              if (loan.ratePercent != null)
                LoanRow(label: 'Interest rate', value: '${loan.ratePercent}% a year'),
              if (loan.totalInterest != null)
                LoanRow(label: 'Interest', value: loan.totalInterest.toString()),
              if (loan.processingFee != null)
                LoanRow(label: 'Processing fee', value: loan.processingFee.toString()),
              LoanRow(
                label: 'Term',
                value: loan.termMonths == 1 ? '1 month' : '${loan.termMonths} months',
              ),
              if (loan.disbursementDate != null)
                LoanRow(label: 'Paid out', value: isoDate(loan.disbursementDate!)),
              if (loan.maturityDate != null)
                LoanRow(label: 'Last payment due', value: isoDate(loan.maturityDate!)),
              LoanRow(
                key: const Key('loan.toRepay'),
                label: 'To repay',
                value: loan.totalToRepay.toString(),
              ),
              LoanRow(key: const Key('loan.paid'), label: 'Paid', value: loan.paid.toString()),
              LoanRow(
                key: const Key('loan.outstanding'),
                label: 'Still owed',
                value: loan.outstanding.toString(),
                strong: true,
              ),
              if (next != null)
                LoanRow(
                  key: const Key('loan.next'),
                  label: 'Next payment',
                  value: '${next.remaining} on ${isoDate(next.dueDate)}',
                ),
            ],
          ),
        ),
        if (loan.installments.isNotEmpty) ...[
          const SizedBox(height: 16),
          OutlinedSection(
            key: const Key('loan.installments'),
            title: 'Installments',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RuledRows(
                  children: [
                    for (final i in loan.installments)
                      Padding(
                        key: Key('loan.installment.${i.number}'),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 28,
                              child: Text('${i.number}', style: textTheme.bodyMedium),
                            ),
                            SizedBox(
                              width: 110,
                              child: Text(isoDate(i.dueDate), style: textTheme.bodyMedium),
                            ),
                            Expanded(
                              child: Text(
                                i.paid.isPositive && i.remaining.isPositive
                                    ? '${i.amount} · ${i.paid} paid'
                                    : i.amount.toString(),
                                style: textTheme.bodyMedium?.copyWith(
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            installmentPill(i.status),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Installments are taken from the member\'s account by the daily '
                  'job; an overdue one keeps being collected, with no penalty.',
                  style: textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
