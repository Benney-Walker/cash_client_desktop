import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../common/step_flow.dart';
import 'audit_tab.dart';
import 'date_range_bar.dart';
import 'report_api.dart';

/// The state of [AuditTab]: the filters and the entries.
class AuditTabState extends State<AuditTab> {
  static const _k = 'audit';

  late DateTime _from = widget.today.subtract(const Duration(days: 6));
  late DateTime _to = widget.today;
  String? _action;
  String? _targetType;
  final _actor = TextEditingController();
  final _target = TextEditingController();

  List<AuditEntry> _entries = const [];
  int _page = 0;
  bool _hasMore = false;
  int _total = 0;
  bool _loading = false;
  Object? _error;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _actor.dispose();
    _target.dispose();
    super.dispose();
  }

  AuditFilter get _filter => AuditFilter(
        from: _from,
        to: _to,
        action: _action,
        targetType: _targetType,
        actorStaffId: _actor.text.trim(),
        targetId: _target.text.trim(),
      );

  Future<void> _load({bool more = false}) async {
    final run = more ? _run : ++_run;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.api.auditLog(_filter, page: more ? _page + 1 : 0);
      if (!mounted || run != _run) return;
      setState(() {
        _entries = more ? [..._entries, ...page.items] : page.items;
        _page = page.number;
        _hasMore = page.hasMore;
        _total = page.totalElements;
      });
    } catch (e) {
      if (mounted && run == _run) setState(() => _error = e);
    } finally {
      if (mounted && run == _run) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _error;
    final actions = auditActionLabels.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return ListView(
      key: const Key('$_k.view'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DateRangeBar(
              keyPrefix: _k,
              from: _from,
              to: _to,
              today: widget.today,
              onChanged: (f, t) {
                setState(() {
                  _from = f;
                  _to = t;
                });
                _load();
              },
            ),
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<String?>(
                key: const Key('$_k.action'),
                initialValue: _action,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Action', isDense: true),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Every action')),
                  for (final a in actions)
                    DropdownMenuItem(value: a.key, child: Text(a.value)),
                ],
                onChanged: (v) {
                  setState(() => _action = v);
                  _load();
                },
              ),
            ),
            SizedBox(
              width: 200,
              child: DropdownButtonFormField<String?>(
                key: const Key('$_k.targetType'),
                initialValue: _targetType,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'About', isDense: true),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Anything')),
                  for (final t in auditTargetLabels.entries)
                    DropdownMenuItem(value: t.key, child: Text(t.value)),
                ],
                onChanged: (v) {
                  setState(() => _targetType = v);
                  _load();
                },
              ),
            ),
            SizedBox(
              width: 160,
              child: TextField(
                key: const Key('$_k.actor'),
                controller: _actor,
                decoration: const InputDecoration(labelText: 'By staff ID', isDense: true),
                onSubmitted: (_) => _load(),
              ),
            ),
            SizedBox(
              width: 200,
              child: TextField(
                key: const Key('$_k.target'),
                controller: _target,
                decoration: const InputDecoration(labelText: 'Record ID', isDense: true),
                onSubmitted: (_) => _load(),
              ),
            ),
            FilledButton(
              key: const Key('$_k.apply'),
              onPressed: _loading ? null : _load,
              child: const Text('Show'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (error != null)
          ErrorBanner(
            key: const Key('$_k.error'),
            message: reportErrorMessage(error),
            actionLabel: 'Try again',
            onAction: _load,
          ),
        if (_entries.isEmpty && _loading)
          const Center(child: CircularProgressIndicator())
        else if (_entries.isEmpty && error == null)
          Text(
            'Nothing recorded for these filters.',
            key: const Key('$_k.empty'),
            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          )
        else ...[
          Text(
            _total == 1 ? '1 entry' : '$_total entries',
            key: const Key('$_k.count'),
            style: textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          for (final e in _entries)
            Card(
              key: Key('$_k.entry.${e.id}'),
              margin: const EdgeInsets.only(bottom: 6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 150,
                      child: Text(
                        dateAndTime(e.occurredAt.toLocal()),
                        style: textTheme.bodySmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.actionLabel,
                            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            [
                              e.actorStaffId == null ? 'By the system' : 'By ${e.actorStaffId}',
                              if (e.targetLabel != null) e.targetLabel!,
                            ].join(' · '),
                            style: textTheme.bodySmall,
                          ),
                          if (e.details != null)
                            Text(
                              e.details!,
                              style: textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_hasMore)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('$_k.more'),
                onPressed: _loading ? null : () => _load(more: true),
                child: Text(_loading ? 'Loading…' : 'Show more'),
              ),
            ),
        ],
      ],
    );
  }
}
