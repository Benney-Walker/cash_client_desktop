import 'package:flutter/material.dart';

import 'member_models.dart';

/// The chosen picture, with its name and size, so staff can check it's
/// the right card and readable before sending it.
class ChosenImage extends StatelessWidget {
  const ChosenImage({
    super.key,
    required this.keyPrefix,
    required this.image,
    required this.hovering,
    required this.onReplace,
    required this.onRemove,
  });

  final String keyPrefix;
  final KycImage image;

  /// A file is being dragged over the picture, to replace it.
  final bool hovering;
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      key: Key('$keyPrefix.chosenImage'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: hovering
            ? Border.all(color: scheme.primary, width: 3)
            : Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              image.bytes,
              width: 180,
              height: 112,
              fit: BoxFit.cover,
              semanticLabel: 'Picture of the ID document',
              errorBuilder: (context, error, stackTrace) => Container(
                width: 180,
                height: 112,
                color: scheme.surfaceContainerHighest,
                alignment: Alignment.center,
                child: Icon(Icons.broken_image_outlined,
                    color: scheme.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  image.fileName,
                  style: theme.textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  hovering
                      ? 'Drop to replace this picture'
                      : '${image.type.label} · ${image.sizeLabel}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton(
                      key: Key('$keyPrefix.replaceImage'),
                      onPressed: onReplace,
                      child: const Text('Replace'),
                    ),
                    TextButton(
                      key: Key('$keyPrefix.removeImage'),
                      onPressed: onRemove,
                      child: const Text('Remove'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
