import 'package:flutter/material.dart';

import 'app_section.dart';
import 'sidebar_palette.dart';

/// One section in the sidebar: an icon and its label, or the icon alone
/// with a tooltip when the sidebar is collapsed. The active one is a pill.
class SidebarItem extends StatelessWidget {
  const SidebarItem({
    super.key,
    required this.section,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  final AppSection section;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  static const double height = 40;
  static const double _iconSize = 20;
  static const double _radius = 8;

  @override
  Widget build(BuildContext context) {
    final palette = SidebarPalette.of(context);
    final colour = selected ? palette.activeText : palette.text;
    final icon = Icon(section.icon, size: _iconSize, color: colour);

    final content = SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 0),
        child: Row(
          mainAxisAlignment:
              expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            icon,
            if (expanded) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  section.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colour,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    final item = Semantics(
      button: true,
      selected: selected,
      label: expanded ? null : section.label,
      child: Material(
        key: Key('shell.item.${section.name}'),
        color: selected ? palette.activeBackground : Colors.transparent,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: onTap,
          child: content,
        ),
      ),
    );

    return expanded ? item : Tooltip(message: section.label, child: item);
  }
}
