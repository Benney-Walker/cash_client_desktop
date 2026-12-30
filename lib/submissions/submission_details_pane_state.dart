import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../common/figure_strip.dart';
import '../common/main_button.dart';
import '../common/outlined_section.dart';
import '../common/step_flow.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'denomination_field.dart';
import 'submission_api.dart';
import 'submission_details_pane.dart';
import 'submission_models.dart';

/// The state of [SubmissionDetailsPane]: loads the submission, keeps the
/// cash count and sends the approval.
class SubmissionDetailsPaneState extends State<SubmissionDetailsPane> {
  static const double _nameSize = 24;
  static const int _countFlex = 3;
  static const int _paymentsFlex = 2;
  static const int _countColumns = 2;
  static const double _countGap = 12;
  static const double _timeWidth = 48;

  CollectorSubmission? _submission;
  Object? _loadError;
  bool _loading = true;

  CashCount _count = const CashCount();
  bool _approving = false;
  String? _approveError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final submission = await widget.api.fetch(widget.submissionId);
      if (mounted) setState(() => _submission = submission);
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve() async {
    final submission = _submission;
    if (submission == null || _approving) return;
    final counted = _count.total;
    if (counted < submission.expectedAmount) return;
    setState(() {
      _approving = true;
      _approveError = null;
    });
    try {
      final approved = await widget.api.approve(submission.submissionId, counted);
      if (!mounted) return;
      setState(() => _submission = approved);
      widget.onApproved();
    } catch (error) {
      if (mounted) setState(() => _approveError = approveErrorMessage(error));
    } finally {
      if (mounted) setState(() => _approving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final submission = _submission;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    if (submission == null && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (submission == null) {
      return Column(
        key: const Key('sub.loadError'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            submissionLoadErrorMessage(_loadError ?? 'error'),
            style: textTheme.bodyMedium?.copyWith(color: scheme.error),
          ),
          TextButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }

    return ListView(
      key: const Key('sub.details'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _header(context, submission),
        const SizedBox(height: 16),
        FigureStrip(key: const Key('sub.summary'), figures: _figures(submission)),
        if (submission.failedCount > 0) ...[
          const SizedBox(height: 8),
          Text(
            submission.failedCount == 1
                ? '1 failed payment (${submission.failedAmount}) is not in '
                    'the expected cash.'
                : '${submission.failedCount} failed payments '
                    '(${submission.failedAmount}) are not in the expected '
                    'cash.',
            style: textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: 16),
        if (submission.waiting)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: _countFlex,
                child: _countCard(context, submission),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: _paymentsFlex,
                child: _paymentsCard(context, submission),
              ),
            ],
          )
        else
          _paymentsCard(context, submission),
      ],
    );
  }

  Widget _header(BuildContext context, CollectorSubmission submission) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final when = submission.submittedAt;
    final approvedAt = submission.approvedAt;
    final day = submission.collectionDate;
    final details = [
      submission.collectorStaffId,
      submission.branchName,
      if (day != null) 'day of ${isoDate(day)}',
      if (when != null) 'submitted ${dateAndTime(when)}',
      if (approvedAt != null)
        [
          'approved ${dateAndTime(approvedAt)}',
          if (submission.approvedByStaffId != null)
            'by ${submission.approvedByStaffId}',
        ].join(' '),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                submission.collectorName,
                style: textTheme.headlineSmall?.copyWith(
                  fontSize: _nameSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                details,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        StatusPill(
          label: submission.status.label,
          tone: submission.waiting ? StatusTone.warning : StatusTone.success,
        ),
      ],
    );
  }

  static List<(String, String)> _figures(CollectorSubmission submission) {
    final counted = submission.countedAmount;
    final surplus = submission.overageAmount;
    return [
      ('Expected cash', submission.expectedAmount.toString()),
      ('Payments', '${submission.paymentCount}'),
      ('Failed payments', '${submission.failedCount}'),
      if (counted != null) ('Cash counted', counted.toString()),
      if (surplus != null && surplus.isPositive)
        ('Surplus recorded', surplus.toString()),
    ];
  }

  Widget _countCard(BuildContext context, CollectorSubmission submission) {
    final textTheme = Theme.of(context).textTheme;
    final status = AppStatusColors.of(context);
    final total = _count.total;
    final expected = submission.expectedAmount;
    final error = _approveError;

    final (Color colour, Color background, IconData icon, String text) =
        total == expected
            ? (
                status.success,
                status.successContainer,
                Icons.check_circle,
                'Counted $total · matches the expected cash',
              )
            : total < expected
                ? (
                    status.warning,
                    status.warningContainer,
                    Icons.pending_outlined,
                    'Counted $total · ${expected - total} still to count',
                  )
                : (
                    status.neutral,
                    status.neutralContainer,
                    Icons.add_circle_outline,
                    'Counted $total · ${total - expected} over, recorded as a '
                        'surplus',
                  );

    return OutlinedSection(
      key: const Key('sub.countCard'),
      title: 'Count the cash',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter how many of each note and coin you counted.',
            style: textTheme.bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth -
                      _countGap * (_countColumns - 1)) /
                  _countColumns;
              return Wrap(
                spacing: _countGap,
                runSpacing: _countGap,
                children: [
                  for (final d in Denomination.values)
                    SizedBox(
                      width: width,
                      child: DenominationField(
                        denomination: d,
                        subtotal: _count.subtotal(d),
                        enabled: !_approving,
                        onChanged: (count) => setState(
                          () => _count = _count.withCount(d, count),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Container(
              key: const Key('sub.total'),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(AppTheme.controlRadius),
              ),
              child: Row(
                children: [
                  Icon(icon, color: colour),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      style: textTheme.titleSmall?.copyWith(
                        color: colour,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(key: const Key('sub.error'), message: error),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  submission.collectedOn(DateTime.now())
                      ? 'Approving is final and signs '
                          '${submission.collectorName} out until tomorrow.'
                      : "Approving is final. It doesn't sign "
                          '${submission.collectorName} out: this is an '
                          'earlier day.',
                  key: const Key('sub.approveNote'),
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              MainButton(
              key: const Key('sub.approve'),
              onPressed: total >= expected && !_approving ? _approve : null,
              child: _approving
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text('Approving…'),
                      ],
                    )
                  : Text(error == null ? 'Approve' : 'Approve again'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _paymentsCard(BuildContext context, CollectorSubmission submission) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return OutlinedSection(
      key: const Key('sub.payments'),
      title: 'Payments',
      child: submission.payments.isEmpty
          ? Text('No payments in this submission.', style: textTheme.bodyMedium)
          : Column(
              children: [
                for (final (index, p) in submission.payments.indexed)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: index == 0
                          ? null
                          : Border(
                              top: BorderSide(color: scheme.outlineVariant),
                            ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: _timeWidth,
                          child: Text(
                            p.createdAt == null ? '' : clockTime(p.createdAt!),
                            style: textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.memberName, style: textTheme.bodyMedium),
                              Text(
                                '${p.typeLabel} ${p.accountNumber}',
                                style: textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                              if (!p.completed)
                                Text(
                                  'Failed${p.failureReason == null ? '' : ': ${p.failureReason}'}',
                                  style: textTheme.bodySmall
                                      ?.copyWith(color: scheme.error),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          p.amount.plain,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            decoration:
                                p.completed ? null : TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
