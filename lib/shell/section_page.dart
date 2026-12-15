import 'package:flutter/material.dart';

export 'section_placeholder.dart';

/// The common layout for a page in the content area: a heading, then the
/// page's content, scrolling together.
class SectionPage extends StatelessWidget {
  const SectionPage({
    super.key,
    required this.title,
    required this.child,
    this.maxContentWidth,
  });

  final String title;
  final Widget child;

  /// Caps the width of forms and settings, which are hard to read when they
  /// stretch across a maximised window. Leave null for tables and dashboards.
  final double? maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    Widget content = child;
    final maxWidth = maxContentWidth;
    if (maxWidth != null) {
      content = Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: content,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 32),
      children: [
        Text(title, style: textTheme.headlineMedium),
        const SizedBox(height: 24),
        content,
      ],
    );
  }
}
