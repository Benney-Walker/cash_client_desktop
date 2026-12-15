import 'package:flutter/material.dart';

/// "Parent › Current" above a page title. The parent is a link back.
class Breadcrumb extends StatelessWidget {
  const Breadcrumb({
    super.key,
    required this.parentLabel,
    required this.currentLabel,
    required this.onParent,
    this.parentKey,
  });

  final String parentLabel;
  final String currentLabel;
  final VoidCallback? onParent;
  final Key? parentKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        TextButton(
          key: parentKey,
          style: TextButton.styleFrom(
            foregroundColor: scheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            textStyle: textTheme.bodyMedium?.copyWith(
              decoration: TextDecoration.underline,
            ),
          ),
          onPressed: onParent,
          child: Text(parentLabel),
        ),
        Icon(Icons.chevron_right, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          currentLabel,
          style:
              textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
