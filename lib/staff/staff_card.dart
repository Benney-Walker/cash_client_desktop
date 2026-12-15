import 'package:flutter/material.dart';

import '../common/initials_avatar.dart';
import '../theme/app_theme.dart';
import 'staff_models.dart';
import 'staff_status_pill.dart';

/// One staff member as a card (chosen design 16 C): initials, name, staff
/// ID and branch, and their status. The chosen card is pale yellow with a
/// 2 px edge in the main-button colour.
class StaffCard extends StatelessWidget {
  const StaffCard({
    super.key,
    required this.member,
    required this.selected,
    required this.onTap,
  });

  final StaffMember member;
  final bool selected;
  final VoidCallback onTap;

  static const double _avatarSize = 40;
  static const double _selectedEdge = 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppTheme.cardRadius);
    final details = [member.staffId, member.branchName]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join(' · ');

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        key: Key('staff.item.${member.staffId}'),
        color: selected ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide(color: scheme.primary, width: _selectedEdge)
              : BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InitialsAvatar(
                      name: member.fullName,
                      size: _avatarSize,
                      quiet: !selected,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.fullName,
                            style: textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            details,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                staffStatusPill(member),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
