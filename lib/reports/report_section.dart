import 'package:flutter/material.dart';

/// A part of a report: an 18 px bold heading over its table.
class ReportSection extends StatelessWidget {
  const ReportSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  static const double _titleSize = 18;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: _titleSize,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}
