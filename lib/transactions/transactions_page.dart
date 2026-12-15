import 'package:flutter/material.dart';

import '../members/member_api.dart';
import 'receipt.dart';
import 'transaction_api.dart';
import 'transactions_page_state.dart';

/// The Transactions section (design option T3, owner decisions
/// 24 November 2026): the account, its balances and recent history on the
/// left, and the transaction form, review and result on the right.
/// Withdrawal, deposit, share purchase and transfer, for Administrators
/// and Agents, for a member of any branch.
///
/// Idempotency follows CASH_CLIENT_DESKTOP.md section 15: one key per
/// review step, the same key on every retry, and a lost answer shown as
/// "outcome unknown" with only a same-key retry offered.
class TransactionsPage extends StatefulWidget {
  const TransactionsPage({
    super.key,
    required this.api,
    required this.memberApi,
    required this.staffId,
    required this.creditUnionName,
    this.printReceipt = printReceiptPdf,
  });

  final TransactionApi api;
  final MemberApi memberApi;

  /// The signed-in staff member, for the receipt's "Served by".
  final String staffId;
  final String creditUnionName;
  final PrintReceipt printReceipt;

  @override
  State<TransactionsPage> createState() => TransactionsPageState();
}
