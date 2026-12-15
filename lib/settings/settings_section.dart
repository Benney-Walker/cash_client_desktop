import 'package:flutter/material.dart';

import '../common/small_caps_heading.dart';

/// One part of Settings (chosen design 19 C): a small grey capital heading,
/// the content, and a hairline under it.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SmallCapsHeading(title),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
