import 'package:flutter/material.dart';

import '../branches/branch_api.dart';
import 'add_staff_flow_state.dart';
import 'staff_api.dart';

/// Add staff in four steps (design option F3): Personal, Contact, Role and
/// branch, then Review. Each step is checked before moving on, with the
/// same rules the backend applies, so most mistakes are caught before the
/// request is sent.
///
/// There's no password step: the backend generates a default password and
/// texts the new staff member their staff ID (owner decisions 15 November
/// 2026; CASH_CLIENT_DESKTOP.md section 16).
class AddStaffFlow extends StatefulWidget {
  const AddStaffFlow({
    super.key,
    required this.api,
    required this.branchApi,
    required this.onClose,
  });

  final StaffApi api;
  final BranchApi branchApi;

  /// Back to the Staff page.
  final VoidCallback onClose;

  @override
  State<AddStaffFlow> createState() => AddStaffFlowState();
}
