import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'account_details.dart';
import 'transaction_kind.dart';

/// What the staff member is about to send.
@immutable
class TransactionDraft {
  const TransactionDraft({
    required this.kind,
    required this.account,
    required this.amount,
    this.toAccount,
    this.description,
  });

  final TransactionKind kind;

  /// The account the money comes from or goes to; for a share purchase, the
  /// member's shares account.
  final AccountDetails account;

  /// For a transfer: the receiving account.
  final AccountDetails? toAccount;
  final Money amount;
  final String? description;

  /// The request body, with the [idempotencyKey] of this confirm step.
  Map<String, Object?> toJson({required String idempotencyKey}) => {
        'idempotencyKey': idempotencyKey,
        if (kind == TransactionKind.transfer) ...{
          'fromAccountNumber': account.accountNumber,
          'toAccountNumber': toAccount!.accountNumber,
        } else
          'accountNumber': account.accountNumber,
        'amount': amount.toJson(),
        if (description != null && description!.trim().isNotEmpty)
          'description': description!.trim(),
      };
}
