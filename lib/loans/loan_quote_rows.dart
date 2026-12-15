import 'package:flutter/material.dart';

import '../common/ruled_rows.dart';
import 'loan_api.dart';
import 'loan_row.dart';

/// What a loan costs, from [LoanQuote]: interest, to repay, monthly, fee
/// and what's paid in. The same arithmetic as the backend.
class LoanQuoteRows extends StatelessWidget {
  const LoanQuoteRows({super.key, required this.quote, this.keyPrefix = 'quote'});

  final LoanQuote quote;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final monthly = quote.months == 1
        ? '${quote.lastInstallment} in one payment'
        : quote.monthly == quote.lastInstallment
            ? '${quote.monthly} × ${quote.months}'
            : '${quote.monthly} × ${quote.months - 1}, then '
                '${quote.lastInstallment}';
    // The order of the chosen design 12 A: what's taken off, what's paid
    // in, then what comes back.
    return RuledRows(
      children: [
        LoanRow(
          key: Key('$keyPrefix.interest'),
          label: 'Interest (flat)',
          value: quote.interest.toString(),
        ),
        LoanRow(
          key: Key('$keyPrefix.fee'),
          label: 'Processing fee',
          value: quote.fee.toString(),
        ),
        LoanRow(
          key: Key('$keyPrefix.paidIn'),
          label: 'Paid into the account',
          value: quote.paidIn.toString(),
        ),
        LoanRow(
          key: Key('$keyPrefix.toRepay'),
          label: 'To repay',
          value: quote.toRepay.toString(),
          strong: true,
        ),
        LoanRow(key: Key('$keyPrefix.monthly'), label: 'Monthly', value: monthly),
      ],
    );
  }
}
