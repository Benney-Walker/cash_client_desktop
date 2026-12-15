import 'package:flutter/material.dart';

import 'reject_dialog.dart';

/// Asks for a rejection reason: one of [presets] to pick (it fills the box)
/// or the staff member's own words (owner decision 24 November 2026).
/// Returns the reason, or null when cancelled.
Future<String?> askRejectionReason(
  BuildContext context, {
  required String title,
  required String explanation,
  required List<String> presets,
}) =>
    showDialog<String>(
      context: context,
      builder: (context) => RejectDialog(
        title: title,
        explanation: explanation,
        presets: presets,
      ),
    );
