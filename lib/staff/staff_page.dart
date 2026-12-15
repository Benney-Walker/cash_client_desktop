import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../branches/branch_api.dart';
import '../common/gradient_button.dart';
import '../common/labelled_field.dart';
import '../common/page_title.dart';
import 'add_staff_flow.dart';
import 'staff_api.dart';
import 'staff_details_pane.dart';
import 'staff_models.dart';
import 'staff_role_group.dart';

/// The Staff section (chosen design 16 C): search and filters across the
/// top, the staff as cards grouped by role, the chosen staff member's
/// details and actions in a 400 px panel on the right, and "Add staff" at
/// the top for Administrators.
///
/// Administrators can edit, change roles, deactivate, reactivate, unlock
/// and release a collector's phone. Agents see their own branch's staff
/// (the backend's list) and can only release their collectors' phones.
/// This is presentation: the backend should refuse the rest for Agents too
/// (asked in CASH_CLIENT_DESKTOP.md section 14).
class StaffPage extends StatefulWidget {
  const StaffPage({
    super.key,
    required this.session,
    required this.api,
    required this.branchApi,
    this.scopeBranch,
  });

  final AuthSession session;
  final StaffApi api;
  final BranchApi branchApi;

  /// An Agent's branch: the backend lists only its staff, so the title says
  /// so (option B2).
  final String? scopeBranch;

  @override
  State<StaffPage> createState() => _StaffPageState();
}

/// The status filter's choices.
enum _StatusFilter { all, active, inactive, locked }

class _StaffPageState extends State<StaffPage> {
  bool _adding = false;

  List<StaffMember> _staff = const [];
  bool _loading = false;
  Object? _error;
  String? _selectedId;

  final _search = TextEditingController();
  StaffRoleOption? _roleFilter;
  String? _branchFilter;
  _StatusFilter _statusFilter = _StatusFilter.all;

  static const double _panelWidth = 400;
  static const double _gap = 24;
  static const _groupTitles = {
    StaffRoleOption.administrator: 'Administrators',
    StaffRoleOption.agent: 'Agents',
    StaffRoleOption.collector: 'Collectors',
  };

  bool get _isAdministrator =>
      widget.session.role == StaffRole.administrator;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final staff = await widget.api.listStaff();
      if (mounted) setState(() => _staff = staff);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _replace(StaffMember updated) {
    setState(() {
      _staff = [
        for (final s in _staff) s.staffId == updated.staffId ? updated : s,
      ];
    });
  }

