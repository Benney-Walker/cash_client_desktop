import 'package:flutter/material.dart';

import '../common/step_flow.dart';
import 'staff_models.dart';

/// The status a staff member's tile and header show: locked first, then
/// inactive, then active.
StatusPill staffStatusPill(StaffMember member) {
  if (member.isLocked) {
    return const StatusPill(
      label: 'Locked',
      tone: StatusTone.danger,
      icon: Icons.lock_outline,
    );
  }
  if (!member.isActive) {
    return const StatusPill(label: 'Inactive', tone: StatusTone.neutral);
  }
  return const StatusPill(label: 'Active', tone: StatusTone.success);
}
