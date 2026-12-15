import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/labelled_field.dart';
import '../common/money.dart';
import 'submission_models.dart';

/// A count box for one note or coin: its label above, the subtotal under.
class DenominationField extends StatelessWidget {
  const DenominationField({
    super.key,
    required this.denomination,
    required this.subtotal,
    required this.enabled,
    required this.onChanged,
  });

  final Denomination denomination;
  final Money subtotal;
  final bool enabled;
  final ValueChanged<int> onChanged;

  static const int _maxDigits = 5;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabelledField(
          label: denomination.label,
          child: TextField(
            key: Key('sub.count.${denomination.name}'),
            enabled: enabled,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(_maxDigits),
            ],
            style:
                const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
            decoration: const InputDecoration(isDense: true),
            onChanged: (text) => onChanged(int.tryParse(text) ?? 0),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtotal.plain,
          style: textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: scheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
