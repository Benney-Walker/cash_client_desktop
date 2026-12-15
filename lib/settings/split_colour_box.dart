import 'package:flutter/material.dart';

/// A box whose top half is one colour and bottom half another, for the
/// System theme picture.
class SplitColourBox extends StatelessWidget {
  const SplitColourBox({super.key, required this.top, required this.bottom});

  final Color top;
  final Color bottom;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: ColoredBox(color: top)),
        Expanded(child: ColoredBox(color: bottom)),
      ],
    );
  }
}
