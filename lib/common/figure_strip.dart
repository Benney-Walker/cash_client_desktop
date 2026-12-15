import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A grey band of headline figures, each a small grey label over a 24 px
/// bold value (for example the totals of a daily submission).
class FigureStrip extends StatelessWidget {
  const FigureStrip({super.key, required this.figures, this.keyPrefix});

  /// Label and value pairs, shown left to right.
  final List<(String, String)> figures;

  /// When set, each figure gets the key `<keyPrefix>.figure.<label>`.
  final String? keyPrefix;

  static const double _valueSize = 24;
  static const double _gapBetween = 40;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Wrap(
        spacing: _gapBetween,
        runSpacing: 12,
        children: [
          for (final (label, value) in figures)
            Column(
              key: keyPrefix == null ? null : Key('$keyPrefix.figure.$label'),
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: textTheme.headlineSmall?.copyWith(
                    fontSize: _valueSize,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
