import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../common/dates.dart';
import '../common/page_title.dart';
import '../reports/report_table.dart';
import 'submission_api.dart';
import 'submission_details_pane.dart';
import 'submission_list_tile.dart';
import 'submission_models.dart';
import 'submissions_page.dart';

/// The state of [SubmissionsPage].
class SubmissionsPageState extends State<SubmissionsPage> {
  static const double _listWidth = 280;
  static const double _columnGap = 24;
  static const double _tabsWidth = 560;

  late SubmissionsTab _tab = widget.initialTab;

  SubmissionStatus get _status => _tab == SubmissionsTab.approved
      ? SubmissionStatus.approved
      : SubmissionStatus.submitted;
  List<CollectorSubmission> _items = const [];
  int _page = 0;
  bool _hasMore = false;
  int _total = 0;
  bool _loading = false;
  bool _loadingMore = false;
  Object? _error;
  int _loadNumber = 0;
  String? _selectedId;

  /// Days before today not handed in yet (owner decision 30 December
  /// 2026); loaded with the page so the tab can show how many.
  List<UnsubmittedDay>? _missed;
  Object? _missedError;
  bool _missedLoading = false;
  int _missedRun = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _loadMissed();
  }

  void _refreshAll() {
    _load();
    _loadMissed();
  }

  Future<void> _loadMissed() async {
    final run = ++_missedRun;
    setState(() {
      _missedLoading = true;
      _missedError = null;
    });
    try {
      final days = await widget.api.missedDays(today: DateTime.now());
      if (mounted && run == _missedRun) setState(() => _missed = days);
    } catch (error) {
      if (mounted && run == _missedRun) setState(() => _missedError = error);
    } finally {
      if (mounted && run == _missedRun) {
        setState(() => _missedLoading = false);
      }
    }
  }

  Future<void> _load() async {
    final number = ++_loadNumber;
    final status = _status;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.api.list(status);
      if (!mounted || number != _loadNumber) return;
      setState(() {
        _items = page.items;
        _page = page.number;
        _hasMore = page.hasMore;
        _total = page.totalElements;
      });
    } catch (error) {
      if (!mounted || number != _loadNumber) return;
      setState(() => _error = error);
    } finally {
      if (mounted && number == _loadNumber) setState(() => _loading = false);
    }
  }

  Future<void> _more() async {
    final number = _loadNumber;
    setState(() => _loadingMore = true);
    try {
      final page = await widget.api.list(_status, page: _page + 1);
      if (!mounted || number != _loadNumber) return;
      setState(() {
        _items = [..._items, ...page.items];
        _page = page.number;
        _hasMore = page.hasMore;
        _total = page.totalElements;
      });
    } catch (error) {
      if (mounted && number == _loadNumber) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _switch(SubmissionsTab tab) {
    if (tab == _tab) return;
    final listChanges = tab != SubmissionsTab.notSubmitted &&
        (_tab == SubmissionsTab.notSubmitted ||
            _status !=
                (tab == SubmissionsTab.approved
                    ? SubmissionStatus.approved
                    : SubmissionStatus.submitted));
    setState(() {
      _tab = tab;
      if (listChanges) _items = const [];
    });
    if (listChanges) _load();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedId;

    return Padding(
      key: const Key('page.submissions'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageTitle('Daily submissions', scopeBranch: widget.scopeBranch),
          const SizedBox(height: 24),
          _tabs(),
          const SizedBox(height: 16),
          Expanded(
            child: _tab == SubmissionsTab.notSubmitted
                ? _missedView(context)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: _listWidth, child: _list(context)),
                      const SizedBox(width: _columnGap),
                      Expanded(
                        child: selected == null
                            ? _nothingSelected(context)
                            : SubmissionDetailsPane(
                                key: ValueKey(selected),
                                api: widget.api,
                                submissionId: selected,
                                onApproved: _load,
                              ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _nothingSelected(BuildContext context) {
    return Align(
      key: const Key('sub.nothingSelected'),
      alignment: Alignment.topLeft,
      child: Text(
        'Choose a collector on the left to see their day and count the '
        'cash they handed in.',
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _error;

    Widget body;
    if (_items.isEmpty && _loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null && _items.isEmpty) {
      body = Column(
        key: const Key('sub.listError'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            submissionLoadErrorMessage(error),
            style: textTheme.bodyMedium?.copyWith(color: scheme.error),
          ),
          TextButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    } else if (_items.isEmpty) {
      body = Text(
        _status == SubmissionStatus.submitted
            ? 'No submissions are waiting.'
            : 'No approved submissions yet.',
        key: const Key('sub.empty'),
        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    } else {
      body = ListView(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              _total == 1 ? '1 submission' : '$_total submissions',
              style: textTheme.labelMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          for (final item in _items)
            SubmissionListTile(
              item: item,
              selected: item.submissionId == _selectedId,
              onTap: () => setState(() => _selectedId = item.submissionId),
            ),
          if (_hasMore)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('sub.more'),
                onPressed: _loadingMore ? null : _more,
                child: Text(_loadingMore ? 'Loading…' : 'Show more'),
              ),
            ),
        ],
      );
    }

    return body;
  }

  Widget _tabs() {
    final waitingLabel = _tab == SubmissionsTab.waiting && !_loading
        ? 'Waiting ($_total)'
        : 'Waiting';
    final missed = _missed;
    final missedLabel =
        missed == null ? 'Not submitted' : 'Not submitted (${missed.length})';

    return Row(
      children: [
        SizedBox(
          width: _tabsWidth,
          child: SegmentedButton<SubmissionsTab>(
            segments: [
              ButtonSegment(
                value: SubmissionsTab.waiting,
                label: Text(waitingLabel, key: const Key('sub.tab.submitted')),
              ),
              const ButtonSegment(
                value: SubmissionsTab.approved,
                label: Text('Approved', key: Key('sub.tab.approved')),
              ),
              ButtonSegment(
                value: SubmissionsTab.notSubmitted,
                label: Text(missedLabel, key: const Key('sub.tab.notSubmitted')),
              ),
            ],
            selected: {_tab},
            showSelectedIcon: false,
            onSelectionChanged: (s) => _switch(s.single),
          ),
        ),
        IconButton(
          key: const Key('sub.refresh'),
          tooltip: 'Refresh',
          onPressed: _loading || _missedLoading ? null : _refreshAll,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget _missedView(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final missed = _missed;
    final error = _missedError;

    if (missed == null && _missedLoading) {
      return const Align(
        alignment: Alignment.topLeft,
        child: CircularProgressIndicator(),
      );
    }
    if (missed == null || (error != null && missed.isEmpty)) {
      return Column(
        key: const Key('sub.missedError'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error is ApiException && error.failure == ApiFailure.notFound
                ? "The server doesn't list days not submitted yet."
                : submissionLoadErrorMessage(error ?? ''),
            style: textTheme.bodyMedium?.copyWith(color: scheme.error),
          ),
          TextButton.icon(
            onPressed: _loadMissed,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }
    if (missed.isEmpty) {
      return Text(
        'Every collector has handed in their earlier days.',
        key: const Key('sub.missedEmpty'),
        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return ListView(
      children: [
        Text(
          "These collectors still hold cash from days they haven't "
          'submitted. They submit each day from the mobile app.',
          style:
              textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        ReportTable(
          keyPrefix: 'sub.missed',
          columns: const ['Collector', 'Branch', 'Day', 'Payments', 'Cash held'],
          numeric: const {3, 4},
          rows: [
            for (final day in missed)
              [
                day.collectorName,
                day.branchName ?? '—',
                isoDate(day.date),
                day.failedCount == 0
                    ? '${day.paymentCount}'
                    : '${day.paymentCount} (${day.failedCount} failed)',
                day.amount.plain,
              ],
          ],
        ),
      ],
    );
  }
}
