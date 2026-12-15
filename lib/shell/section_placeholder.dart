import 'package:flutter/material.dart';

import 'app_section.dart';
import 'section_page.dart';

/// Stands in for a section whose screens haven't been built, so the sidebar
/// can be reviewed without pretending the feature exists.
class SectionPlaceholder extends StatelessWidget {
  const SectionPlaceholder({super.key, required this.section});

  final AppSection section;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SectionPage(
      title: section.label,
      maxContentWidth: 640,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.construction_outlined, color: scheme.onSurfaceVariant),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Not built yet', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'This section will be added in a later step, once its '
                      'requirements and backend endpoints are confirmed.',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
