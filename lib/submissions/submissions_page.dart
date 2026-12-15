import 'package:flutter/material.dart';

import '../common/page_title.dart';
import 'submission_api.dart';
import 'submission_details_pane.dart';
import 'submission_list_tile.dart';
import 'submission_models.dart';

/// The Daily submissions section (option S3, owner decisions 24 November
/// 2026): collectors' handed-in days on the left; the chosen one on the
/// right with its totals, payments and, while it's waiting, the cash-count
/// helper and Approve.
///
/// There's no rejection (backend decision): a count below the expected
/// cash can't be approved, so Approve stays off until the count reaches
/// it. A surplus is approved directly and recorded by the backend.
class SubmissionsPage extends StatefulWidget {
  const SubmissionsPage({super.key, required this.api, this.scopeBranch});

  final SubmissionApi api;

  /// An Agent's branch: the backend lists only its collectors' days, so the
  /// title says so (option B2).
  final String? scopeBranch;

  @override
  State<SubmissionsPage> createState() => _SubmissionsPageState();
}

class _SubmissionsPageState extends State<SubmissionsPage> {
  static const double _listWidth = 280;
  static const double _columnGap = 24;

  SubmissionStatus _status = SubmissionStatus.submitted;
  List<CollectorSubmission> _items = const [];
  int _page = 0;
  bool _hasMore = false;
  int _total = 0;
  bool _loading = false;
  bool _loadingMore = false;
  Object? _error;
  int _loadNumber = 0;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _load();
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

  void _switch(SubmissionStatus status) {
    if (status == _status) return;
    setState(() {
      _status = status;
      _items = const [];
    });
    _load();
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
          Expanded(
            child: Row(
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

    final waitingLabel = _status == SubmissionStatus.submitted && !_loading
        ? 'Waiting ($_total)'
        : 'Waiting';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SegmentedButton<SubmissionStatus>(
              segments: [
                ButtonSegment(
                  value: SubmissionStatus.submitted,
                  label: Text(
                    waitingLabel,
                    key: const Key('sub.tab.submitted'),
                  ),
                ),
                const ButtonSegment(
                  value: SubmissionStatus.approved,
                  label: Text('Approved', key: Key('sub.tab.approved')),
                ),
              ],
              selected: {_status},
              showSelectedIcon: false,
              onSelectionChanged: (s) => _switch(s.single),
            ),
            const Spacer(),
            IconButton(
              key: const Key('sub.refresh'),
              tooltip: 'Refresh',
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(child: body),
      ],
    );
  }
}
