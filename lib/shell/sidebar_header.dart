import 'package:flutter/material.dart';

import '../common/brand_mark.dart';
import 'sidebar_palette.dart';

/// The top of the sidebar: the "CC" mark, the credit union's name with
/// "Cash Client" small under it (just "Cash Client" before setup), and the
/// collapse/expand button.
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
  static const _appName = 'Cash Client';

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

    // Once set up, the credit union's name leads and the app's name sits
    // small under it (Ben, 29 December 2026).
    final hasCreditUnion = creditUnionName.isNotEmpty;
    final titleStyle = textTheme.titleMedium?.copyWith(
      color: palette.text,
      fontWeight: FontWeight.w700,
    );
    final subtitleStyle = textTheme.bodySmall?.copyWith(
      fontSize: 12,
      color: palette.subtle,
    );

    return Row(
      children: [
        const BrandMark(size: _markSize),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasCreditUnion ? creditUnionName : _appName,
                key: hasCreditUnion ? const Key('shell.creditUnion') : null,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
              if (hasCreditUnion)
                Text(
                  _appName,
                  key: const Key('shell.appName'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: subtitleStyle,
                ),
            ],
          ),
        ),
        toggle,
      ],
    );
  }
}
