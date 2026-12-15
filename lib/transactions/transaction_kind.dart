/// The four counter transactions (owner decision 24 November 2026), all
/// open to Administrators and Agents for a member of any branch.
enum TransactionKind {
  withdrawal(
    tab: 'Withdraw',
    label: 'Withdrawal',
    path: '/api/transaction/v1/withdrawal',
  ),
  deposit(
    tab: 'Deposit',
    label: 'Deposit',
    path: '/api/transaction/v1/deposit',
  ),
  sharePurchase(
    tab: 'Buy shares',
    label: 'Share purchase',
    path: '/api/transaction/v1/share-purchase',
  ),
  transfer(
    tab: 'Transfer',
    label: 'Transfer',
    path: '/api/transaction/v1/transfer',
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
