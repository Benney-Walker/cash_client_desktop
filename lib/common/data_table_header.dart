import 'package:flutter/material.dart';

/// The grey header row of a redesign table: small grey column titles with
/// the given flex widths (chosen designs 07 and 16).
class DataTableHeader extends StatelessWidget {
  const DataTableHeader({super.key, required this.columns});

  /// Each column's title and flex.
  final List<(String, int)> columns;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        );
    return Container(
      color: scheme.surfaceContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          for (final (title, flex) in columns)
            Expanded(flex: flex, child: Text(title, style: style)),
        ],
      ),
    );
  }
}
