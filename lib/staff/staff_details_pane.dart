import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import 'staff_api.dart';
import 'staff_details_pane_state.dart';
import 'staff_models.dart';

/// The right side of the Staff page: one staff member's details and the
/// actions the signed-in role may take (owner decisions 24 November 2026).
///
/// Administrators: Unlock (when locked), Edit, Change roles, Release phone
/// (collectors with a registered phone), Deactivate (active, and not
/// themselves) or Reactivate. Agents: Release phone only. Deactivate and
/// Release phone ask first; the rest take effect when saved or tapped.
class StaffDetailsPane extends StatefulWidget {
  const StaffDetailsPane({
    super.key,
    required this.api,
    required this.member,
    required this.session,
    required this.onChanged,
    this.onClose,
  });

  final StaffApi api;
  final StaffMember member;
  final AuthSession session;

  /// Called with the backend's updated record after an action.
  final ValueChanged<StaffMember> onChanged;

  /// Closes the panel (the Close button), when given.
  final VoidCallback? onClose;

  @override
  State<StaffDetailsPane> createState() => StaffDetailsPaneState();
}
