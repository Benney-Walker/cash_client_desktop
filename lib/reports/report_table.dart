import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A plain table in a bordered box with a grey heading row (chosen design
/// 14 C); [numeric] columns are right-aligned with tabular figures.
class ReportTable extends StatelessWidget {
  const ReportTable({
    super.key,
    required this.keyPrefix,
    required this.columns,
    required this.rows,
    this.numeric = const {},
  });

  final String keyPrefix;
  final List<String> columns;
  final List<List<String>> rows;
  final Set<int> numeric;

  static const double _headingHeight = 40;
  static const double _rowMinHeight = 40;
  static const double _rowMaxHeight = 52;
  static const double _columnSpacing = 32;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final cellStyle = textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final radius = BorderRadius.circular(AppTheme.cardRadius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                key: Key('$keyPrefix.table'),
                headingRowHeight: _headingHeight,
                dataRowMinHeight: _rowMinHeight,
                dataRowMaxHeight: _rowMaxHeight,
                columnSpacing: _columnSpacing,
                headingRowColor:
                    WidgetStatePropertyAll(scheme.surfaceContainer),
                headingTextStyle: textTheme.labelMedium?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
                dividerThickness: 1,
                columns: [
                  for (final (i, c) in columns.indexed)
                    DataColumn(label: Text(c), numeric: numeric.contains(i)),
                ],
                rows: [
                  for (final (r, row) in rows.indexed)
                    DataRow(
                      key: ValueKey('$keyPrefix.row.$r'),
                      cells: [
                        for (final cell in row)
                          DataCell(Text(cell, style: cellStyle)),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