  List<StaffMember> get _visible {
    final query = _search.text.trim().toLowerCase();
    return _staff.where((s) {
      if (query.isNotEmpty &&
          !s.fullName.toLowerCase().contains(query) &&
          !s.staffId.toLowerCase().contains(query)) {
        return false;
      }
      if (_roleFilter != null && !s.roles.contains(_roleFilter)) {
        return false;
      }
      if (_branchFilter != null && s.branchName != _branchFilter) {
        return false;
      }
      return switch (_statusFilter) {
        _StatusFilter.all => true,
        _StatusFilter.active => s.isActive,
        _StatusFilter.inactive => !s.isActive,
        _StatusFilter.locked => s.isLocked,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_adding) {
      return AddStaffFlow(
        api: widget.api,
        branchApi: widget.branchApi,
        onClose: () {
          setState(() => _adding = false);
          _load();
        },
      );
    }

    StaffMember? selected;
    for (final s in _staff) {
      if (s.staffId == _selectedId) selected = s;
    }

    return Padding(
      key: const Key('page.staff'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PageTitle('Staff', scopeBranch: widget.scopeBranch),
              ),
              if (_isAdministrator)
                GradientButton(
                  key: const Key('staff.add'),
                  onPressed: () => setState(() => _adding = true),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_add_alt_1_outlined),
                      SizedBox(width: 8),
                      Text('Add staff'),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _filters(),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _cards(context)),
                const SizedBox(width: _gap),
                Container(
                  width: _panelWidth,
                  padding: const EdgeInsets.only(left: _gap, top: 4),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  child: selected == null
                      ? _nothingSelected(context)
                      : StaffDetailsPane(
                          key: ValueKey(selected.staffId),
                          api: widget.api,
                          member: selected,
                          session: widget.session,
                          onChanged: _replace,
                          onClose: () => setState(() => _selectedId = null),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nothingSelected(BuildContext context) {
    return Align(
      key: const Key('staff.nothingSelected'),
      alignment: Alignment.topLeft,
      child: Text(
        'Choose someone to see their details.',
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }

  /// Search and the role, branch and status filters, labels above.
  Widget _filters() {
    final branches = {
      for (final s in _staff)
        if (s.branchName != null && s.branchName!.isNotEmpty) s.branchName!,
    }.toList()
      ..sort();

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        SizedBox(
          width: 260,
          child: LabelledField(
            label: 'Find staff',
            child: TextField(
              key: const Key('staff.search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Name or staff ID',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 170,
          child: LabelledField(
            label: 'Role',
            child: DropdownButtonFormField<StaffRoleOption?>(
              key: const Key('staff.roleFilter'),
              initialValue: _roleFilter,
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: null, child: Text('All roles')),
                for (final role in StaffRoleOption.values)
                  DropdownMenuItem(value: role, child: Text(role.label)),
              ],
              onChanged: (role) => setState(() => _roleFilter = role),
            ),
          ),
        ),
        if (branches.length > 1)
          SizedBox(
            width: 190,
            child: LabelledField(
              label: 'Branch',
              child: DropdownButtonFormField<String?>(
                key: const Key('staff.branchFilter'),
                initialValue: _branchFilter,
                isExpanded: true,
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('All branches'),
                  ),
                  for (final branch in branches)
                    DropdownMenuItem(value: branch, child: Text(branch)),
                ],
                onChanged: (branch) => setState(() => _branchFilter = branch),
              ),
            ),
          ),
        SizedBox(
          width: 150,
          child: LabelledField(
            label: 'Status',
            child: DropdownButtonFormField<_StatusFilter>(
              key: const Key('staff.statusFilter'),
              initialValue: _statusFilter,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: _StatusFilter.all, child: Text('All')),
                DropdownMenuItem(
                    value: _StatusFilter.active, child: Text('Active')),
                DropdownMenuItem(
                    value: _StatusFilter.inactive, child: Text('Inactive')),
                DropdownMenuItem(
                    value: _StatusFilter.locked, child: Text('Locked')),
              ],
              onChanged: (status) => setState(
                  () => _statusFilter = status ?? _StatusFilter.all),
            ),
          ),
        ),
      ],
    );
  }

  /// The shown staff as cards, one group per role in the order
  /// Administrators, Agents, Collectors. Someone with two roles shows once,
  /// under the first of them.
  Widget _cards(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _error;
    final visible = _visible;

    if (_staff.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && _staff.isEmpty) {
      return Column(
        key: const Key('staff.listError'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            staffActionErrorMessage(error),
            style: textTheme.bodyMedium?.copyWith(color: scheme.error),
          ),
          TextButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }
    if (visible.isEmpty) {
      return Text(
        _staff.isEmpty ? 'No staff yet.' : 'No staff match these filters.',
        key: const Key('staff.empty'),
        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }

    final groups = <StaffRoleOption?, List<StaffMember>>{};
    for (final member in visible) {
      final primary = member.orderedRoles.firstOrNull;
      groups.putIfAbsent(primary, () => []).add(member);
    }
    final order = [...StaffRoleOption.values, null];

    return ListView(
      children: [
        Text(
          visible.length == 1 ? '1 staff member' : '${visible.length} staff',
          style: textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        for (final role in order)
          if (groups[role] != null) ...[
            const SizedBox(height: 18),
            StaffRoleGroup(
              title: _groupTitles[role] ?? 'No role',
              members: groups[role]!,
              selectedId: _selectedId,
              onSelect: (id) => setState(() => _selectedId = id),
            ),
          ],
      ],
    );
  }
}
