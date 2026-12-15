import 'package:flutter/material.dart';

import '../common/money.dart';

/// A label with an amount or a count on the right.
class FigureRow extends StatelessWidget {
  const FigureRow({
    super.key,
    required this.label,
    this.note,
    this.value,
    this.count,
  });

  final String label;
  final String? note;
  final Money? value;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final figure = value?.toString() ?? '${count ?? ''}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.bodyMedium),
                if (note != null)
                  Text(
                    note!,
                    style: textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          Text(
            figure,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
