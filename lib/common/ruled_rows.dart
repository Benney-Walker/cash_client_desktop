import 'package:flutter/material.dart';

/// Rows with a hairline between each, as in the redesign's detail cards.
class RuledRows extends StatelessWidget {
  const RuledRows({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: Theme.of(context).colorScheme.outlineVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed)
          DecoratedBox(
            decoration: BoxDecoration(
              border: index == 0 ? null : Border(top: line),
            ),
            child: child,
          ),
      ],
    );
  }
}
