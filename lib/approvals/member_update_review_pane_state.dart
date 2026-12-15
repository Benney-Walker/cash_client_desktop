import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../common/detail_header.dart';
import '../common/outlined_section.dart';
import '../common/ruled_rows.dart';
import '../common/step_flow.dart';
import 'approval_api.dart';
import 'ask_rejection_reason.dart';
import 'member_update_review_pane.dart';
import 'review_actions.dart';
import 'review_row.dart';

/// The state of [MemberUpdateReviewPane]: the review of one request.
class MemberUpdateReviewPaneState extends State<MemberUpdateReviewPane>
    with ReviewActions<MemberUpdateReviewPane> {
  MemberUpdateRequestRecord get _r => widget.request;

  Future<void> _approve() => runReview(() async {
        await widget.api.approveUpdate(_r.requestId);
        widget.onReviewed(
            "${_r.memberName}'s new details saved. The member gets an SMS.");
      });

  Future<void> _reject() async {
    final reason = await askRejectionReason(
      context,
      title: "Reject the change to ${_r.memberName}'s details?",
      explanation: "The member's details stay as they are. "
          '${_r.requestedBy ?? 'The staff member who asked'} sees this '
          'reason on the member.',
      presets: RejectionReasons.memberUpdate,
    );
    if (reason == null) return;
    await runReview(() async {
      await widget.api.rejectUpdate(_r.requestId, reason);
      widget.onReviewed("Change to ${_r.memberName}'s details rejected.");
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final pill = switch (_r.status) {
      MemberUpdateStatus.pending =>
        const StatusPill(label: 'Waiting', tone: StatusTone.warning),
      MemberUpdateStatus.approved =>
        const StatusPill(label: 'Approved', tone: StatusTone.success),
      MemberUpdateStatus.rejected =>
        const StatusPill(label: 'Rejected', tone: StatusTone.danger),
    };
    final fields = [
      ('Phone number', _r.current.phoneNumber, _r.proposed.phoneNumber),
      ('Address', _r.current.residentialAddress, _r.proposed.residentialAddress),
      ('Occupation', _r.current.occupation, _r.proposed.occupation),
    ];
    final header = textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant);
    final pending = _r.status == MemberUpdateStatus.pending;
    final err = error;

    return ListView(
      key: const Key('upd.pane'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        DetailHeader(
          title: _r.memberName,
          titleKey: const Key('upd.name'),
          trailing: pill,
        ),
        const SizedBox(height: 16),
        OutlinedSection(
          key: const Key('upd.compare'),
          title: pending ? 'Proposed change' : 'Requested change',
          child: Table(
            columnWidths: const {
              0: FixedColumnWidth(140),
              1: FlexColumnWidth(),
              2: FlexColumnWidth(),
            },
            children: [
              TableRow(children: [
                const SizedBox.shrink(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(pending ? 'Now' : 'Member now', style: header),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(pending ? 'New' : 'Requested', style: header),
                ),
              ]),
              for (final (label, now, next) in fields)
                TableRow(
                  key: ValueKey('upd.row.$label'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(label, style: header),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(now ?? '—', style: textTheme.bodyMedium),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      // The backend's "current" values are the member's
                      // values today, so after a review they can't show
                      // what changed; only a waiting request says "No
                      // change".
                      child: pending && now == next
                          ? Text(
                              'No change',
                              style: textTheme.bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            )
                          : Text(
                              next ?? '—',
                              key: Key('upd.new.$label'),
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: now == next
                                    ? FontWeight.w400
                                    : FontWeight.w600,
                              ),
                            ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedSection(
          key: const Key('upd.details'),
          title: 'Request',
          child: RuledRows(
            children: [
              if (_r.branchName != null)
                ReviewRow(label: 'Branch', value: _r.branchName!),
              if (_r.requestedBy != null)
                ReviewRow(
                  label: 'Requested by',
                  value: [
                    _r.requestedBy!,
                    if (_r.requestedAt != null) dateAndTime(_r.requestedAt!),
                  ].join(' · '),
                ),
              if (_r.reviewedBy != null)
                ReviewRow(
                  label: 'Reviewed by',
                  value: [
                    _r.reviewedBy!,
                    if (_r.reviewedAt != null) dateAndTime(_r.reviewedAt!),
                  ].join(' · '),
                ),
              if (_r.rejectionReason != null)
                ReviewRow(
                  key: const Key('upd.field.reason'),
                  label: 'Rejection reason',
                  value: _r.rejectionReason!,
                ),
            ],
          ),
        ),
        if (pending) ...[
          const SizedBox(height: 16),
          const InfoNote(
            text: 'Approving saves the new details on the member and texts '
                'them. Confirm a new phone number with the member first.',
          ),
          if (err != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(key: const Key('upd.error'), message: err),
          ],
          const SizedBox(height: 16),
          actionRow(
            keyPrefix: 'upd',
            approveLabel: 'Approve',
            onApprove: _approve,
            onReject: _reject,
          ),
        ],
      ],
    );
  }
}
