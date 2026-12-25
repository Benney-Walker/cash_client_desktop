import 'package:flutter/material.dart';

import 'approval_api.dart';
import 'approvals_page_state.dart';

/// The Approvals section (chosen design 15 C): two tabs, ID documents and
/// Member updates, each worked through one item at a time with Previous
/// and Next.
///
/// Agents get the ID documents tab only (owner decision, 24 December 2026):
/// the backend lets them review their own branch's members' ID documents
/// (banking backend PR #35), while member updates stay with Managers.
class ApprovalsPage extends StatefulWidget {
  const ApprovalsPage({
    super.key,
    required this.api,
    required this.isManager,
    this.initialTab = 0,
  });

  final ApprovalApi api;
  final bool isManager;

  /// 0 for ID documents, 1 for Member updates (the dashboard's cards open
  /// one or the other). Agents always get ID documents.
  final int initialTab;

  @override
  State<ApprovalsPage> createState() => ApprovalsPageState();
}
