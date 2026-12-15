import 'package:flutter/material.dart';

import '../common/brand_mark.dart';
import 'sidebar_palette.dart';

/// The top of the sidebar: the "CC" mark, "Cash Client" with the credit
/// union's name under it, and the collapse/expand button.
class SidebarHeader extends StatelessWidget {
  const SidebarHeader({
    super.key,
    required this.expanded,
    required this.creditUnionName,
    required this.onToggle,
  });

  final bool expanded;
  final String creditUnionName;
  final VoidCallback onToggle;

  static const double _markSize = 36;

  @override
  Widget build(BuildContext context) {
    final palette = SidebarPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    final toggle = IconButton(
      key: const Key('shell.toggleSidebar'),
      tooltip: expanded ? 'Collapse sidebar' : 'Expand sidebar',
      color: palette.text,
      onPressed: onToggle,
      icon: Icon(expanded ? Icons.chevron_left : Icons.chevron_right),
    );

    if (!expanded) {
      return Column(
        children: [
          const BrandMark(size: _markSize),
          const SizedBox(height: 8),
          toggle,
        ],
      );
    }

    return Row(
      children: [
        const BrandMark(size: _markSize),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cash Client',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (creditUnionName.isNotEmpty)
                Text(
                  creditUnionName,
                  key: const Key('shell.creditUnion'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: palette.subtle,
                  ),
                ),
            ],
          ),
        ),
        toggle,
      ],
    );
  }
}
