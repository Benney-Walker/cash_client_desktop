import 'package:flutter/material.dart';

import '../common/accent_tile.dart';
import '../common/gradient_button.dart';
import '../common/status_pill.dart';
import '../common/status_tone.dart';
import 'member_models.dart';

/// Shown once the member is registered and the ID step is settled.
class MemberRegisteredView extends StatelessWidget {
  const MemberRegisteredView({
    super.key,
    required this.member,
    required this.kycSent,
    required this.onRegisterAnother,
    required this.onView,
    required this.onDone,
  });

  final NewMember member;
  final bool kycSent;
  final VoidCallback onRegisterAnother;
  final VoidCallback? onView;
  final VoidCallback onDone;

  static const double _headlineSize = 24;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      key: const Key('registerMember.registered'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Member registered',
            style: textTheme.headlineSmall?.copyWith(
              fontSize: _headlineSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            const StatusPill(label: 'Registered', tone: StatusTone.success),
            StatusPill(
              key: const Key('registerMember.kycStatus'),
              label: kycSent ? 'ID sent for verification' : 'ID not added',
              tone: StatusTone.warning,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const AccentTile(icon: Icons.person_outline),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.fullName, style: textTheme.titleMedium),
                  Text(
                    '${member.branch.name} · Shares and '
                    '${member.accountType.label.toLowerCase()} accounts',
                    style: textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          kycSent
              ? 'Their ID document has been sent for verification. Their '
                  'accounts become active once it is verified.'
              : 'No ID document was added. Their accounts stay inactive '
                  'until one is uploaded and verified; open the member to '
                  'upload it later.',
          style:
              textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              key: const Key('registerMember.registerAnother'),
              onPressed: onRegisterAnother,
              child: const Text('Register another'),
            ),
            if (onView != null) ...[
              const SizedBox(width: 12),
              OutlinedButton(
                key: const Key('registerMember.view'),
                onPressed: onView,
                child: const Text('View member'),
              ),
            ],
            const SizedBox(width: 12),
            GradientButton(
              key: const Key('registerMember.done'),
              onPressed: onDone,
              child: const Text('Back to members'),
            ),
          ],
        ),
      ],
    );
  }
}
