import 'package:flutter/material.dart';

import '../branches/branch.dart';
import '../common/step_flow.dart';
import 'date_range_bar.dart';
import 'pdf_actions.dart';
import 'report_api.dart';
import 'report_tab.dart';

/// The state of [ReportTab]: the filters and the loaded report.
class ReportTabState<T> extends State<ReportTab<T>> {
  late DateTime _from = DateTime(widget.today.year, widget.today.month);
  late DateTime _to = widget.today;
  String? _branchId;
  T? _report;
  Object? _error;
  bool _loading = false;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTime? get _f => widget.dated ? _from : null;
  DateTime? get _t => widget.dated ? _to : null;

  Future<void> _load() async {
    final run = ++_run;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final report = await widget.load(_f, _t, _branchId);
      if (mounted && run == _run) setState(() => _report = report);
    } catch (e) {
      if (mounted && run == _run) setState(() => _error = e);
    } finally {
      if (mounted && run == _run) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.keyPrefix;
    final branches = widget.branches;
    final report = _report;
    final error = _error;
    final branchName = _branchId == null
        ? null
        : branches?.where((b) => b.id == _branchId).firstOrNull?.name;

    return ListView(
      key: Key('$k.view'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (widget.dated)
                    DateRangeBar(
                      keyPrefix: k,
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
                  if (branches != null)
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<String?>(
                        key: Key('$k.branch'),
                        initialValue: _branchId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Branch', isDense: true),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All branches')),
                          for (final b in branches)
                            DropdownMenuItem(value: b.id, child: Text(b.name)),
                        ],
                        onChanged: (id) {
                          setState(() => _branchId = id);
                          _load();
                        },
                      ),
                    ),
                  IconButton.outlined(
                    key: Key('$k.refresh'),
                    tooltip: 'Refresh',
                    onPressed: _loading ? null : _load,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            PdfActions(
              keyPrefix: k,
              load: () => widget.pdf(_f, _t, _branchId),
              fileName: [
                widget.fileName(_f, _t),
                if (branchName != null)
                  branchName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-'),
              ].join('-'),
              savePdf: widget.savePdf,
              printPdf: widget.printPdf,
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (report == null && error == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (error != null && report == null)
          ErrorBanner(
            key: Key('$k.error'),
            message: reportErrorMessage(error),
            actionLabel: 'Try again',
            onAction: _load,
          )
        else ...[
          if (error != null) ...[
            ErrorBanner(message: reportErrorMessage(error)),
            const SizedBox(height: 12),
          ],
          widget.body(context, report as T),
        ],
      ],
    );
  }
}
