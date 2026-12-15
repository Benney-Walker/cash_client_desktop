import 'package:flutter/material.dart';

import '../common/gradient_button.dart';
import '../common/question_step.dart';
import '../common/status_pill.dart';
import '../common/status_tone.dart';
import 'staff_models.dart';

/// Shown after the backend accepted the new staff member.
class AddedStaffView extends StatelessWidget {
  const AddedStaffView({
    super.key,
    required this.staff,
    required this.onAddAnother,
    required this.onDone,
  });

  final NewStaff staff;
  final VoidCallback onAddAnother;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final roles = staff.orderedRoles.map((role) => role.label).join(' and ');

    return QuestionStep(
      key: const Key('addStaff.added'),
      question: 'Staff added',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StatusPill(label: 'Added', tone: StatusTone.success),
          const SizedBox(height: 12),
          Text(
            '${staff.fullName} has been added as $roles at '
            '${staff.branch.name}.',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Their staff ID has been sent by SMS to ${staff.phoneNumber}. '
            "They'll set their own password with the password reset.",
            style:
                textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                key: const Key('addStaff.addAnother'),
                onPressed: onAddAnother,
                child: const Text('Add another'),
              ),
              const SizedBox(width: 12),
              GradientButton(
                key: const Key('addStaff.done'),
                onPressed: onDone,
                child: const Text('Back to staff'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
