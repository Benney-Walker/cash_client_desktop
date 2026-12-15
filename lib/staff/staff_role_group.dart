import 'package:flutter/material.dart';

import 'staff_card.dart';
import 'staff_models.dart';

/// The staff with one role as a grid of cards under a small grey capital
/// heading (chosen design 16 C).
class StaffRoleGroup extends StatelessWidget {
  const StaffRoleGroup({
    super.key,
    required this.title,
    required this.members,
    required this.selectedId,
    required this.onSelect,
  });

  final String title;
  final List<StaffMember> members;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  static const int _columns = 3;
  static const double _gap = 10;
  static const double _headingSize = 13;
  static const double _headingSpacing = 1;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontSize: _headingSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: _headingSpacing,
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final width =
                (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
            return Wrap(
              spacing: _gap,
              runSpacing: _gap,
              children: [
                for (final member in members)
                  SizedBox(
                    width: width,
                    child: StaffCard(
                      member: member,
                      selected: member.staffId == selectedId,
                      onTap: () => onSelect(member.staffId),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
