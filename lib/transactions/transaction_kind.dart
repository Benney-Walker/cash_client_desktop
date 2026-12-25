/// The four counter transactions (owner decision 24 November 2026), all
/// open to Managers and Agents for a member of any branch.
enum TransactionKind {
  withdrawal(
    tab: 'Withdraw',
    label: 'Withdrawal',
    path: '/api/v1/withdrawals',
  ),
  deposit(
    tab: 'Deposit',
    label: 'Deposit',
    path: '/api/v1/deposits',
  ),
  sharePurchase(
    tab: 'Buy shares',
    label: 'Share purchase',
    path: '/api/v1/share-purchases',
  ),
  transfer(
    tab: 'Transfer',
    label: 'Transfer',
    path: '/api/v1/transfers',
  );

  const TransactionKind({
    required this.tab,
    required this.label,
    required this.path,
  });

  /// The tab's label on the transaction form.
  final String tab;

  /// The name on the review, the result and the receipt.
  final String label;
  final String path;
}
