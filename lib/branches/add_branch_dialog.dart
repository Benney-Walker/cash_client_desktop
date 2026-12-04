import 'package:flutter/material.dart';

import 'add_branch_dialog_state.dart';
import 'branch.dart';
import 'branch_api.dart';

/// Opens the Add branch dialog. Returns the new branch, or null when it was
/// cancelled.
Future<Branch?> showAddBranchDialog(
  BuildContext context, {
  required BranchApi api,
  required List<Branch> existing,
}) =>
    showDialog<Branch>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddBranchDialog(api: api, existing: existing),
    );

/// Name and location of a new branch (option B1, CASH_CLIENT_DESKTOP.md
/// section 32).
class AddBranchDialog extends StatefulWidget {
  const AddBranchDialog({
    super.key,
    required this.api,
    required this.existing,
  });

  final BranchApi api;

  /// The branches already listed, so a name that's taken is caught before
  /// it's sent. The backend still has the final say.
  final List<Branch> existing;

  @override
  State<AddBranchDialog> createState() => AddBranchDialogState();
}
