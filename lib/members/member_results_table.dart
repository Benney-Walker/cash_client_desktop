import 'package:flutter/material.dart';

import '../common/data_table_header.dart';
import '../theme/app_theme.dart';
import 'member_profile.dart';
import 'member_status_style.dart';

/// Search results as a table (chosen design 07 B): name, phone number,
/// branch and status; the chosen member's row is pale yellow.
class MemberResultsTable extends StatelessWidget {
  const MemberResultsTable({
    super.key,
    required this.members,
    required this.selectedId,
    required this.onSelect,
  });

  final List<MemberSummary> members;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  static const int _nameFlex = 34;
  static const int _phoneFlex = 26;
  static const int _branchFlex = 18;
  static const int _statusFlex = 22;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DataTableHeader(
            columns: [
              ('Name', _nameFlex),
              ('Phone number', _phoneFlex),
              ('Branch', _branchFlex),
              ('Status', _statusFlex),
            ],
          ),
          for (final member in members) _row(context, member),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, MemberSummary member) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selected = member.memberId == selectedId;
    final status = member.status;
    final cellStyle = textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Material(
      color: selected ? scheme.primaryContainer : Colors.transparent,
      child: InkWell(
        key: Key('members.result.${member.memberId}'),
        onTap: () => onSelect(member.memberId),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: _nameFlex,
                child: Text(
                  member.fullName,
                  style: textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                flex: _phoneFlex,
                child: Text(member.phoneNumber ?? '—', style: cellStyle),
              ),
              Expanded(
                flex: _branchFlex,
                child: Text(member.branchName ?? '—', style: cellStyle),
              ),
              Expanded(
                flex: _statusFlex,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: status == null
                      ? const SizedBox.shrink()
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: membershipPill(status),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
