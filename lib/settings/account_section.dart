import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../common/initials_avatar.dart';
import '../common/names.dart';

/// Who is signed in, their branch (from `GET /api/v1/staff/me`, Phase 6),
/// and Sign out at the right (chosen design 19 C).
class AccountSection extends StatelessWidget {
  const AccountSection({
    super.key,
    required this.session,
    required this.branchName,
    required this.onSignOut,
  });

  final AuthSession session;
  final String? branchName;
  final VoidCallback onSignOut;

  static const double _avatarSize = 52;
  static const double _nameSize = 17;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final role = session.role;
    final branch = branchName;

    return Row(
      children: [
        InitialsAvatar(name: session.staffName, size: _avatarSize),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName(session.staffName),
                key: const Key('settings.staffName'),
                style: textTheme.titleMedium?.copyWith(
                  fontSize: _nameSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                [if (role != null) role.label, session.staffId].join(' · '),
                key: const Key('settings.staffDetails'),
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (branch != null)
                Text(
                  '$branch branch',
                  key: const Key('settings.branch'),
                  style: textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Not a main action, so outlined. No confirmation: signing back in
        // is quick.
        OutlinedButton.icon(
          key: const Key('settings.signOut'),
          onPressed: onSignOut,
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}
