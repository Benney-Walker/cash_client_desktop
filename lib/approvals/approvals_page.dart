import 'package:flutter/material.dart';

import 'approval_api.dart';
import 'approvals_page_state.dart';

/// The Approvals section (chosen design 15 C): two tabs, ID documents and
/// Member updates, each worked through one item at a time with Previous
/// and Next.
///
/// Reviewing is Administrator-only on the backend (`/api/admin/**`), so an
/// Agent sees an explanation instead. Agents follow their own update
/// requests on each member's details.
class ApprovalsPage extends StatefulWidget {
  const ApprovalsPage({
    super.key,
    required this.api,
    required this.isAdministrator,
    this.initialTab = 0,
  });

  final ApprovalApi api;
  final bool isAdministrator;

  /// 0 for ID documents, 1 for Member updates (the dashboard's cards open
  /// one or the other).
  final int initialTab;

  @override
  State<ApprovalsPage> createState() => ApprovalsPageState();
}
