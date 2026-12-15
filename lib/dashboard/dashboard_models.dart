export 'collections_summary.dart';
export 'dashboard_period.dart';
export 'loan_portfolio_summary.dart';
export 'transaction_summary.dart';
export 'type_total.dart';

/// A plain name for a backend transaction type (`TransactionType`).
String transactionTypeLabel(String type) => switch (type) {
      'DEPOSIT' => 'Deposits',
      'WITHDRAWAL' => 'Withdrawals',
      'TRANSFER' => 'Transfers',
      'SHARES' => 'Share purchases',
      'FEE' => 'Fees',
      'LOAN_PAYMENT' => 'Loan repayments',
      'LOAN_DISBURSEMENT' => 'Loans paid out',
      'COLLECTOR_HANDOVER' => 'Collector cash handed in',
      'COLLECTOR_SHORTAGE_REPAYMENT' => 'Shortage repayments',
      _ => type,
    };
