import 'package:flutter/foundation.dart';

import '../common/money.dart';

/// A recorded transaction (`TransactionResponse`).
@immutable
class TransactionRecord {
  const TransactionRecord({
    required this.transactionId,
    required this.type,
    required this.amount,
    required this.accountNumber,
    this.counterpartyAccountNumber,
    this.fee,
    this.shareAmount,
    this.status,
    this.description,
    this.staffId,
    this.createdAt,
  });

  final String transactionId;

  /// The backend's `TransactionType`, such as `DEPOSIT` or `TRANSFER`.
  final String type;
  final Money amount;
  final String accountNumber;
  final String? counterpartyAccountNumber;
  final Money? fee;

  /// For a first deposit: the part that went to the shares account.
  final Money? shareAmount;
  final String? status;
  final String? description;
  final String? staffId;
  final DateTime? createdAt;

  static const _labels = {
    'DEPOSIT': 'Deposit',
    'WITHDRAWAL': 'Withdrawal',
    'TRANSFER': 'Transfer',
    'SHARES': 'Share purchase',
    'FEE': 'Fee',
    'LOAN_PAYMENT': 'Loan payment',
    'LOAN_DISBURSEMENT': 'Loan payout',
    'COLLECTOR_HANDOVER': 'Collector handover',
    'COLLECTOR_SHORTAGE_REPAYMENT': 'Shortage repayment',
  };

  String get typeLabel => _labels[type] ?? type;

  /// Money into [account] is positive, money out of it negative. A
  /// transfer is out of its source and into its counterparty; a first
  /// deposit's share part lands in the shares account.
  Money signedFor(String account) {
    switch (type) {
      case 'WITHDRAWAL':
      case 'FEE':
      case 'LOAN_PAYMENT':
        return Money.zero - amount - (fee ?? Money.zero);
      case 'TRANSFER':
        return account == accountNumber ? Money.zero - amount : amount;
      case 'DEPOSIT':
        final share = shareAmount;
        if (share != null && share.isPositive) {
          return account == accountNumber ? amount - share : share;
        }
        return amount;
      default:
        return amount;
    }
  }

  static TransactionRecord? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['transactionId'];
    final type = json['transactionType'];
    final amount = Money.fromJson(json['amount']);
    final account = json['accountNumber'];
    if (id is! String || type is! String || amount == null || account is! String) {
      return null;
    }
    String? text(String key) {
      final value = json[key];
      return value is String && value.trim().isNotEmpty ? value : null;
    }

    return TransactionRecord(
      transactionId: id,
      type: type,
      amount: amount,
      accountNumber: account,
      counterpartyAccountNumber: text('counterpartyAccountNumber'),
      fee: Money.fromJson(json['feeAmount']),
      shareAmount: Money.fromJson(json['shareAmount']),
      status: text('status'),
      description: text('description'),
      staffId: text('initiatedByStaffId'),
      // LocalDateTime in the credit union's time, such as 2026-11-24T10:15:30.
      createdAt: DateTime.tryParse(text('createdAt') ?? ''),
    );
  }
}
