import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'transaction_models.dart';

/// The kinds of transaction as one bordered row of tabs (chosen design
/// 09 A). The chosen one is filled like a main button. Each tab keeps its
/// `transactions.kind.<name>` key.
class TransactionKindTabs extends StatelessWidget {
  const TransactionKindTabs({
    super.key,
    required this.keyPrefix,
    required this.selected,
    required this.isAvailable,
    required this.onSelect,
  });

  final String keyPrefix;
  final TransactionKind selected;
  final bool Function(TransactionKind kind) isAvailable;
  final ValueChanged<TransactionKind> onSelect;

  static const double _innerPadding = 3;
  static const double _tabRadius = 6;
  static const double _tabVerticalPadding = 8;
  static const double _disabledOpacity = 0.38;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(_innerPadding),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Wrap(
          spacing: 2,
          runSpacing: 2,
          children: [
            for (final kind in TransactionKind.values) _tab(context, kind),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, TransactionKind kind) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final chosen = selected == kind;
    final available = isAvailable(kind);
    final labelColour = chosen
        ? scheme.onPrimary
        : available
            ? scheme.onSurface
            : scheme.onSurface.withValues(alpha: _disabledOpacity);

    return ChoiceChip(
      key: Key('$keyPrefix.kind.${kind.name}'),
      label: Text(kind.tab),
      selected: chosen,
      showCheckmark: false,
      onSelected: available ? (_) => onSelect(kind) : null,
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      labelStyle: textTheme.labelLarge
          ?.copyWith(fontWeight: FontWeight.w600, color: labelColour),
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? scheme.primary
            : Colors.transparent,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_tabRadius),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: _tabVerticalPadding,
      ),
    );
  }
}
