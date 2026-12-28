import 'package:flutter/material.dart';

import '../branches/branch_api.dart';
import 'member_api.dart';
import 'member_search_pane_state.dart';

/// The left side of the Members page: the members listed newest first, a
/// search box for name, phone number or account number, and, for
/// Managers, a branch dropdown beside it (owner decisions 28 December
/// 2026).
///
/// Managers start on "All branches"; picking a branch lists its members
/// and limits the search to it. Agents get no dropdown: the list is their
/// own branch and the search covers every branch, as the backend allows.
class MemberSearchPane extends StatefulWidget {
  const MemberSearchPane({
    super.key,
    required this.api,
    required this.selectedId,
    required this.onSelect,
    this.branchApi,
    this.debounce = const Duration(milliseconds: 400),
  });

  final MemberApi api;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  /// For the Managers' branch dropdown; left out for Agents.
  final BranchApi? branchApi;

  /// How long typing must pause before a search is sent.
  final Duration debounce;

  @override
  State<MemberSearchPane> createState() => MemberSearchPaneState();
}
