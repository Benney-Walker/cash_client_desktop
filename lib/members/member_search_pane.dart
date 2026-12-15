import 'package:flutter/material.dart';

import 'member_api.dart';
import 'member_search_pane_state.dart';

/// The left side of the Members page (design P2): one search box for name,
/// phone number or account number, and the matching members.
class MemberSearchPane extends StatefulWidget {
  const MemberSearchPane({
    super.key,
    required this.api,
    required this.selectedId,
    required this.onSelect,
    this.debounce = const Duration(milliseconds: 400),
  });

  final MemberApi api;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  /// How long typing must pause before a search is sent.
  final Duration debounce;

  @override
  State<MemberSearchPane> createState() => MemberSearchPaneState();
}
