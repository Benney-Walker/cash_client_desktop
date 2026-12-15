import 'package:flutter/material.dart';

/// The empty picture area: a large target that opens the file dialog.
class ChooseImageBox extends StatelessWidget {
  const ChooseImageBox({
    super.key,
    required this.keyPrefix,
    required this.onTap,
    required this.hovering,
  });

  final String keyPrefix;
  final VoidCallback onTap;

  /// A file is being dragged over the box.
  final bool hovering;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.primaryContainer.withValues(alpha: hovering ? 0.8 : 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.primary, width: hovering ? 3 : 1.5),
      ),
      child: InkWell(
        key: Key('$keyPrefix.chooseImage'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          child: Column(
            children: [
              Icon(
                hovering ? Icons.file_download_outlined : Icons.upload_file_outlined,
                size: 32,
                color: scheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                hovering
                    ? 'Drop to use this picture'
                    : 'Drag a picture of the ID here, or choose a file',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'JPEG or PNG, 5 MB at most',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
