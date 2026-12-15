import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../common/detail_header.dart';
import '../common/outlined_section.dart';
import '../common/ruled_rows.dart';
import '../common/step_flow.dart';
import 'approval_api.dart';
import 'ask_rejection_reason.dart';
import 'kyc_picture_viewer.dart';
import 'kyc_review_pane.dart';
import 'kyc_status_pill.dart';
import 'review_actions.dart';
import 'review_row.dart';

/// The state of [KycReviewPane]: the review of one ID document.
class KycReviewPaneState extends State<KycReviewPane>
    with ReviewActions<KycReviewPane> {
  static const double _sideWidth = 400;

  KycRecord get _r => widget.record;

  Future<void> _approve() => runReview(() async {
        await widget.api.approveKyc(_r.memberId);
        widget.onReviewed(
            "${_r.memberName}'s ID approved. They and their accounts are "
            'now active.');
      });

  Future<void> _reject() async {
    final reason = await askRejectionReason(
      context,
      title: "Reject ${_r.memberName}'s ID document?",
      explanation: 'The member stays pending with inactive accounts. The '
          'staff member who registered them sees this reason and can upload '
          'a new document.',
      presets: RejectionReasons.idDocument,
    );
    if (reason == null) return;
    await runReview(() async {
      await widget.api.rejectKyc(_r.memberId, reason);
      widget.onReviewed("${_r.memberName}'s ID rejected.");
    });
  }

  @override
  Widget build(BuildContext context) {
    final reasonLabel = switch (_r.status) {
      KycReviewStatus.rejected => 'Rejection reason',
      _ => 'Why it needs review',
    };
    final rows = <(String, String?)>[
      ('Document', _r.documentType?.label),
      ('ID number', _r.idNumber),
      ('Registered by', _r.registeredBy),
      (
        'Submitted',
        _r.submittedAt == null ? null : dateAndTime(_r.submittedAt!),
      ),
      (reasonLabel, _r.reason),
      (
        'Reviewed by',
        _r.automatic ? 'Automatic check' : _r.reviewedBy,
      ),
      (
        'Verified',
        _r.verifiedAt == null ? null : dateAndTime(_r.verifiedAt!),
      ),
    ];
    final err = error;

    // Chosen design 15 C: the picture large on the left, the details and
    // the decision in a 400 px column beside it.
    return ListView(
      key: const Key('kyc.pane'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        DetailHeader(
          title: _r.memberName,
          titleKey: const Key('kyc.name'),
          trailing: kycStatusPill(_r.status),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: KycPictureViewer(api: widget.api, memberId: _r.memberId),
            ),
            const SizedBox(width: 24),
            SizedBox(
              width: _sideWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedSection(
                    key: const Key('kyc.details'),
                    title: 'Details',
                    child: RuledRows(
                      children: [
                        for (final (label, value) in rows)
                          if (value != null)
                            ReviewRow(
                              key: Key('kyc.field.$label'),
                              label: label,
                              value: value,
                            ),
                      ],
                    ),
                  ),
                  if (_r.status.reviewable) ...[
                    const SizedBox(height: 16),
                    const InfoNote(
                      text: 'Approving verifies the document and activates the member '
                          'and their accounts. Check the name and ID number against the '
                          'picture first.',
                    ),
                    if (err != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(key: const Key('kyc.error'), message: err),
                    ],
                    const SizedBox(height: 16),
                    actionRow(
                      keyPrefix: 'kyc',
                      approveLabel: 'Approve',
                      onApprove: _approve,
                      onReject: _reject,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
