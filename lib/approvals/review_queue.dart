import 'package:flutter/material.dart';

import '../common/list_detail_layout.dart';
import '../common/selectable_list_tile.dart';
import '../theme/app_theme.dart';
import 'approval_api.dart';

/// What a review pane calls once its item is approved or rejected, with
/// the line to show above the list.
typedef OnReviewed = void Function(String message);

/// One review queue, shared by Approvals' two tabs and Loans' applications.
///
/// Two layouts: a status picker and the paged list on the left with the
/// chosen item on the right (chosen design 12 A, for loan applications), or
/// [oneAtATime] (chosen design 15 C, for Approvals): a grey band with the
/// status picker, "1 of 3 waiting for review" and Previous / Next, and the
/// current item filling the page. In that layout the first item opens by
/// itself and the item's area keeps the key `<keyPrefix>.item.<id>`.
///
/// After a review the item leaves the list (its status changed) and the next
/// one opens, so a queue can be worked through in order.
class ReviewQueue<S, T> extends StatefulWidget {
  const ReviewQueue({
    super.key,
    required this.keyPrefix,
    required this.statuses,
    required this.statusLabel,
    required this.statusKey,
    required this.load,
    required this.idOf,
    required this.titleOf,
    required this.subtitleOf,
    required this.pane,
    required this.emptyText,
    required this.nothingSelected,
    required this.nothingSelectedIcon,
    this.onWaitingCount,
    this.oneAtATime = false,
  });

  /// Test keys: `<keyPrefix>.item.<id>`, `.status`, `.more`, `.done`, …
  final String keyPrefix;

  /// The first is the waiting status, shown first and counted.
  final List<S> statuses;
  final String Function(S status) statusLabel;

  /// A short name for test keys: `<keyPrefix>.tab.<statusKey>`.
  final String Function(S status) statusKey;
  final Future<PagedResult<T>> Function(S status, int page) load;
  final String Function(T item) idOf;
  final String Function(T item) titleOf;
  final String Function(T item) subtitleOf;
  final Widget Function(T item, OnReviewed onReviewed) pane;
  final String Function(S status) emptyText;
  final String nothingSelected;
  final IconData nothingSelectedIcon;

  /// The number waiting, each time the waiting list loads or shrinks.
  final ValueChanged<int>? onWaitingCount;

  /// Show one item at a time with Previous and Next instead of a list.
  final bool oneAtATime;

  @override
  State<ReviewQueue<S, T>> createState() => _ReviewQueueState<S, T>();
}

class _ReviewQueueState<S, T> extends State<ReviewQueue<S, T>> {
  static const double _bandPickerWidth = 280;

  late S _status = widget.statuses.first;
  List<T> _items = const [];
  int _page = 0;
  bool _hasMore = false;
  int _total = 0;
  bool _loading = false;
  bool _loadingMore = false;
  Object? _error;
  int _loadNumber = 0;
  String? _selectedId;
  String? _done;

