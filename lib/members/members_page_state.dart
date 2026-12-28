import 'package:flutter/material.dart';

import '../common/main_button.dart';
import '../common/page_title.dart';
import 'member_details_pane.dart';
import 'member_search_pane.dart';
import 'members_page.dart';
import 'register_member_flow.dart';

/// The state of [MembersPage].
class MembersPageState extends State<MembersPage> {
  bool _registering = false;
  String? _selectedId;

  static const double _panelWidth = 440;

  @override
  Widget build(BuildContext context) {
    if (_registering) {
      return RegisterMemberFlow(
        api: widget.api,
        branchApi: widget.branchApi,
        pickImage: widget.pickImage,
        acceptDrops: widget.acceptDrops,
        onClose: () => setState(() => _registering = false),
        onViewMember: (memberId) => setState(() {
          _registering = false;
          _selectedId = memberId;
        }),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final selected = _selectedId;

    return Padding(
      key: const Key('page.members'),
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PageTitle('Members', scopeBranch: widget.scopeBranch),
              ),
              MainButton(
                key: const Key('members.register'),
                onPressed: () => setState(() => _registering = true),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add),
                    SizedBox(width: 8),
                    Text('Register member'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: MemberSearchPane(
                    api: widget.api,
                    branchApi: widget.isManager ? widget.branchApi : null,
                    selectedId: selected,
                    onSelect: (id) => setState(() => _selectedId = id),
                  ),
                ),
                if (selected != null) ...[
                  const SizedBox(width: 24),
                  Container(
                    width: _panelWidth,
                    padding: const EdgeInsets.only(left: 24),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: scheme.outlineVariant),
                      ),
                    ),
                    child: MemberDetailsPane(
                      key: ValueKey(selected),
                      api: widget.api,
                      memberId: selected,
                      staffId: widget.staffId,
                      approvalApi: widget.approvalApi,
                      reportApi: widget.reportApi,
                      isManager: widget.isManager,
                      pickImage: widget.pickImage,
                      acceptDrops: widget.acceptDrops,
                      onClose: () => setState(() => _selectedId = null),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
