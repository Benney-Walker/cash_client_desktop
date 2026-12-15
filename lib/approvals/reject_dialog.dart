import 'package:flutter/material.dart';

import 'reject_dialog_state.dart';

/// The dialog that asks for a rejection reason (askRejectionReason opens it).
class RejectDialog extends StatefulWidget {
  const RejectDialog({
    super.key,
    required this.title,
    required this.explanation,
    required this.presets,
  });

  final String title;
  final String explanation;
  final List<String> presets;

  @override
  State<RejectDialog> createState() => RejectDialogState();
}
