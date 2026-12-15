import 'package:flutter/material.dart';

import '../common/initials_avatar.dart';
import '../common/names.dart';
import 'sidebar_palette.dart';

/// The signed-in staff member at the bottom of the sidebar: initials, and
/// the name and role when expanded.
class SidebarUser extends StatelessWidget {
  const SidebarUser({
    super.key,
    required this.expanded,
    required this.staffName,
    required this.roleLabel,
  });

  final bool expanded;
  final String staffName;
  final String roleLabel;

  static const double _avatarSize = 36;

  @override
  Widget build(BuildContext context) {
    final palette = SidebarPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final avatar = InitialsAvatar(name: staffName, size: _avatarSize);

    if (!expanded) {
      return Tooltip(message: displayName(staffName), child: avatar);
    }

    return Row(
      key: const Key('shell.user'),
      children: [
        avatar,
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName(staffName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (roleLabel.isNotEmpty)
                Text(
                  roleLabel,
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
      ],
    );
  }
}
