import 'package:flutter/material.dart';

import '../common/money.dart';

/// A balance on the account card: its label on the left and the amount
/// on the right. The main one is bold; a [quiet] one is grey.
class AmountLine extends StatelessWidget {
  const AmountLine({
    super.key,
    required this.label,
    required this.money,
    this.quiet = false,
  });

  final String label;
  final Money money;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final colour = quiet ? scheme.onSurfaceVariant : scheme.onSurface;
    final amountStyle = (quiet ? textTheme.bodyMedium : textTheme.titleSmall)
        ?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: quiet ? FontWeight.w400 : FontWeight.w700,
      color: colour,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(color: colour),
            ),
          ),
          Text(money.toString(), style: amountStyle),
        ],
      ),
    );
  }
}
