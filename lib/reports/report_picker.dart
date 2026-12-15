import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'report_choice.dart';

/// The reports as cards in a grid (chosen design 14 C). The chosen card is
/// yellow in both modes, with a black edge in light mode and a yellow one
/// in dark. Each card keeps the key `reports.tab.<keyName>`.
class ReportPicker extends StatelessWidget {
  const ReportPicker({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelect,
  });

  final List<ReportChoice> choices;
  final int selected;
  final ValueChanged<int> onSelect;

  static const int _columns = 3;
  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final (index, choice) in choices.indexed)
              SizedBox(
                width: width,
                child: _card(context, index, choice),
              ),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, int index, ReportChoice choice) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final chosen = index == selected;
    final radius = BorderRadius.circular(AppTheme.cardRadius);

    return Semantics(
      selected: chosen,
      button: true,
      child: Material(
        key: Key('reports.tab.${choice.keyName}'),
        color: chosen ? AppColors.accent : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: chosen
              ? BorderSide(
                  color: dark ? AppColors.accent : AppColors.onAccent,
                  width: 2,
                )
              : BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () => onSelect(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  choice.title,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: chosen ? AppColors.onAccent : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  choice.description,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: chosen
                        ? AppColors.onAccentSubtle
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
