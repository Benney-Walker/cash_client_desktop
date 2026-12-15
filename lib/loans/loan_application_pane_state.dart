import 'package:flutter/material.dart';

import '../approvals/review_widgets.dart' show askRejectionReason;
import '../common/dates.dart';
import '../common/detail_header.dart';
import '../common/gradient_button.dart';
import '../common/money.dart';
import '../common/outlined_section.dart';
import '../common/ruled_rows.dart';
import '../common/step_flow.dart';
import '../theme/app_gradients.dart';
import 'approve_loan_dialog.dart';
import 'loan_api.dart';
import 'loan_application_pane.dart';
import 'loan_labels.dart';
import 'loan_quote_rows.dart';
import 'loan_rejection_reasons.dart';
import 'loan_row.dart';

/// The state of [LoanApplicationPane]: the full record and the review.
class LoanApplicationPaneState extends State<LoanApplicationPane> {
  late LoanApplicationRecord _a = widget.application;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFull();
  }

  /// The list leaves out the guarantors; the single read has them.
  Future<void> _loadFull() async {
    try {
      final full = await widget.api.application(_a.id);
      if (mounted) setState(() => _a = full);
    } catch (_) {
      // Keep what the list gave.
    }
  }

  Future<void> _approve() async {
    final product = widget.product;
    final amount = await showDialog<Money>(
      context: context,
      builder: (_) => ApproveLoanDialog(
        application: _a,
        product: product,
        memberApi: widget.memberApi,
      ),
    );
    if (amount == null) return;
    await _run(() async {
      await widget.api.approve(
        _a.id,
        amount: amount == _a.requestedAmount ? null : amount,
      );
      widget.onReviewed(
          "${_a.memberName}'s loan of $amount approved and paid into their "
          'account.');
    });
  }

  Future<void> _reject() async {
    final who = _a.appliedBy ?? 'The staff member who applied';
    final reason = await askRejectionReason(
      context,
      title: "Reject ${_a.memberName}'s loan application?",
      explanation: 'No money moves. $who sees this reason, and the member '
          'can apply again later.',
      presets: loanRejectionReasons,
    );
    if (reason == null) return;
    await _run(() async {
      await widget.api.reject(_a.id, reason);
      widget.onReviewed("${_a.memberName}'s loan application rejected.");
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = loanErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final product = widget.product;
    final pending = _a.status == LoanApplicationStatus.pending;
    final quoteAmount = _a.approvedAmount ?? _a.requestedAmount;
    final error = _error;

    final pill = switch (_a.status) {
      LoanApplicationStatus.pending =>
        const StatusPill(label: 'Waiting', tone: StatusTone.warning),
      LoanApplicationStatus.approved =>
        const StatusPill(label: 'Approved and paid in', tone: StatusTone.success),
      LoanApplicationStatus.rejected =>
        const StatusPill(label: 'Rejected', tone: StatusTone.danger),
    };

    return ListView(
      key: const Key('loanApp.pane'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        DetailHeader(
          title: _a.memberName,
          titleKey: const Key('loanApp.name'),
          trailing: pill,
        ),
        const SizedBox(height: 16),
        OutlinedSection(
          key: const Key('loanApp.details'),
          title: _a.productName,
          child: RuledRows(
            children: [
              LoanRow(
                label: 'Asked for',
                value: amountAndTerm(_a.requestedAmount, _a.termMonths),
                strong: true,
              ),
              if (_a.approvedAmount != null &&
                  _a.approvedAmount != _a.requestedAmount)
                LoanRow(
                  key: const Key('loanApp.approvedAmount'),
                  label: 'Approved',
                  value: _a.approvedAmount.toString(),
                  strong: true,
                ),
              if (product != null) ...[
                LoanRow(label: 'Product terms', value: product.rateLabel),
                LoanRow(label: '', value: product.feeLabel),
              ],
              if (_a.branchName != null)
                LoanRow(label: 'Branch', value: _a.branchName!),
              LoanRow(
                key: const Key('loanApp.guarantors'),
                label: 'Guarantors',
                value: _a.guarantors.isEmpty ? 'None' : _a.guarantors.join(', '),
              ),
              if (_a.purpose != null) LoanRow(label: 'Purpose', value: _a.purpose!),
              if (_a.appliedBy != null)
                LoanRow(
                  label: 'Applied by',
                  value: [
                    _a.appliedBy!,
                    if (_a.createdAt != null) dateAndTime(_a.createdAt!),
                  ].join(' · '),
                ),
              if (_a.reviewedBy != null)
                LoanRow(
                  label: 'Reviewed by',
                  value: [
                    _a.reviewedBy!,
                    if (_a.reviewedAt != null) dateAndTime(_a.reviewedAt!),
                  ].join(' · '),
                ),
              if (_a.rejectionReason != null)
                LoanRow(
                  key: const Key('loanApp.reason'),
                  label: 'Rejection reason',
                  value: _a.rejectionReason!,
                ),
            ],
          ),
        ),
        if (product != null) ...[
          const SizedBox(height: 16),
          OutlinedSection(
            key: const Key('loanApp.quote'),
            title: pending ? 'What it would cost' : 'What it costs',
            child: LoanQuoteRows(
              quote: LoanQuote.of(product, quoteAmount, _a.termMonths),
              keyPrefix: 'loanApp.quote',
            ),
          ),
        ],
        if (pending && widget.isAdministrator) ...[
          const SizedBox(height: 16),
          const InfoNote(
            text: 'Approving pays the loan into the member\'s savings or '
                'current account at once, less the processing fee. You can '
                'approve a lower amount than was asked.',
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(key: const Key('loanApp.error'), message: error),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              GradientButton(
                key: const Key('loanApp.approve'),
                onPressed: _busy ? null : _approve,
                child: _busy
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppGradients.of(context).onButton,
                        ),
                      )
                    : const Text('Approve…'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                key: const Key('loanApp.reject'),
                onPressed: _busy ? null : _reject,
                icon: const Icon(Icons.close),
                label: const Text('Reject'),
              ),
            ],
          ),
        ],
        if (pending && !widget.isAdministrator) ...[
          const SizedBox(height: 16),
          const InfoNote(
            key: Key('loanApp.agentNote'),
            text: 'An administrator approves or rejects this application.',
          ),
        ],
      ],
    );
  }
}
