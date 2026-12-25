import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../common/page_title.dart';
import 'approval_api.dart';
import 'approvals_page.dart';
import 'kyc_review_pane.dart';
import 'member_update_review_pane.dart';
import 'review_queue.dart';

/// The state of [ApprovalsPage]: the tab and the waiting counts.
class ApprovalsPageState extends State<ApprovalsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  int? _kycWaiting;
  int? _updatesWaiting;

  // Made here, not lazily: a controller first made in dispose() looks up a
  // widget already removed.
  @override
  void initState() {
    super.initState();
    final tabCount = widget.isManager ? _managerTabCount : _agentTabCount;
    _tabs = TabController(
      length: tabCount,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, tabCount - 1),
    )..addListener(_onTabChanged);
  }

  /// ID documents and Member updates for Managers; ID documents only for
  /// Agents.
  static const int _managerTabCount = 2;
  static const int _agentTabCount = 1;

  void _onTabChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  static String _label(String name, int? count) =>
      count == null || count == 0 ? name : '$name ($count)';

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('page.approvals'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageTitle('Approvals'),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(
                  key: const Key('approvals.tab.kyc'),
                  text: _label('ID documents', _kycWaiting),
                ),
                if (widget.isManager)
                  Tab(
                    key: const Key('approvals.tab.updates'),
                    text: _label('Member updates', _updatesWaiting),
                  ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 20),
          Expanded(
            // Both tabs stay alive, so switching keeps each list and
            // its selection.
            child: IndexedStack(
              index: _tabs.index,
              children: [
                _kycQueue(),
                if (widget.isManager) _updatesQueue(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kycQueue() {
    return ReviewQueue<KycReviewStatus, KycRecord>(
      keyPrefix: 'kyc',
      oneAtATime: true,
      statuses: KycReviewStatus.values,
      statusLabel: (s) => s.label,
      statusKey: (s) => s.name,
      load: (s, page) => widget.api.listKyc(s, page: page),
      idOf: (r) => r.memberId,
      titleOf: (r) => r.memberName,
      subtitleOf: (r) => [
        r.documentType?.label,
        if (r.submittedAt != null) dateAndTime(r.submittedAt!),
      ].whereType<String>().join(' · '),
      pane: (r, onReviewed) => KycReviewPane(
        api: widget.api,
        record: r,
        onReviewed: onReviewed,
      ),
      emptyText: (s) => switch (s) {
        KycReviewStatus.manualReview => 'No ID documents need review.',
        KycReviewStatus.verified => 'No verified ID documents yet.',
        KycReviewStatus.rejected => 'No rejected ID documents.',
      },
      nothingSelected: 'Choose a member on the left to see their ID picture '
          'and approve or reject it.',
      onWaitingCount: (n) => setState(() => _kycWaiting = n),
    );
  }

  Widget _updatesQueue() {
    return ReviewQueue<MemberUpdateStatus, MemberUpdateRequestRecord>(
      keyPrefix: 'upd',
      oneAtATime: true,
      statuses: MemberUpdateStatus.values,
      statusLabel: (s) => s.label,
      statusKey: (s) => s.name,
      load: (s, page) => widget.api.listUpdates(s, page: page),
      idOf: (r) => r.requestId,
      titleOf: (r) => r.memberName,
      subtitleOf: (r) => [
        r.branchName,
        if (r.requestedBy != null) 'by ${r.requestedBy}',
        if (r.requestedAt != null) dateAndTime(r.requestedAt!),
      ].whereType<String>().join(' · '),
      pane: (r, onReviewed) => MemberUpdateReviewPane(
        api: widget.api,
        request: r,
        onReviewed: onReviewed,
      ),
      emptyText: (s) => switch (s) {
        MemberUpdateStatus.pending => 'No member updates are waiting.',
        MemberUpdateStatus.approved => 'No approved member updates yet.',
        MemberUpdateStatus.rejected => 'No rejected member updates.',
      },
      nothingSelected: 'Choose a request on the left to compare the new '
          'details with the current ones.',
      onWaitingCount: (n) => setState(() => _updatesWaiting = n),
    );
  }
}
