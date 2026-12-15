import 'package:flutter/material.dart';

/// A list on the left and the chosen item's details on the right, with a
/// hairline between them (chosen design 12 A, also used for Approvals'
/// queues and the loan tabs).
class ListDetailLayout extends StatelessWidget {
  const ListDetailLayout({
    super.key,
    required this.list,
    required this.detail,
    this.listWidth = defaultListWidth,
  });

  final Widget list;
  final Widget detail;
  final double listWidth;

  static const double defaultListWidth = 320;
  static const double _gap = 24;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: listWidth, child: list),
        const SizedBox(width: _gap),
        Expanded(
          child: Container(
            padding: const EdgeInsets.only(left: _gap),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: scheme.outlineVariant)),
            ),
            child: detail,
          ),
        ),
      ],
    );
  }
}
