import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/money.dart';
import '../common/step_flow.dart';
import 'approve_loan_dialog.dart';
import 'loan_api.dart';
import 'loan_quote_rows.dart';

/// The state of [ApproveLoanDialog]: the amount and the account it goes into.
class ApproveLoanDialogState extends State<ApproveLoanDialog> {
  late final _amount =
      TextEditingController(text: widget.application.requestedAmount.plain.replaceAll(',', ''));
  String? _error;
  String? _account;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// Best effort: the account the loan goes into, the member's savings or
  /// current account.
  Future<void> _loadAccount() async {
    try {
      final member = await widget.memberApi.fetchMember(widget.application.memberId);
      final account = member.accounts
          .where((a) => (a.type ?? '').toUpperCase() != 'SHARES')
          .firstOrNull;
      if (mounted && account != null) {
        setState(() => _account = '${account.typeLabel} ${account.accountNumber}');
      }
    } catch (_) {
      // Say "their savings or current account" instead.
    }
  }

  Money? get _parsed => Money.parse(_amount.text);

  String? _check(Money? amount) {
    final a = widget.application;
    if (amount == null || !amount.isPositive) return 'Enter an amount';
    if (amount > a.requestedAmount) {
      return "Can't be more than the ${a.requestedAmount} asked for";
    }
    final product = widget.product;
    if (product != null && amount < product.minAmount) {
      return "Can't be less than the product's minimum of ${product.minAmount}";
    }
    if (product != null && product.feeFor(amount) >= amount) {
      return 'The processing fee would take the whole loan';
    }
    return null;
  }

  void _confirm() {
    final amount = _parsed;
    final error = _check(amount);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.application;
    final product = widget.product;
    final amount = _parsed;
    final valid = _check(amount) == null;
    final account = _account;
    final into = account == null
        ? "the member's savings or current account"
        : 'their $account';

    return AlertDialog(
      key: const Key('approveLoan.dialog'),
      title: Text("Approve ${a.memberName}'s loan?"),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('approveLoan.amount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: 'Amount to approve (GH₵)',
                helperText: 'Up to the ${a.requestedAmount} asked for, over '
                    '${a.termMonths == 1 ? '1 month' : '${a.termMonths} months'}',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 16),
            if (product != null && amount != null && valid)
              LoanQuoteRows(
                quote: LoanQuote.of(product, amount, a.termMonths),
                keyPrefix: 'approveLoan.quote',
              )
            else if (product == null)
              const InfoNote(
                text: "The product's terms couldn't be read, so the fee and "
                    'repayments are worked out by the server.',
              ),
            const SizedBox(height: 12),
            Text(
              'The money goes into $into at once, and the member gets an '
              "SMS. This can't be undone here.",
              key: const Key('approveLoan.account'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('approveLoan.cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('approveLoan.confirm'),
          onPressed: _confirm,
          child: Text(
            amount != null && valid
                ? 'Approve and pay in '
                    '${product == null ? amount : amount - product.feeFor(amount)}'
                : 'Approve',
          ),
        ),
      ],
    );
  }
}
