import 'package:flutter/material.dart';

import 'app_section.dart';
import 'app_section_group.dart';
import 'sidebar_header.dart';
import 'sidebar_item.dart';
import 'sidebar_palette.dart';
import 'sidebar_user.dart';

/// The grouped sidebar (chosen design 05 C): the header, the sections under
/// their group headings (scrolling when the window is short), then
/// Settings and the signed-in staff member at the bottom.
class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.expanded,
    required this.sections,
    required this.selected,
    required this.onSelect,
    required this.onToggle,
    required this.creditUnionName,
    required this.staffName,
    required this.roleLabel,
  });

  final bool expanded;

  /// The sections this staff member sees, in order.
  final List<AppSection> sections;
  final AppSection selected;
  final ValueChanged<AppSection> onSelect;
  final VoidCallback onToggle;
  final String creditUnionName;
  final String staffName;
  final String roleLabel;

  static const double expandedWidth = 248;
  static const double collapsedWidth = 72;
  static const double _edgeWidth = 2;
  static const double _itemGap = 2;

  @override
  Widget build(BuildContext context) {
    final palette = SidebarPalette.of(context);
    final edge = palette.edge;
    final main = [
      for (final s in sections)
        if (s.group != AppSectionGroup.bottom) s,
    ];
    final bottom = [
      for (final s in sections)
        if (s.group == AppSectionGroup.bottom) s,
    ];

    return Container(
      width: expanded ? expandedWidth : collapsedWidth,
      decoration: BoxDecoration(
        color: palette.background,
        border: edge == null
            ? null
            : Border(right: BorderSide(color: edge, width: _edgeWidth)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SidebarHeader(
              expanded: expanded,
              creditUnionName: creditUnionName,
              onToggle: onToggle,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _groups(context, main),
              ),
            ),
          ),
          for (final s in bottom) _item(s),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: palette.divider),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SidebarUser(
              expanded: expanded,
              staffName: staffName,
              roleLabel: roleLabel,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _groups(BuildContext context, List<AppSection> items) {
    final widgets = <Widget>[];
    AppSectionGroup? current;
    for (final section in items) {
      if (section.group != current) {
        current = section.group;
        widgets.add(_heading(context, current));
      }
      widgets.add(_item(section));
    }
    return widgets;
  }

  Widget _heading(BuildContext context, AppSectionGroup group) {
    final palette = SidebarPalette.of(context);
    if (!expanded) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Divider(height: 1, color: palette.divider),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
      child: Text(
        group.label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.subtle,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
      ),
    );
  }

  Widget _item(AppSection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: _itemGap),
      child: SidebarItem(
        section: section,
        selected: section == selected,
        expanded: expanded,
        onTap: () => onSelect(section),
      ),
    );
  }
}
