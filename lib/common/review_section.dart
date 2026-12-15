import 'package:flutter/material.dart';

/// One titled block of label/value rows on a review step, with an Edit
/// link back to the step it came from.
class ReviewSection extends StatelessWidget {
  const ReviewSection({
    super.key,
    required this.title,
    required this.rows,
    required this.onEdit,
    required this.keyPrefix,
  });

  final String title;
  final List<(String, String)> rows;
  final VoidCallback onEdit;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: textTheme.labelLarge)),
              TextButton(
                key: Key('$keyPrefix.edit.$title'),
                onPressed: onEdit,
                child: const Text('Edit'),
              ),
            ],
          ),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 130,
                    child: Text(
                      label,
                      style: textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(child: Text(value, style: textTheme.bodyMedium)),
                ],
              ),
            ),
          const Divider(height: 12),
        ],
      ),
    );
  }
}