  String get _k => widget.keyPrefix;
  bool get _onWaiting => _status == widget.statuses.first;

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
      final page = await widget.load(status, 0);
      if (!mounted || number != _loadNumber) return;
      setState(() {
        _items = page.items;
        _page = page.number;
        _hasMore = page.hasMore;
        _total = page.totalElements;
        if (!_items.any((i) => widget.idOf(i) == _selectedId)) {
          _selectedId = widget.oneAtATime && _items.isNotEmpty
              ? widget.idOf(_items.first)
              : null;
        }
      });
      if (_onWaiting) widget.onWaitingCount?.call(_total);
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
      final page = await widget.load(_status, _page + 1);
      if (!mounted || number != _loadNumber) return;
      final known = {for (final i in _items) widget.idOf(i)};
      setState(() {
        // An item reviewed since the last page shifts the pages by one, so
        // skip any already listed.
        _items = [
          ..._items,
          ...page.items.where((i) => !known.contains(widget.idOf(i))),
        ];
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

  void _switch(S status) {
    if (status == _status) return;
    setState(() {
      _status = status;
      _items = const [];
      _selectedId = null;
      _done = null;
    });
    _load();
  }

  void _reviewed(String id, String message) {
    final index = _items.indexWhere((i) => widget.idOf(i) == id);
    if (index < 0) return;
    final rest = [..._items]..removeAt(index);
    setState(() {
      _items = rest;
      _total = _total > 0 ? _total - 1 : 0;
      _done = message;
      _selectedId = rest.isEmpty
          ? null
          : widget.idOf(rest[index < rest.length ? index : rest.length - 1]);
    });
    if (_onWaiting) widget.onWaitingCount?.call(_total);
  }

  int get _selectedIndex =>
      _items.indexWhere((i) => widget.idOf(i) == _selectedId);

  void _show(int index) => setState(() {
        _selectedId = widget.idOf(_items[index]);
        _done = null;
      });

  void _previous() {
    final index = _selectedIndex;
    if (index > 0) {
      _show(index - 1);
    }
  }

  Future<void> _next() async {
    final index = _selectedIndex;
    if (index + 1 >= _items.length && _hasMore) {
      await _more();
    }
    if (mounted && index + 1 < _items.length) {
      _show(index + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.oneAtATime) {
      return _oneAtATime(context);
    }
    T? selected;
    for (final item in _items) {
      if (widget.idOf(item) == _selectedId) selected = item;
    }
    final item = selected;

    final scheme = Theme.of(context).colorScheme;

    return ListDetailLayout(
      list: _list(context),
      detail: item == null
          ? Align(
              key: Key('$_k.nothingSelected'),
              alignment: Alignment.topLeft,
              child: Text(
                widget.nothingSelected,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            )
          : KeyedSubtree(
              key: ValueKey('${widget.idOf(item)}-$_status'),
              child: widget.pane(
                item,
                (message) => _reviewed(widget.idOf(item), message),
              ),
            ),
    );
  }

  Widget _statusPicker() {
    if (widget.statuses.length <= 3) {
      return SegmentedButton<S>(
        key: Key('$_k.status'),
        segments: [
          for (final s in widget.statuses)
            ButtonSegment(
              value: s,
              label: Text(widget.statusLabel(s), key: Key('$_k.tab.${widget.statusKey(s)}')),
            ),
        ],
        selected: {_status},
        showSelectedIcon: false,
        onSelectionChanged: (s) => _switch(s.single),
      );
    }
    return DropdownButtonFormField<S>(
      key: Key('$_k.status'),
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Show', isDense: true),
      items: [
        for (final s in widget.statuses)
          DropdownMenuItem(value: s, child: Text(widget.statusLabel(s))),
      ],
      onChanged: (s) {
        if (s != null) _switch(s);
      },
    );
  }

  Widget _list(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _error;
    final done = _done;

    Widget body;
    if (_items.isEmpty && _loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null && _items.isEmpty) {
      body = Column(
        key: Key('$_k.listError'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            approvalErrorMessage(error),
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
        widget.emptyText(_status),
        key: Key('$_k.empty'),
        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    } else {
      body = ListView(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              _total == 1 ? '1 item' : '$_total items',
              key: Key('$_k.count'),
              style: textTheme.labelMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          for (final item in _items)
            SelectableListTile(
              key: Key('$_k.item.${widget.idOf(item)}'),
              title: widget.titleOf(item),
              subtitle: Text(widget.subtitleOf(item)),
              selected: widget.idOf(item) == _selectedId,
              onTap: () => setState(() {
                _selectedId = widget.idOf(item);
                _done = null;
              }),
            ),
          if (_hasMore)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: Key('$_k.more'),
                onPressed: _loadingMore ? null : _more,
                child: Text(_loadingMore ? 'Loading…' : 'Show more'),
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(child: _statusPicker()),
            const SizedBox(width: 8),
            IconButton(
              key: Key('$_k.refresh'),
              tooltip: 'Refresh',
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (done != null) ...[
          const SizedBox(height: 12),
          Row(
            key: Key('$_k.done'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle_outline, color: scheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(done, style: textTheme.bodyMedium)),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Expanded(child: body),
      ],
    );
  }

  /// Chosen design 15 C: the band, then the current item.
  Widget _oneAtATime(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _error;
    final done = _done;
    final index = _selectedIndex;
    final item = index < 0 ? null : _items[index];

    final Widget body;
    if (item != null) {
      body = KeyedSubtree(
        key: ValueKey('${widget.idOf(item)}-$_status'),
        child: KeyedSubtree(
          key: Key('$_k.item.${widget.idOf(item)}'),
          child: widget.pane(
            item,
            (message) => _reviewed(widget.idOf(item), message),
          ),
        ),
      );
    } else if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Column(
        key: Key('$_k.listError'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            approvalErrorMessage(error),
            style: textTheme.bodyMedium?.copyWith(color: scheme.error),
          ),
          TextButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    } else {
      body = Text(
        widget.emptyText(_status),
        key: Key('$_k.empty'),
        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _band(context, index),
        if (done != null) ...[
          const SizedBox(height: 12),
          Row(
            key: Key('$_k.done'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle_outline, color: scheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(done, style: textTheme.bodyMedium)),
            ],
          ),
        ],
        const SizedBox(height: 20),
        Expanded(child: body),
      ],
    );
  }

  /// The grey band: which list, where in it, and Previous / Next.
  Widget _band(BuildContext context, int index) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final position = _items.isEmpty
        ? (_loading ? 'Loading…' : 'Nothing here')
        : _onWaiting
            ? '${index + 1} of $_total waiting for review'
            : '${index + 1} of $_total';

    return Container(
      key: Key('$_k.band'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Row(
        children: [
          SizedBox(width: _bandPickerWidth, child: _statusPicker()),
          const SizedBox(width: 16),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                position,
                key: Key('$_k.count'),
                style: textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          IconButton.outlined(
            key: Key('$_k.refresh'),
            tooltip: 'Refresh',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            key: Key('$_k.previous'),
            tooltip: 'Previous',
            onPressed: index > 0 ? _previous : null,
            icon: const Icon(Icons.chevron_left),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            key: Key('$_k.next'),
            tooltip: 'Next',
            onPressed: index >= 0 &&
                    (index + 1 < _items.length || _hasMore) &&
                    !_loadingMore
                ? _next
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
