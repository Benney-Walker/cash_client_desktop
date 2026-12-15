import 'package:flutter/material.dart';

import '../common/small_caps_heading.dart';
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SmallCapsHeading(title),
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
