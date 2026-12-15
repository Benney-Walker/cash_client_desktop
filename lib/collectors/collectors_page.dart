import 'package:flutter/material.dart';

import '../common/dates.dart';
import '../common/floating_panel.dart';
import '../common/page_title.dart';
import '../common/selectable_list_tile.dart';
import '../common/step_flow.dart';
import '../staff/staff_api.dart';
import '../staff/staff_models.dart';
import '../theme/app_theme.dart';
import 'collector_api.dart';
import 'collector_day_pane.dart';

/// The Collectors section (chosen design 11 B): one big map, with the
/// collectors and their payments for the chosen day in a panel on its
/// left, and the chosen collector's day (summary and timeline) in a panel
/// on its right. The route is drawn with the payments pinned on it.
///
/// Any day in the last 90 days, the backend's retention. Release phone
/// stays on the Staff page (owner decision). Agents see their own branch's
/// collectors, Administrators every branch's (the backend decides).
class CollectorsPage extends StatefulWidget {
  const CollectorsPage({
    super.key,
    required this.api,
    required this.staffApi,
    this.scopeBranch,
    this.showTiles = true,
    this.now = DateTime.now,
  });

  final CollectorApi api;
  final StaffApi staffApi;

  /// An Agent's branch, for the "… branch only" chip (option B2).
  final String? scopeBranch;

  /// Off in tests, so no map tiles are downloaded.
  final bool showTiles;
  final DateTime Function() now;

  @override
  State<CollectorsPage> createState() => _CollectorsPageState();
}

class _CollectorsPageState extends State<CollectorsPage> {
  static const _k = 'collectors';
  static const double _listWidth = 280;
  static const double _panelMargin = 16;

  late DateTime _date = _today;
  List<StaffMember> _collectors = const [];
  bool _loading = true;
  Object? _error;
  Map<String, CollectorDayTotal>? _totals;
  bool _totalsFailed = false;
  int _totalsRun = 0;
  String? _selectedId;

  DateTime get _today {
    final now = widget.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get _firstDay =>
      _today.subtract(const Duration(days: CollectorApi.keptDays - 1));

  @override
  void initState() {
    super.initState();
    _loadCollectors();
    _loadTotals();
  }

  Future<void> _loadCollectors() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final staff = await widget.staffApi.listStaff();
      if (!mounted) return;
      setState(() => _collectors = staff.where((s) => s.isCollector).toList());
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadTotals() async {
    final run = ++_totalsRun;
    setState(() {
      _totals = null;
      _totalsFailed = false;
    });
    try {
      final totals = await widget.api.dayTotals(_date);
      if (mounted && run == _totalsRun) setState(() => _totals = totals);
    } catch (_) {
      if (mounted && run == _totalsRun) setState(() => _totalsFailed = true);
    }
  }

  void _setDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    if (day == _date || day.isBefore(_firstDay) || day.isAfter(_today)) return;
    setState(() => _date = day);
    _loadTotals();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: _firstDay,
      lastDate: _today,
      initialDate: _date,
      helpText: "Collector's day",
    );
    if (picked != null) _setDate(picked);
  }

  String get _dateLabel {
    if (_date == _today) return 'Today';
    if (_date == _today.subtract(const Duration(days: 1))) return 'Yesterday';
    return isoDate(_date);
  }

  @override
  Widget build(BuildContext context) {
    StaffMember? selected;
    for (final c in _collectors) {
      if (c.staffId == _selectedId) selected = c;
    }
    final collector = selected;

    return Padding(
      key: const Key('page.collectors'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PageTitle('Collectors', scopeBranch: widget.scopeBranch),
              ),
              _dateControls(),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(child: _mapArea(context, collector)),
        ],
      ),
    );
  }

  /// The big map with the collectors floating on its left (chosen design
  /// 11 B). Before a collector is chosen the area is plain grey.
  Widget _mapArea(BuildContext context, StaffMember? collector) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTheme.cardRadius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: collector == null
                  ? _nothingSelected(context)
                  : CollectorDayPane(
                      key: ValueKey('${collector.staffId}-${isoDate(_date)}'),
                      api: widget.api,
                      collector: collector,
                      date: _date,
                      showTiles: widget.showTiles,
                      mapLeftInset: _listWidth + _panelMargin,
                    ),
            ),
            Positioned(
              top: _panelMargin,
              left: _panelMargin,
              bottom: _panelMargin,
              width: _listWidth,
              child: FloatingPanel(child: _list(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nothingSelected(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      key: const Key('$_k.nothingSelected'),
      color: scheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.only(left: _listWidth + _panelMargin * 2),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Choose a collector to see their route and payments for the '
              'day.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateControls() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          key: const Key('$_k.previousDay'),
          tooltip: 'Day before',
          onPressed: _date.isAfter(_firstDay)
              ? () => _setDate(_date.subtract(const Duration(days: 1)))
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        const SizedBox(width: 6),
        OutlinedButton.icon(
          key: const Key('$_k.date'),
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(_dateLabel),
        ),
        const SizedBox(width: 6),
        IconButton.outlined(
          key: const Key('$_k.nextDay'),
          tooltip: 'Day after',
          onPressed: _date.isBefore(_today)
              ? () => _setDate(_date.add(const Duration(days: 1)))
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
        const SizedBox(width: 6),
        IconButton.outlined(
          key: const Key('$_k.refresh'),
          tooltip: 'Refresh',
          onPressed: () {
            _loadCollectors();
            _loadTotals();
          },
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  String _subtitle(StaffMember c) {
    if (_totalsFailed) return "Day's payments couldn't be loaded";
    final totals = _totals;
    if (totals == null) return '…';
    final t = totals[c.staffId];
    if (t == null || t.payments == 0) return 'No payments';
    return '${t.payments == 1 ? '1 payment' : '${t.payments} payments'} · '
        '${t.amount}';
  }

  Widget _list(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _error;

    if (_collectors.isEmpty && _loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null && _collectors.isEmpty) {
      return Column(
        key: const Key('$_k.listError'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            staffActionErrorMessage(error),
            style: textTheme.bodyMedium?.copyWith(color: scheme.error),
          ),
          TextButton.icon(
            onPressed: _loadCollectors,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }
    if (_collectors.isEmpty) {
      return Text(
        'No collectors yet.',
        key: const Key('$_k.empty'),
        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return ListView(
      shrinkWrap: true,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
          child: Text(
            _collectors.length == 1
                ? '1 collector'
                : '${_collectors.length} collectors',
            style:
                textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        for (final c in _collectors)
          SelectableListTile(
            key: Key('$_k.item.${c.staffId}'),
            title: c.fullName,
            subtitle: Text(
              _subtitle(c),
              key: Key('$_k.total.${c.staffId}'),
            ),
            selected: c.staffId == _selectedId,
            trailing: c.isActive
                ? null
                : const StatusPill(label: 'Inactive', tone: StatusTone.neutral),
            onTap: () => setState(() => _selectedId = c.staffId),
          ),
      ],
    );
  }
}
