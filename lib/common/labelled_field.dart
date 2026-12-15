import 'package:flutter/material.dart';

/// A form field with its label above it, as in the redesign (13 px medium
/// label, 6 px gap), instead of Material's floating label. The label and
/// the field are merged for screen readers, so the field keeps its name.
class LabelledField extends StatelessWidget {
  const LabelledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: _gap),
          child,
        ],
      ),
    );
  }
}
