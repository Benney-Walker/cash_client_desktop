import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../branches/branch.dart';
import '../common/labelled_field.dart';
import 'member_api.dart';
import 'member_results_table.dart';
import 'member_search_pane.dart';

/// The state of [MemberSearchPane].
class MemberSearchPaneState extends State<MemberSearchPane> {
  static const double _searchWidth = 420;
  static const double _branchWidth = 240;

  final _query = TextEditingController();
  Timer? _timer;

  /// Each read gets a number; an answer to an older one is ignored, so
  /// slow answers can't overwrite newer results.
  int _readNumber = 0;

  List<Branch> _branches = const [];

  /// The Manager's chosen branch; null is "All branches".
  String? _branchId;

  /// The query the results are for; empty while the list is shown.
  String _searched = '';
  List<MemberSummary> _results = const [];
  int _total = 0;
  int _page = 0;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  Object? _error;

  bool get _isManager => widget.branchApi != null;

  /// A search limited to the chosen branch: the app filters it, so the
  /// backend's total counts every branch and isn't shown.
  bool get _filteredSearch => _branchId != null && _searched.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadBranches();
    _read('');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _query.dispose();
    super.dispose();
  }

  /// Best effort: without the branches the dropdown offers only "All
  /// branches", and the list and search still work.
  Future<void> _loadBranches() async {
    final api = widget.branchApi;
    if (api == null) return;
    try {
      final branches = await api.fetchBranches();
      if (mounted) setState(() => _branches = branches);
    } catch (_) {
      // Leave the dropdown with "All branches" only.
    }
  }

  String get _typedQuery {
    final query = _query.text.trim();
    return query.length < MemberApi.minQueryLength ? '' : query;
  }

  void _changed(String text) {
    _timer?.cancel();
    final query = _typedQuery;
    if (query == _searched) return;
    if (query.isEmpty) {
      _read('');
      return;
    }
    _timer = Timer(widget.debounce, () => _read(query));
  }

  void _setBranch(String? branchId) {
    if (branchId == _branchId) return;
    _timer?.cancel();
    setState(() => _branchId = branchId);
    _read(_typedQuery);
  }

  /// The list (an empty [query]) or a search, from the first page.
  Future<MemberSearchPage> _fetch(String query, int page) => query.isEmpty
      ? widget.api.listMembers(branchId: _branchId, page: page)
      : widget.api.searchMembers(query, page: page, branchId: _branchId);

  Future<void> _read(String query) async {
    final number = ++_readNumber;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _fetch(query, 0);
      if (!mounted || number != _readNumber) return;
      setState(() {
        _searched = query;
        _results = page.items;
        _total = page.totalElements;
        _page = page.number;
        _hasMore = page.hasMore;
      });
    } catch (error) {
      if (!mounted || number != _readNumber) return;
      setState(() {
        _searched = query;
        _results = const [];
        _hasMore = false;
        _error = error;
      });
    } finally {
      if (mounted && number == _readNumber) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _more() async {
    final number = _readNumber;
    setState(() => _loadingMore = true);
    try {
      final page = await _fetch(_searched, _page + 1);
      if (!mounted || number != _readNumber) return;
      setState(() {
        _results = [..._results, ...page.items];
        _total = page.totalElements;
        _page = page.number;
        _hasMore = page.hasMore;
      });
    } catch (error) {
      if (!mounted || number != _readNumber) return;
      setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  String _errorMessage(Object error) {
    if (error is ApiException && error.failure == ApiFailure.notFound) {
      return _searched.isEmpty
          ? "The server doesn't offer the member list yet."
          : "The server doesn't offer member search yet.";
    }
    if (error is ApiException) {
      return commonFailureMessage(
        error,
        action: _searched.isEmpty ? 'list members' : 'search members',
      );
    }
    return 'Something went wrong. Try again.';
  }

  String? get _branchName =>
      _branches.where((b) => b.id == _branchId).firstOrNull?.name;

  String _countLabel() {
    final count = _filteredSearch ? _results.length : _total;
    final members = count == 1 ? '1 member' : '$count members';
    if (_searched.isEmpty) return members;
    final branch = _branchName;
    if (_filteredSearch && branch != null) return '$members found in $branch';
    return '$members found';
  }

  String _emptyText() {
    final branch = _branchName;
    if (_searched.isEmpty) {
      return branch == null
          ? 'No members yet.'
          : 'No members in $branch yet.';
    }
    return branch == null
        ? 'No members match "$_searched".'
        : 'No members in $branch match "$_searched".';
  }

  Widget _branchDropdown() => SizedBox(
        width: _branchWidth,
        child: LabelledField(
          label: 'Branch',
          child: DropdownButtonFormField<String?>(
            key: const Key('members.branch'),
            initialValue: _branchId,
            isExpanded: true,
            items: [
              const DropdownMenuItem(value: null, child: Text('All branches')),
              for (final b in _branches)
                DropdownMenuItem(value: b.id, child: Text(b.name)),
            ],
            onChanged: _setBranch,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            if (_isManager) _branchDropdown(),
            SizedBox(
              width: _searchWidth,
              child: LabelledField(
                label: 'Find a member',
                child: TextField(
                  key: const Key('members.search'),
                  controller: _query,
                  autofocus: true,
                  onChanged: _changed,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) {
                    final query = _typedQuery;
                    if (query.isEmpty) return;
                    _timer?.cancel();
                    _read(query);
                  },
                  decoration: InputDecoration(
                    hintText: 'Name, phone or account number',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _loading
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Builder(
              builder: (context) {
                if (error != null) {
                  return Column(
                    key: const Key('members.searchError'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _errorMessage(error),
                        style: textTheme.bodyMedium
                            ?.copyWith(color: scheme.error),
                      ),
                      TextButton.icon(
                        key: const Key('members.retrySearch'),
                        onPressed: () => _read(_searched),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ],
                  );
                }
                if (_results.isEmpty) {
                  return Text(
                    _emptyText(),
                    key: const Key('members.noResults'),
                    style: textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  );
                }
                return ListView(
                  key: const Key('members.results'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 2),
                      child: Text(
                        _countLabel(),
                        key: const Key('members.count'),
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    MemberResultsTable(
                      members: _results,
                      selectedId: widget.selectedId,
                      onSelect: widget.onSelect,
                    ),
                    if (_hasMore)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          key: const Key('members.more'),
                          onPressed: _loadingMore ? null : _more,
                          child: Text(
                              _loadingMore ? 'Loading…' : 'Show more'),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
